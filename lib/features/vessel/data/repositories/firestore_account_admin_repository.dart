import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/authorized_account.dart';
import '../../domain/entities/movement.dart';
import '../../domain/repositories/account_admin_repository.dart';
import '../../domain/repositories/session_repository.dart';

/// Sin la nube configurada (o en pruebas sin Firebase): no abre Firestore y
/// la lista está vacía.
class LocalOnlyAccountAdminRepository implements AccountAdminRepository {
  const LocalOnlyAccountAdminRepository();

  /// T-112: el mismo texto que M056, con su acción.
  static const _noCloud = FirestoreFailure(
    code: 'no_cloud',
    message: 'Esta compilación no tiene la nube configurada: la app trabaja '
        'en un solo dispositivo. Para sincronizar, pide al responsable una '
        'compilación con la nube.',
  );

  @override
  bool get supportsCloud => false;

  @override
  Stream<List<AuthorizedAccount>> watchAccounts() =>
      Stream<List<AuthorizedAccount>>.value(const <AuthorizedAccount>[]);

  @override
  Future<Either<Failure, void>> authorizeAccount({
    required String uid,
    required String name,
    required OperatorRole role,
    required bool isAdmin,
    required bool active,
  }) async =>
      const Left(_noCloud);

  @override
  Future<Either<Failure, void>> updateAccount(AuthorizedAccount account) async =>
      const Left(_noCloud);

  @override
  Future<void> dispose() async {}
}

/// T-149 (RF-035; 10.181) · La lista de autorizados (`authorized/{uid}`) en
/// tiempo real, para quien administra cuentas.
///
/// - La escucha de la nube solo está abierta con una sesión de administrador
///   autorizada y mientras alguien mira la lista. Si la sesión se cierra o
///   pierde `authorized` o `isAdmin`, la cancela de inmediato y emite la lista
///   vacía. Se ordena en el cliente ([sortedAccounts]): la nube no necesita
///   índices compuestos.
/// - Las dos escrituras van en una transacción con un plazo de 45 s (guardia
///   c de `10.181`): al crear, el documento no puede existir; al editar,
///   tiene que existir. Nunca hay un `set` a ciegas. Siempre se escriben los
///   seis campos de [documentFields], que es lo que además normaliza las
///   cuentas antiguas de tres campos.
/// - En el cliente, ninguna cuenta se desactiva ni se quita el rol de
///   administrador a sí misma, como en la regla.
class FirestoreAccountAdminRepository implements AccountAdminRepository {
  static const Duration defaultNetworkTimeout = Duration(seconds: 45);

  /// Las llaves exactas del documento, en el orden de `validAuthorizedFields`
  /// en `docs/T149-firestore.rules.propuesta`. Ninguna más: ni correo ni
  /// contraseña.
  static const List<String> documentFields = <String>[
    'name',
    'role',
    'active',
    'admin',
    'updatedAt',
    'updatedBy',
  ];

  /// El documento que se guarda en `authorized/{uid}`.
  static Map<String, Object?> documentFor({
    required String name,
    required OperatorRole role,
    required bool active,
    required bool isAdmin,
    required String updatedBy,
  }) =>
      <String, Object?>{
        'name': name,
        'role': role.name,
        'active': active,
        'admin': isAdmin,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': updatedBy,
      };

  /// Lee un documento de `authorized/`. Tolerante con lo antiguo: un rol que
  /// no es `office` se lee como muelle, y `admin: true` fuera de la oficina no
  /// cuenta (la nube lo rechaza al escribir).
  static AuthorizedAccount fromDocument(String uid, Map<String, dynamic>? data) {
    final role =
        data?['role'] == 'office' ? OperatorRole.office : OperatorRole.dock;
    final rawName = data?['name'];
    final DateTime? updatedAt = switch (data?['updatedAt']) {
      final Timestamp ts => ts.toDate(),
      final DateTime dt => dt,
      final String text => DateTime.tryParse(text),
      _ => null,
    };
    final rawUpdatedBy = data?['updatedBy'];
    return AuthorizedAccount(
      uid: uid,
      name: rawName is String ? rawName.trim() : '',
      role: role,
      active: data?['active'] == true,
      isAdmin: data?['admin'] == true && role == OperatorRole.office,
      updatedAt: updatedAt,
      updatedBy: rawUpdatedBy is String && rawUpdatedBy.trim().isNotEmpty
          ? rawUpdatedBy.trim()
          : null,
    );
  }

  final FirebaseFirestore _db;
  final SessionRepository _session;
  final Duration _networkTimeout;

  // Cada vez que cambia quién mira la lista (llega el primero, se va el
  // último) se vuelve a mirar si la escucha debe estar abierta. Así no importa
  // en qué orden se cancela una suscripción vieja y se abre una nueva.
  late final _changes = StreamController<List<AuthorizedAccount>>.broadcast(
      onListen: _syncListening, onCancel: _syncListening);
  List<AuthorizedAccount> _current = const <AuthorizedAccount>[];
  StreamSubscription<Operator?>? _sessionSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _accountsSub;
  bool _listening = false;
  bool _disposed = false;
  int _generation = 0;

  FirestoreAccountAdminRepository(
    this._db,
    this._session, {
    Duration networkTimeout = defaultNetworkTimeout,
  }) : _networkTimeout = networkTimeout {
    _sessionSub = _session.watchOperator().listen((_) => _syncListening());
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('authorized');

  @override
  bool get supportsCloud => true;

  /// La lista para quien la pide: lo que hay ahora y luego cada cambio.
  ///
  /// Cada mirón recibe su propia vista, que guarda lo que llega hasta que se
  /// lo lleva. No sirve un generador que entregue el valor actual y después se
  /// suscriba al flujo común: la primera instantánea de la nube podía caer en
  /// ese hueco y perderse para siempre.
  @override
  Stream<List<AuthorizedAccount>> watchAccounts() {
    late final StreamController<List<AuthorizedAccount>> vista;
    StreamSubscription<List<AuthorizedAccount>>? reenvio;
    vista = StreamController<List<AuthorizedAccount>>(
      onListen: () {
        if (_disposed) {
          // Ya se soltó todo: lo último que había, y se cierra.
          vista.add(_current);
          vista.close();
          return;
        }
        // Alguien pide la lista: si la sesión lo permite, se abre la escucha.
        _syncListening(someoneWatching: true);
        vista.add(_current);
        // Y desde ya, suscrito al flujo común, antes de que llegue nada más.
        reenvio = _changes.stream.listen(vista.add,
            onError: vista.addError, onDone: vista.close);
      },
      onCancel: () {
        unawaited(reenvio?.cancel());
        // Al irse este mirón, si era el último se cierra la escucha.
        _syncListening();
      },
    );
    return vista.stream;
  }

  void _set(List<AuthorizedAccount> next) {
    if (_disposed || listEquals(next, _current)) return;
    _current = next;
    _changes.add(next);
  }

  bool _isAdmin(Operator? operator) =>
      operator != null && operator.authorized && operator.isAdmin;

  /// Abre o cierra la escucha de `authorized/` según la sesión y según si
  /// alguien mira la lista.
  ///
  /// Con [someoneWatching] cuenta a quien acaba de pedir la lista y todavía
  /// no está suscrito (el generador de [watchAccounts] entrega el valor
  /// actual antes de suscribirse).
  void _syncListening({bool someoneWatching = false}) {
    if (_disposed) return;
    final admin = _isAdmin(_session.current);
    final wanted = admin && (someoneWatching || _changes.hasListener);
    if (!wanted) {
      _generation++;
      _listening = false;
      unawaited(_accountsSub?.cancel());
      _accountsSub = null;
      if (!admin) _set(const <AuthorizedAccount>[]);
      return;
    }
    if (_listening) return;
    _listening = true;
    final generation = ++_generation;
    _accountsSub = _collection.snapshots().listen(
      (snapshot) {
        if (_disposed || !_listening || generation != _generation) return;
        _set(sortedAccounts(snapshot.docs.map(
            (doc) => fromDocument(doc.id, doc.data()))));
      },
      onError: (Object error) {
        if (_disposed || !_listening || generation != _generation) return;
        // La escucha se cerró con un error (permisos, reglas sin publicar):
        // se suelta, la lista se vacía y quien mira decide si vuelve a
        // intentar. La próxima petición la abre de nuevo.
        _listening = false;
        unawaited(_accountsSub?.cancel());
        _accountsSub = null;
        _set(const <AuthorizedAccount>[]);
        _changes.addError(_readFailure(error), StackTrace.current);
      },
    );
  }

  static Failure _readFailure(Object error) {
    final code = error is FirebaseException ? error.code : 'unknown';
    debugPrint('Error de Firestore al leer la lista de cuentas ($code)');
    return FirestoreFailure(
      code: code,
      message: code == 'permission-denied'
          ? 'La nube no permitió leer la lista de cuentas: la tuya no es de '
              'administrador activa o las reglas nuevas todavía no están '
              'publicadas. Revisa tu cuenta e inténtalo de nuevo.'
          : 'No se pudo leer la lista de cuentas: puede faltar la conexión o '
              'el servicio de la nube respondió con un error; el código quedó '
              'en el registro. Revisa la conexión y vuelve a intentar.',
    );
  }

  Failure? _adminProblem() {
    final operator = _session.current;
    if (operator == null) {
      return const FirestoreFailure(
        code: 'no_session',
        message: 'Cambiar la lista de cuentas exige sesión: inicia sesión con '
            'una cuenta de administrador.',
      );
    }
    if (!_isAdmin(operator)) {
      return const FirestoreFailure(
        code: 'not_admin',
        message: 'Solo una cuenta de administrador autorizada puede cambiar '
            'la lista de cuentas: inicia sesión con una o pide al responsable '
            'que te dé ese rol.',
      );
    }
    return null;
  }

  @override
  Future<Either<Failure, void>> authorizeAccount({
    required String uid,
    required String name,
    required OperatorRole role,
    required bool isAdmin,
    required bool active,
  }) async {
    final adminProblem = _adminProblem();
    if (adminProblem != null) return Left(adminProblem);
    final admin = _session.current!;
    final uidError = uidProblem(uid);
    if (uidError != null) {
      return Left(ValidationFailure(field: 'uid', message: uidError));
    }
    final nameError = nameProblem(name);
    if (nameError != null) {
      return Left(ValidationFailure(field: 'name', message: nameError));
    }
    final roleError = roleProblem(role, isAdmin);
    if (roleError != null) {
      return Left(ValidationFailure(field: 'role', message: roleError));
    }
    final trimmedUid = uid.trim();
    // La regla también lo prohíbe: tu propio documento ya existe.
    if (trimmedUid == admin.uid) {
      return const Left(ValidationFailure(
        field: 'uid',
        message: 'Ese UID es el de tu propia cuenta, que ya está autorizada. '
            'Para cambiar su nombre, edítala desde la lista.',
      ));
    }
    final written = await _commit(
      admin: admin,
      action: 'autorizar la cuenta',
      mustExist: false,
      uid: trimmedUid,
      name: name.trim(),
      role: role,
      active: active,
      isAdmin: isAdmin,
    );
    return written.fold(
      (failure) => Left<Failure, void>(failure),
      (ok) => ok
          ? const Right<Failure, void>(null)
          : const Left<Failure, void>(ValidationFailure(
              field: 'uid',
              message: 'Ese UID ya está autorizado. Para cambiar su rol o su '
                  'nombre, edita esa cuenta desde la lista en vez de crearla '
                  'otra vez.',
            )),
    );
  }

  @override
  Future<Either<Failure, void>> updateAccount(AuthorizedAccount account) async {
    final adminProblem = _adminProblem();
    if (adminProblem != null) return Left(adminProblem);
    final admin = _session.current!;
    final nameError = nameProblem(account.name);
    if (nameError != null) {
      return Left(ValidationFailure(field: 'name', message: nameError));
    }
    final roleError = roleProblem(account.role, account.isAdmin);
    if (roleError != null) {
      return Left(ValidationFailure(field: 'role', message: roleError));
    }
    if (account.uid.trim().isEmpty) {
      return const Left(ValidationFailure(
          field: 'uid', message: 'La cuenta no tiene UID con qué guardarla: '
              'es un error interno de la aplicación. Inténtalo de nuevo y, si '
              'se repite, reinicia la aplicación.'));
    }
    // Guardia anti-bloqueo del cliente, igual que `validAuthorizedUpdate`.
    final propia = account.uid == admin.uid;
    if (propia &&
        !(account.active &&
            account.role == OperatorRole.office &&
            account.isAdmin)) {
      return const Left(ValidationFailure(
        field: 'role',
        message: 'No puedes desactivar tu propia cuenta ni quitarte el rol '
            'de administrador: siempre debe quedar al menos un administrador '
            'activo. Pide a otro administrador que lo haga.',
      ));
    }
    final written = await _commit(
      admin: admin,
      action: 'guardar la cuenta',
      mustExist: true,
      uid: account.uid,
      name: account.name.trim(),
      role: account.role,
      active: account.active,
      isAdmin: account.isAdmin,
    );
    return written.fold(
      (failure) => Left<Failure, void>(failure),
      (ok) => ok
          ? const Right<Failure, void>(null)
          : Left<Failure, void>(ValidationFailure(
              field: 'uid',
              message: 'La cuenta «${account.name.trim()}» ya no está en la '
                  'lista de autorizados: cambió desde otro equipo. Vuelve a '
                  'cargar la lista.',
            )),
    );
  }

  /// Escribe el documento en una transacción (guardia c de `10.181`).
  ///
  /// Devuelve verdadero si escribió. Devuelve falso, sin escribir, cuando el
  /// documento no está como se espera: ya existía al crear, o ya no existe al
  /// editar. El fallo es de la nube o del plazo.
  Future<Either<Failure, bool>> _commit({
    required Operator admin,
    required String action,
    required bool mustExist,
    required String uid,
    required String name,
    required OperatorRole role,
    required bool active,
    required bool isAdmin,
  }) async {
    try {
      final doc = _collection.doc(uid);
      final written = await _db.runTransaction<bool>((tx) async {
        final snap = await tx.get(doc);
        // Nunca un `set` a ciegas: no se pisa una cuenta que ya existe ni se
        // crea una que se creyó que existía.
        if (snap.exists != mustExist) return false;
        tx.set(doc, documentFor(
          name: name,
          role: role,
          active: active,
          isAdmin: isAdmin,
          updatedBy: admin.uid,
        ));
        return true;
      }).timeout(_networkTimeout);
      return Right(written);
    } on TimeoutException {
      return Left(FirestoreFailure(
        code: 'timeout',
        message: 'Sin respuesta de la nube al $action: esta operación requiere '
            'conexión. Revisa la red e inténtalo de nuevo.',
      ));
    } on FirebaseException catch (error) {
      return Left(FirestoreFailure(
        code: error.code,
        message: switch (error.code) {
          'permission-denied' =>
            'La nube no aceptó el cambio en la lista de cuentas: la tuya no '
                'es de administrador activa o las reglas nuevas todavía no lo '
                'admiten. Revisa tu cuenta e inténtalo de nuevo.',
          'unavailable' =>
            'Sin conexión con la nube al $action: esta operación requiere '
                'red. Conéctate e inténtalo de nuevo.',
          _ => _unknownCloudError(error, action),
        },
      ));
    } catch (error, stack) {
      debugPrint('Error inesperado al $action: $error\n$stack');
      return Left(FirestoreFailure(
        code: 'unknown',
        message: 'No se pudo $action por un error inesperado de la nube; el '
            'detalle quedó en el registro. Inténtalo de nuevo.',
      ));
    }
  }

  static String _unknownCloudError(FirebaseException error, String action) {
    debugPrint('Error de Firestore al $action (${error.code})');
    return 'No se pudo $action: la nube respondió con un error que BayStream '
        'no reconoce; el código quedó en el registro. Revisa la conexión e '
        'inténtalo de nuevo.';
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _sessionSub?.cancel();
    await _accountsSub?.cancel();
    await _changes.close();
  }
}
