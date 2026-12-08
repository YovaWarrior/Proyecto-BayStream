// T-149 · Rol de administrador y gestión de cuentas desde la app (RF-035;
// SPRINT-4.md 10.181, D1 a D7 en opción A, y 10.183):
//   - `Operator.isAdmin`: lectura desde la nube, degradación segura y caché
//     compatible con los clientes 1.0.4;
//   - `AuthorizedAccount`, sus validadores y la paridad con las reglas;
//   - `FirestoreAccountAdminRepository` sobre la nube falsa de T-129;
//   - la entrada en «Nube y cuenta» (D3 y D4) y la pantalla «Administrar
//     cuentas», con el bloqueo en vivo;
//   - el aviso único al desactivarse la cuenta con la sesión abierta (D6);
//   - accesibilidad en 360×800 y 1366×690, claro y oscuro, letra 1.0/1.45/2.0,
//     y capturas sintéticas opcionales con
//     `--dart-define=T149_CAPTURAS=build/t149/e2/capturas`.
//
// Todo es sintético: uid-admin-1, uid-office-1, uid-dock-1, uid-nuevo-1 y un
// UID con la forma de los de Firebase. No hay correos ni contraseñas de nadie.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:baystream/core/design/design.dart';
import 'package:baystream/core/errors/failures.dart';
import 'package:baystream/features/vessel/data/repositories/firebase_session_repository.dart';
import 'package:baystream/features/vessel/data/repositories/firestore_account_admin_repository.dart';
import 'package:baystream/features/vessel/data/repositories/local_only_operation_sync.dart';
import 'package:baystream/features/vessel/data/repositories/local_vessel_repository_impl.dart';
import 'package:baystream/features/vessel/data/repositories/operation_sync_factory.dart'
    show openAccountAdminRepository;
import 'package:baystream/features/vessel/domain/entities/entities.dart';
import 'package:baystream/features/vessel/domain/repositories/account_admin_repository.dart';
import 'package:baystream/features/vessel/domain/repositories/session_repository.dart';
import 'package:baystream/features/vessel/presentation/pages/account_admin_page.dart';
import 'package:baystream/features/vessel/presentation/pages/cloud_page.dart';
import 'package:baystream/features/vessel/presentation/pages/vessel_overview_page.dart';
import 'package:baystream/features/vessel/presentation/providers/account_admin_providers.dart';
import 'package:baystream/features/vessel/presentation/providers/movement_log_provider.dart';
import 'package:baystream/features/vessel/presentation/providers/sync_providers.dart';
import 'package:baystream/features/vessel/presentation/providers/vessel_providers.dart';
import 'package:baystream/features/vessel/presentation/widgets/aviso_de_la_desactivacion.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/local_profile_test_support.dart';
import 'support/t117_oficina_support.dart' show t117CargarFuentes;
import 'support/t129_fake_firestore.dart';
import 'support/t131_cabeceras_support.dart';
import 'support/t74_movement_log_support.dart';
import 'support/t75_memory_log.dart';

/// La hora de la nube falsa y la de los documentos sintéticos.
final _fecha = DateTime.utc(2026, 12, 2, 18, 30);

/// Un administrador: oficina autorizada con `admin: true`.
const _admin = Operator(
    uid: 'uid-admin-1',
    name: 'Admin Uno',
    role: OperatorRole.office,
    authorized: true,
    isAdmin: true);

/// Un muelle.
const _muelle = Operator(
    uid: 'uid-dock-1', name: 'Muelle Uno', role: OperatorRole.dock);

/// El mismo muelle, desactivado.
const _muelleDesactivado = Operator(
    uid: 'uid-dock-1',
    name: 'Muelle Uno',
    role: OperatorRole.dock,
    authorized: false);

/// Una oficina sin el privilegio.
const _oficina = Operator(
    uid: 'uid-office-1', name: 'Ofi Uno', role: OperatorRole.office);

/// El administrador, cuando otro le quita el privilegio.
const _adminSinPrivilegio = Operator(
    uid: 'uid-admin-1', name: 'Admin Uno', role: OperatorRole.office);

/// El administrador, desactivado.
const _adminDesactivado = Operator(
    uid: 'uid-admin-1',
    name: 'Admin Uno',
    role: OperatorRole.office,
    authorized: false);

/// La forma de un UID de Firebase (28 caracteres).
const _uidDeFirebase = 'aB3xY9kQ2mN7pL4rT6wZ8cV1dE5f';

const _notaDeSpark =
    'Crea primero el usuario con correo y contraseña en Firebase Console '
    '(Authentication), copia su UID y regístralo aquí para darle acceso.';

/// Una cuenta sintética, con la hora y el autor de la nube falsa.
AuthorizedAccount _cuenta(String uid, String name, AccountRole rol,
        {bool activa = true}) =>
    AuthorizedAccount(
        uid: uid,
        name: name,
        role: rol.operatorRole,
        active: activa,
        isAdmin: rol.isAdmin,
        updatedAt: _fecha,
        updatedBy: 'uid-admin-1');

/// Las tres cuentas de la pantalla: el administrador que mira, una oficina
/// activa y un muelle desactivado.
List<AuthorizedAccount> _cuentasSinteticas() => [
      _cuenta('uid-admin-1', 'Admin Uno', AccountRole.admin),
      _cuenta('uid-office-1', 'Ofi Uno', AccountRole.office),
      _cuenta('uid-dock-1', 'Muelle Uno', AccountRole.dock, activa: false),
    ];

/// Un documento de la nube como lo escribe el repositorio.
Map<String, Object?> _documento(String name, AccountRole rol, {bool activa = true}) =>
    <String, Object?>{
      'name': name,
      'role': rol.operatorRole.name,
      'active': activa,
      'admin': rol.isAdmin,
      'updatedAt': Timestamp.fromDate(_fecha),
      'updatedBy': 'uid-admin-1',
    };

/// Espera a que [condicion] se cumpla, vuelta a vuelta del bucle de eventos.
Future<void> _hasta(bool Function() condicion, {int vueltas = 60}) async {
  for (var i = 0; i < vueltas && !condicion(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// La sesión de Firebase sin Firebase: solo `currentUser` y `authStateChanges`,
/// que es lo que lee `FirebaseSessionRepository` al entrar.
class _FakeAuth implements FirebaseAuth {
  final _cambios = StreamController<User?>.broadcast(sync: true);
  User? _actual;

  /// Entra con [uid], o sale si es nulo.
  void entra(String? uid) {
    _actual = uid == null ? null : _FakeUser(uid);
    _cambios.add(_actual);
  }

  @override
  User? get currentUser => _actual;

  @override
  Stream<User?> authStateChanges() => _cambios.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('auth falsa: ${invocation.memberName}');

  Future<void> close() => _cambios.close();
}

class _FakeUser implements User {
  _FakeUser(this.uid);

  @override
  final String uid;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('usuario falso: ${invocation.memberName}');
}

class _MemoryLastOperator implements LastOperatorStore {
  Operator? guardado;

  @override
  Operator? read() => guardado;

  @override
  Future<void> write(Operator? operator) async => guardado = operator;
}

/// Una sesión que la prueba cambia a mano, como lo haría la lista de
/// autorizados en tiempo real.
class _MemorySession implements SessionRepository {
  _MemorySession([this._current]);

  final _changes = StreamController<Operator?>.broadcast();
  Operator? _current;

  @override
  bool get supportsAccounts => true;

  @override
  Operator? get current => _current;

  void setOperator(Operator? next) {
    _current = next;
    _changes.add(next);
  }

  @override
  Stream<Operator?> watchOperator() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<Either<Failure, Operator>> signIn(String email, String password) async =>
      const Left(ServerFailure(message: 'no usado'));

  @override
  Future<Either<Failure, void>> signOut() async {
    setOperator(null);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> sendPasswordReset(String email) async =>
      const Right(null);

  @override
  Future<void> verify() async {}

  @override
  Future<void> dispose() => _changes.close();
}

/// El repositorio de la pantalla, en memoria.
class _MemoryAdminRepo implements AccountAdminRepository {
  _MemoryAdminRepo([List<AuthorizedAccount>? cuentas]) : cuentas = [...?cuentas];

  final _changes = StreamController<List<AuthorizedAccount>>.broadcast();
  final List<AuthorizedAccount> cuentas;

  /// Con valor, la escucha se cierra con ese error.
  Failure? falloDeLectura;

  /// Con valor, la próxima escritura falla con ese error y se limpia.
  Failure? falloDeEscritura;
  final autorizadas =
      <({String uid, String name, OperatorRole role, bool isAdmin, bool active})>[];
  final actualizadas = <AuthorizedAccount>[];
  int escuchas = 0;

  @override
  bool get supportsCloud => true;

  void _emitir() => _changes.add(sortedAccounts(cuentas));

  @override
  Stream<List<AuthorizedAccount>> watchAccounts() async* {
    escuchas++;
    final fallo = falloDeLectura;
    if (fallo != null) {
      yield* Stream<List<AuthorizedAccount>>.error(fallo);
      return;
    }
    yield sortedAccounts(cuentas);
    yield* _changes.stream;
  }

  @override
  Future<Either<Failure, void>> authorizeAccount({
    required String uid,
    required String name,
    required OperatorRole role,
    required bool isAdmin,
    required bool active,
  }) async {
    autorizadas
        .add((uid: uid, name: name, role: role, isAdmin: isAdmin, active: active));
    final fallo = falloDeEscritura;
    if (fallo != null) {
      falloDeEscritura = null;
      return Left(fallo);
    }
    cuentas.add(_cuenta(uid, name, AccountRole.of(role, isAdmin), activa: active));
    _emitir();
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> updateAccount(AuthorizedAccount account) async {
    actualizadas.add(account);
    final fallo = falloDeEscritura;
    if (fallo != null) {
      falloDeEscritura = null;
      return Left(fallo);
    }
    cuentas
      ..removeWhere((c) => c.uid == account.uid)
      ..add(account);
    _emitir();
    return const Right(null);
  }

  @override
  Future<void> dispose() => _changes.close();
}

/// Fija el tamaño de la ventana y la escala de la letra.
void _tamano(WidgetTester tester, Size tamano, [double letra = 1.0]) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = tamano;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = letra;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// La app de las pruebas de pantallas: el tema del producto y, por encima, la
/// sesión y el repositorio falsos. Sin Firebase ni almacén real.
Widget _app({
  required SessionRepository session,
  required AccountAdminRepository admin,
  bool muelle = true,
  bool oscuro = false,
  Widget? inicio,
  Key? clave,
  GlobalKey? captura,
}) =>
    ProviderScope(
      key: clave,
      overrides: [
        sessionRepositoryProvider.overrideWith((ref) async => session),
        accountAdminRepositoryProvider.overrideWith((ref) async => admin),
        operationSyncProvider
            .overrideWith((ref) async => const LocalOnlyOperationSync()),
        movementLogRepositoryProvider.overrideWith((ref) async => T75MemoryLog()),
      ],
      // Con `captura`, toda la app va dentro de un `RepaintBoundary` con esa
      // clave: los diálogos también, porque son rutas del mismo navegador.
      child: RepaintBoundary(
        key: captura,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: BayStreamTema.claro(muelle: muelle),
          darkTheme: BayStreamTema.oscuro(muelle: muelle),
          themeMode: oscuro ? ThemeMode.dark : ThemeMode.light,
          home: inicio ?? const AccountAdminPage(),
        ),
      ),
    );

/// Deja salir el aviso que esté en pantalla, para no dejar temporizadores.
Future<void> _quePaseElAviso(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 11));
  await tester.pumpAndSettle();
}

/// Lleva el widget a la vista, deja que se pinte y después lo toca. Sin el
/// cuadro en medio, el toque se calcula con la disposición de antes de
/// desplazar la lista y cae fuera del widget.
Future<void> _tocar(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

/// Vuelve arriba del todo en la lista de cuentas: lo que salió de pantalla
/// (la cabecera, los filtros, el conteo) no está construido hasta volver.
Future<void> _arriba(WidgetTester tester) async {
  await tester.drag(find.byKey(const ValueKey('accounts-list')), const Offset(0, 20000));
  await tester.pumpAndSettle();
}

/// Baja por la lista hasta que [finder] encuentra su widget. Con la fuente
/// cuadrada de las pruebas a letra 2.0, el texto introductorio ocupa casi
/// toda la pantalla y lo que sigue todavía no está construido.
Future<void> _bajarHasta(WidgetTester tester, Finder finder) async {
  for (var paso = 0; paso < 12 && finder.evaluate().isEmpty; paso++) {
    await tester.drag(find.byKey(const ValueKey('accounts-list')), const Offset(0, -300));
    await tester.pumpAndSettle();
  }
}

/// Baja al final de la lista de cuentas, donde están las tarjetas.
Future<void> _abajo(WidgetTester tester) async {
  await tester.drag(find.byKey(const ValueKey('accounts-list')), const Offset(0, -20000));
  await tester.pumpAndSettle();
}

Future<Uint8List> _capturarPng(WidgetTester tester, Key clave) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(clave));
  late Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
    image.dispose();
  });
  return bytes;
}

void _guardarCaptura(String nombre, Uint8List bytes) {
  expect(bytes.length, greaterThan(1000), reason: '$nombre debe tener imagen');
  if (_capturasDestino.isEmpty) return;
  File('$_capturasDestino/$nombre.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

const _capturasDestino = String.fromEnvironment('T149_CAPTURAS');

/// Una pantalla con un botón que abre la de cuentas, para probar «Volver».
class _Escalera extends StatelessWidget {
  const _Escalera();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: TextButton(
            key: const ValueKey('abrir-cuentas'),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(
                    builder: (_) => const AccountAdminPage())),
            child: const Text('Abrir cuentas'),
          ),
        ),
      );
}

/// El fallo de un resultado que tenía que fallar.
Failure _fallo(Either<Failure, void> resultado) {
  expect(resultado.isLeft(), isTrue, reason: 'debe fallar');
  return (resultado as Left).value as Failure;
}

FirebaseException _denegado() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

void main() {
  group('Operator.isAdmin (D1 y D2)', () {
    test('lee el administrador de la nube: oficina activa con admin == true',
        () async {
      final cloud = T129FakeFirestore();
      final auth = _FakeAuth();
      final store = _MemoryLastOperator();
      final session = FirebaseSessionRepository(auth, cloud.instance, store);
      addTearDown(session.dispose);
      addTearDown(auth.close);
      final vistos = <Operator?>[];
      final escucha = session.watchOperator().listen(vistos.add);
      addTearDown(escucha.cancel);

      cloud.server['authorized/uid-admin-1'] =
          _documento('Admin Uno', AccountRole.admin);
      // La sesión entrega su valor actual y después escucha: se le da una
      // vuelta antes de entrar, como en la app, donde la entrada tarda más.
      await _hasta(() => vistos.isNotEmpty);
      auth.entra('uid-admin-1');
      await _hasta(() => vistos.lastOrNull?.isAdmin == true);
      final admin = vistos.last;
      expect(admin?.isAdmin, isTrue, reason: 'la sesión emite al administrador');
      expect(admin?.role, OperatorRole.office,
          reason: 'para los clientes 1.0.4 sigue siendo oficina');
      expect(admin?.authorized, isTrue);
      // Lo que firma sigue siendo «office»: los clientes 1.0.4 lo leen bien.
      expect(admin?.author.toJson()['role'], 'office');
      expect(store.guardado?.isAdmin, isTrue,
          reason: 'la copia local guarda el privilegio');

      // Un muelle con `admin: true` (la nube no lo admite) se lee sin el
      // privilegio y sin dejar de estar autorizado.
      final muelleRaro = _documento('Muelle Uno', AccountRole.dock)
        ..['admin'] = true;
      cloud.server['authorized/uid-dock-1'] = muelleRaro;
      auth.entra('uid-dock-1');
      await _hasta(() =>
          vistos.lastOrNull?.uid == 'uid-dock-1' && vistos.lastOrNull?.authorized == true);
      expect(vistos.last?.role, OperatorRole.dock);
      expect(vistos.last?.isAdmin, isFalse);

      // Inactiva: deja de estar autorizada y de administrar.
      cloud.server['authorized/uid-dock-1']!['active'] = false;
      cloud.document('authorized/uid-dock-1').echo();
      await _hasta(() => vistos.lastOrNull?.authorized == false);
      expect(vistos.last?.isAdmin, isFalse);

      // Una cuenta antigua, sin `admin`, se lee sin el privilegio.
      cloud.server['authorized/uid-office-1'] = {
        'name': 'Ofi Uno',
        'role': 'office',
        'active': true,
      };
      auth.entra('uid-office-1');
      await _hasta(() =>
          vistos.lastOrNull?.uid == 'uid-office-1' && vistos.lastOrNull?.authorized == true);
      expect(vistos.last?.isAdmin, isFalse);
    });

    test('la copia local guarda isAdmin y una de 1.0.4 se lee como falso', () {
      final ida = _admin.toJson();
      expect(ida['isAdmin'], isTrue);
      expect(ida.keys.toSet(), {'uid', 'name', 'role', 'authorized', 'isAdmin'},
          reason: 'no se guarda nada más: ni correo ni contraseña');
      final vuelta = Operator.fromJson(Map<String, dynamic>.from(ida));
      expect(vuelta.copyWith(cached: false), _admin);
      expect(vuelta.cached, isTrue);

      // Lo que dejó escrito 1.0.4: sin `isAdmin`.
      final vieja = Operator.fromJson({
        'uid': 'uid-admin-1',
        'name': 'Admin Uno',
        'role': 'office',
        'authorized': true,
      });
      expect(vieja.isAdmin, isFalse);
      expect(vieja.cached, isTrue);

      // Un `isAdmin: true` que no cuadra con el resto no cuenta.
      const trucos = [
        {'uid': 'x', 'name': 'X', 'role': 'dock', 'authorized': true, 'isAdmin': true},
        {'uid': 'x', 'name': 'X', 'role': 'office', 'authorized': false, 'isAdmin': true},
        {'uid': 'x', 'name': 'X', 'role': 'admin', 'authorized': true, 'isAdmin': true},
      ];
      for (final json in trucos) {
        expect(Operator.fromJson(json).isAdmin, isFalse, reason: '$json');
      }
    });

    test('copyWith y props siguen la regla del administrador', () {
      expect(_admin.copyWith(name: 'Otro').isAdmin, isTrue);
      expect(_admin.copyWith(isAdmin: true), _admin);
      // Sin autorización o fuera de la oficina, deja de ser administrador.
      expect(_admin.copyWith(authorized: false).isAdmin, isFalse);
      expect(_admin.copyWith(role: OperatorRole.dock).isAdmin, isFalse);
      expect(_admin, isNot(_admin.copyWith(isAdmin: false)));
      expect(() => Operator(
              uid: 'uid-x', name: 'X', role: OperatorRole.dock, isAdmin: true),
          throwsAssertionError);
      expect(
          () => Operator(
              uid: 'uid-x',
              name: 'X',
              role: OperatorRole.office,
              authorized: false,
              isAdmin: true),
          throwsAssertionError);
    });

    test('OperatorRole y MovementAuthor no cambian (compatibilidad con 1.0.4)',
        () {
      expect(OperatorRole.values.map((r) => r.name), ['dock', 'office']);
      expect(_admin.author.role, OperatorRole.office);
      expect(_admin.author.toJson(), {
        'uid': 'uid-admin-1',
        'name': 'Admin Uno',
        'role': 'office',
      });
    });
  });

  group('AuthorizedAccount y sus validadores', () {
    AuthorizedAccount cuenta(AccountRole rol, {bool activa = true}) =>
        AuthorizedAccount(
            uid: 'uid-x',
            name: 'X',
            role: rol.operatorRole,
            active: activa,
            isAdmin: rol.isAdmin);

    test('uidProblem: de 4 a 128 caracteres de letras, números y _ . : -', () {
      expect(uidProblem('abcd'), isNull);
      expect(uidProblem('  uid-nuevo-1  '), isNull);
      expect(uidProblem('a' * 128), isNull);
      expect(uidProblem('A.b:c_d-e'), isNull);

      expect(uidProblem(''), contains('Falta el UID'));
      expect(uidProblem('   '), contains('Falta el UID'));
      expect(uidProblem('abc'), contains('entre 4 y 128'));
      expect(uidProblem('a' * 129), contains('entre 4 y 128'));
      for (final malo in ['ab cd', 'ab/cd', 'ab@cd', 'añcd', 'ab-cd!']) {
        expect(uidProblem(malo), contains('signos'), reason: malo);
      }
    });

    test('nameProblem: de 1 a 80, sin contar los espacios de los extremos', () {
      expect(nameProblem('A'), isNull);
      expect(nameProblem('  Nuevo Uno  '), isNull);
      expect(nameProblem('n' * 80), isNull);
      expect(nameProblem(''), contains('Falta el nombre'));
      expect(nameProblem('   '), contains('Falta el nombre'));
      expect(nameProblem('n' * 81), contains('admite hasta 80'));
    });

    test('roleProblem y la invariante: el administrador es una oficina', () {
      expect(roleProblem(OperatorRole.dock, false), isNull);
      expect(roleProblem(OperatorRole.office, false), isNull);
      expect(roleProblem(OperatorRole.office, true), isNull);
      expect(roleProblem(OperatorRole.dock, true), contains('cuenta de oficina'));
      expect(
          () => AuthorizedAccount(
              uid: 'uid-x',
              name: 'X',
              role: OperatorRole.dock,
              active: true,
              isAdmin: true),
          throwsAssertionError);
      // Una cuenta sin UID no se construye.
      expect(
          () => AuthorizedAccount(
              uid: '',
              name: 'X',
              role: OperatorRole.dock,
              active: true,
              isAdmin: false),
          throwsAssertionError);
    });

    test('los tres roles se guardan como role + admin', () {
      for (final rol in AccountRole.values) {
        expect(cuenta(rol).accountRole, rol);
        expect(cuenta(rol).isAdmin, rol.isAdmin);
        expect(cuenta(rol).role, rol.operatorRole);
        expect(AccountRole.of(rol.operatorRole, rol.isAdmin), rol);
      }
      expect(AccountRole.admin.operatorRole, OperatorRole.office);
      expect(cuenta(AccountRole.admin).props, isNot(cuenta(AccountRole.office).props));
    });

    test('lista: activas primero y luego por nombre sin distinguir mayúsculas',
        () {
      AuthorizedAccount con(String uid, String name, AccountRole rol,
              {bool activa = true}) =>
          AuthorizedAccount(
              uid: uid, name: name, role: rol.operatorRole, active: activa, isAdmin: rol.isAdmin);
      final entrada = [
        con('uid-3', 'zofi', AccountRole.office),
        con('uid-1', 'Muelle uno', AccountRole.dock, activa: false),
        con('uid-4', 'Admin uno', AccountRole.admin),
        con('uid-2', 'OFI cero', AccountRole.office),
        con('uid-0', 'muelle cero', AccountRole.dock, activa: false),
      ];
      expect(sortedAccounts(entrada).map((c) => c.uid),
          ['uid-4', 'uid-2', 'uid-3', 'uid-0', 'uid-1']);
      // Con el mismo nombre, el UID desempata: el orden no cambia entre vistas.
      final gemelas = [
        con('uid-b', 'Igual', AccountRole.dock),
        con('uid-a', 'igual', AccountRole.dock),
      ];
      expect(sortedAccounts(gemelas.reversed), sortedAccounts(gemelas));
      expect(entrada.map((c) => c.uid), ['uid-3', 'uid-1', 'uid-4', 'uid-2', 'uid-0'],
          reason: 'sortedAccounts no cambia la lista que recibe');
    });

    test('paridad con docs/T149-firestore.rules.propuesta', () {
      final rules = File('docs/T149-firestore.rules.propuesta').readAsStringSync();
      final funcion = rules.substring(
          rules.indexOf('function validAuthorizedFields(d) {'));
      final lista =
          RegExp(r'let fields = \[([^\]]*)\];').firstMatch(funcion)!.group(1)!;
      final campos =
          RegExp(r"'([A-Za-z]+)'").allMatches(lista).map((m) => m.group(1)!).toList();

      final documento = FirestoreAccountAdminRepository.documentFor(
          name: 'Nuevo Uno',
          role: OperatorRole.office,
          active: true,
          isAdmin: false,
          updatedBy: 'uid-admin-1');
      expect(documento.keys.toList(), FirestoreAccountAdminRepository.documentFields);
      expect(campos, FirestoreAccountAdminRepository.documentFields);
      expect(campos, hasLength(6));
      expect(campos, isNot(contains('email')), reason: 'sin correo');
      expect(campos, isNot(contains('password')), reason: 'sin contraseña');
      expect(rules, contains("id.matches('${AuthorizedAccount.uidPattern.pattern}')"));
      expect(funcion, contains('d.name.size() <= ${AuthorizedAccount.maxNameLength}'));
      expect(funcion, contains("(!d.admin || d.role == 'office')"));
    });

    test('fromDocument tolera lo antiguo y lo que no cuadra', () {
      final completa = FirestoreAccountAdminRepository.fromDocument('uid-admin-1', {
        'name': ' Admin Uno ',
        'role': 'office',
        'active': true,
        'admin': true,
        'updatedAt': Timestamp.fromDate(_fecha),
        'updatedBy': ' uid-admin-1 ',
      });
      expect(completa.uid, 'uid-admin-1');
      expect(completa.name, 'Admin Uno');
      expect(completa.accountRole, AccountRole.admin);
      expect(completa.updatedAt?.toUtc(), _fecha);
      expect(completa.updatedBy, 'uid-admin-1');

      final vieja = FirestoreAccountAdminRepository.fromDocument('uid-office-1', {
        'name': 'Ofi Uno',
        'role': 'office',
        'active': true,
      });
      expect(vieja.accountRole, AccountRole.office);
      expect(vieja.updatedAt, isNull);
      expect(vieja.updatedBy, isNull);

      // Rol desconocido y `admin` fuera de la oficina: muelle sin privilegio.
      final rara = FirestoreAccountAdminRepository.fromDocument('uid-x', {
        'name': '',
        'role': 'admin',
        'active': true,
        'admin': true,
        'updatedAt': '2026-12-02T18:30:00Z',
      });
      expect(rara.role, OperatorRole.dock);
      expect(rara.isAdmin, isFalse);
      expect(rara.name, isEmpty);
      expect(rara.updatedAt?.toUtc(), _fecha);
    });
  });
  group('FirestoreAccountAdminRepository con T129FakeFirestore', () {
    /// Una nube falsa con el administrador dentro y el repositorio abierto.
    ({T129FakeFirestore cloud, _MemorySession session, FirestoreAccountAdminRepository repo})
        abrir({Duration plazo = FirestoreAccountAdminRepository.defaultNetworkTimeout}) {
      final cloud = T129FakeFirestore(clock: () => _fecha);
      final session = _MemorySession(_admin);
      final repo = FirestoreAccountAdminRepository(cloud.instance, session,
          networkTimeout: plazo);
      addTearDown(() async {
        await repo.dispose();
        await session.dispose();
      });
      return (cloud: cloud, session: session, repo: repo);
    }

    // Este orden importa: la sesión entrega su valor antes de que el mirón
    // pida la lista. Con el generador anterior (`yield` y después suscribirse)
    // la primera instantánea se perdia aquí y la lista quedaba vacía.
    test('lista en vivo: activas primero y por nombre sin mayúsculas', () async {
      final (:cloud, session: _, :repo) = abrir();
      cloud.server['authorized/uid-dock-1'] =
          _documento('Muelle uno', AccountRole.dock, activa: false);
      cloud.server['authorized/uid-admin-1'] =
          _documento('Admin uno', AccountRole.admin);
      cloud.server['authorized/uid-office-1'] =
          _documento('Zofi uno', AccountRole.office);
      cloud.server['authorized/uid-office-0'] = {
        'name': 'ofi cero',
        'role': 'office',
        'active': true,
      };

      expect(cloud.collectionListeners('authorized'), 0,
          reason: 'nadie mira la lista: no se abre la escucha');
      final vistos = <List<AuthorizedAccount>>[];
      final escucha = repo.watchAccounts().listen(vistos.add);
      addTearDown(escucha.cancel);
      await _hasta(() => vistos.lastOrNull?.isNotEmpty == true);
      expect(cloud.collectionListeners('authorized'), 1);
      final lista = vistos.last;
      expect(lista.map((c) => c.uid).toList(),
          ['uid-admin-1', 'uid-office-0', 'uid-office-1', 'uid-dock-1']);
      expect(lista.first.accountRole, AccountRole.admin);
      expect(lista.first.updatedAt?.toUtc(), _fecha);
      expect(lista.first.updatedBy, 'uid-admin-1');
      expect(lista.last.active, isFalse);
      expect(lista[1].isAdmin, isFalse, reason: 'la de tres campos no trae admin');

      // Un cambio hecho en otro equipo llega por la escucha, en su lugar.
      cloud.server['authorized/uid-nuevo-1'] =
          _documento('AAA nueva', AccountRole.dock);
      await _hasta(() => false, vueltas: 5);
      expect(vistos.last, hasLength(4), reason: 'la nube falsa no avisa sola');
      cloud.emitCollection('authorized');
      await _hasta(() => vistos.last.length == 5);
      expect(vistos.last.map((c) => c.uid).toList(), [
        'uid-nuevo-1',
        'uid-admin-1',
        'uid-office-0',
        'uid-office-1',
        'uid-dock-1',
      ]);
    });

    test('dos mirones a la vez, y uno que llega después, ven lo mismo', () async {
      final (:cloud, session: _, :repo) = abrir();
      cloud.server['authorized/uid-dock-1'] = _documento('Muelle Uno', AccountRole.dock);
      final delPrimero = <List<AuthorizedAccount>>[];
      final delSegundo = <List<AuthorizedAccount>>[];
      final primero = repo.watchAccounts().listen(delPrimero.add);
      addTearDown(primero.cancel);
      await _hasta(() => delPrimero.lastOrNull?.length == 1);

      // El segundo llega cuando la lista ya cambió: recibe lo que hay ahora.
      cloud.server['authorized/uid-office-1'] = _documento('Ofi Uno', AccountRole.office);
      cloud.emitCollection('authorized');
      await _hasta(() => delPrimero.lastOrNull?.length == 2);
      final segundo = repo.watchAccounts().listen(delSegundo.add);
      addTearDown(segundo.cancel);
      await _hasta(() => delSegundo.lastOrNull?.length == 2);
      expect(delSegundo.first.map((c) => c.uid), delPrimero.last.map((c) => c.uid),
          reason: 'su primer valor es el actual, sin esperar otro cambio');
      expect(cloud.collectionListeners('authorized'), 1, reason: 'una sola escucha de la nube');

      // Un cambio llega a los dos.
      cloud.server['authorized/uid-nuevo-1'] = _documento('Nuevo Uno', AccountRole.dock);
      cloud.emitCollection('authorized');
      await _hasta(() =>
          delPrimero.lastOrNull?.length == 3 && delSegundo.lastOrNull?.length == 3);
      expect(delPrimero.last, delSegundo.last);

      // Si uno se va, la escucha sigue para el otro; si se van todos, se cierra.
      await primero.cancel();
      await _hasta(() => false, vueltas: 5);
      expect(cloud.collectionListeners('authorized'), 1);
      await segundo.cancel();
      await _hasta(() => cloud.collectionListeners('authorized') == 0);
    });

    test('authorizeAccount escribe los 6 campos exactos y no pisa un UID que ya está',
        () async {
      final (:cloud, session: _, :repo) = abrir();

      final creada = await repo.authorizeAccount(
          uid: '  uid-nuevo-1  ',
          name: '  Nuevo Uno  ',
          role: OperatorRole.office,
          isAdmin: false,
          active: true);
      expect(creada.isRight(), isTrue);
      expect(cloud.server['authorized/uid-nuevo-1'],
          _documento('Nuevo Uno', AccountRole.office));

      // El mismo UID otra vez: esa cuenta se edita desde la lista.
      final repetida = _fallo(await repo.authorizeAccount(
          uid: 'uid-nuevo-1',
          name: 'Otro Nombre',
          role: OperatorRole.dock,
          isAdmin: false,
          active: false));
      expect(repetida, isA<ValidationFailure>());
      expect((repetida as ValidationFailure).field, 'uid');
      expect(repetida.message, contains('ya está autorizado'));
      expect(repetida.message, contains('desde la lista'));
      expect(cloud.server['authorized/uid-nuevo-1'], _documento('Nuevo Uno', AccountRole.office),
          reason: 'la cuenta que ya existía queda como estaba');

      // Un segundo administrador, y una cuenta que nace desactivada.
      expect(
          (await repo.authorizeAccount(
                  uid: 'uid-admin-2',
                  name: 'Admin Dos',
                  role: OperatorRole.office,
                  isAdmin: true,
                  active: true))
              .isRight(),
          isTrue);
      expect(cloud.server['authorized/uid-admin-2'],
          _documento('Admin Dos', AccountRole.admin));
      expect(
          (await repo.authorizeAccount(
                  uid: 'uid-dock-9',
                  name: 'Muelle Nueve',
                  role: OperatorRole.dock,
                  isAdmin: false,
                  active: false))
              .isRight(),
          isTrue);
      expect(cloud.server['authorized/uid-dock-9'],
          _documento('Muelle Nueve', AccountRole.dock, activa: false));
    });

    test('updateAccount exige que la cuenta exista y normaliza una de 3 campos',
        () async {
      final (:cloud, session: _, :repo) = abrir();
      AuthorizedAccount con(AccountRole rol, {String nombre = 'Muelle Uno', bool activa = true}) =>
          AuthorizedAccount(
              uid: 'uid-dock-1',
              name: nombre,
              role: rol.operatorRole,
              active: activa,
              isAdmin: rol.isAdmin);

      // La cuenta que ya no está: no se crea con un `set` a ciegas.
      final fantasma = _fallo(await repo.updateAccount(const AuthorizedAccount(
          uid: 'uid-fantasma',
          name: 'Fantasma',
          role: OperatorRole.dock,
          active: true,
          isAdmin: false)));
      expect(fantasma, isA<ValidationFailure>());
      expect((fantasma as ValidationFailure).field, 'uid');
      expect(cloud.server.containsKey('authorized/uid-fantasma'), isFalse);

      // La antigua de tres campos: al guardarla queda con los seis.
      cloud.server['authorized/uid-dock-1'] = {
        'name': 'Muelle Uno',
        'role': 'dock',
        'active': true,
      };
      final guardada = await repo.updateAccount(con(AccountRole.dock,
          nombre: ' Muelle Renombrado ', activa: false));
      expect(guardada.isRight(), isTrue);
      expect(cloud.server['authorized/uid-dock-1'],
          _documento('Muelle Renombrado', AccountRole.dock, activa: false));

      // Cambiar de rol: de muelle a oficina.
      expect(
          (await repo.updateAccount(con(AccountRole.office,
                  nombre: 'Muelle Renombrado', activa: false)))
              .isRight(),
          isTrue);
      expect(cloud.server['authorized/uid-dock-1'],
          _documento('Muelle Renombrado', AccountRole.office, activa: false));
    });

    test('nadie se desactiva ni se degrada a sí mismo', () async {
      final (:cloud, session: _, :repo) = abrir();
      cloud.server['authorized/uid-admin-1'] =
          _documento('Admin Uno', AccountRole.admin);

      Future<Failure?> intento(AccountRole rol,
          {bool activa = true, String nombre = 'Admin Uno'}) async {
        final resultado = await repo.updateAccount(AuthorizedAccount(
            uid: 'uid-admin-1',
            name: nombre,
            role: rol.operatorRole,
            active: activa,
            isAdmin: rol.isAdmin));
        return resultado.isLeft() ? _fallo(resultado) : null;
      }

      final desactivada = await intento(AccountRole.admin, activa: false);
      expect(desactivada, isA<ValidationFailure>());
      expect(desactivada?.message, contains('al menos un administrador activo'));
      final sinPrivilegio = await intento(AccountRole.office);
      expect(sinPrivilegio, isA<ValidationFailure>());
      expect(sinPrivilegio?.message, contains('al menos un administrador activo'));
      final aMuelle = await intento(AccountRole.dock);
      expect(aMuelle, isA<ValidationFailure>());

      // El documento no se tocó en ningún intento.
      expect(cloud.server['authorized/uid-admin-1'],
          _documento('Admin Uno', AccountRole.admin));

      // En la propia cuenta solo cambia el nombre.
      final renombrada = await intento(AccountRole.admin, nombre: ' Admin Renombrado ');
      expect(renombrada, isNull);
      expect(cloud.server['authorized/uid-admin-1'],
          _documento('Admin Renombrado', AccountRole.admin));
    });

    test('quien no es administrador ni escucha ni escribe', () async {
      final cloud = T129FakeFirestore(clock: () => _fecha);
      final casos = <(String, Operator?)>[
        ('oficina', const Operator(uid: 'uid-office-1', name: 'Ofi Uno', role: OperatorRole.office)),
        ('muelle', _muelle),
        ('sin sesión', null),
      ];
      for (final (nombre, quien) in casos) {
        final session = _MemorySession(quien);
        final repo = FirestoreAccountAdminRepository(cloud.instance, session);
        final vistos = <List<AuthorizedAccount>>[];
        final escucha = repo.watchAccounts().listen(vistos.add);
        await _hasta(() => vistos.isNotEmpty);
        expect(vistos.last, isEmpty, reason: nombre);
        expect(cloud.collectionListeners('authorized'), 0,
            reason: '$nombre: sin administrador no se abre la escucha');

        final codigo = quien == null ? 'no_session' : 'not_admin';
        expect(
            _fallo(await repo.authorizeAccount(
                    uid: 'uid-nuevo-1',
                    name: 'Nuevo Uno',
                    role: OperatorRole.dock,
                    isAdmin: false,
                    active: true))
                .code,
            codigo,
            reason: '$nombre no autoriza');
        expect(
            _fallo(await repo.updateAccount(const AuthorizedAccount(
                    uid: 'uid-office-1',
                    name: 'Ofi Uno',
                    role: OperatorRole.dock,
                    active: true,
                    isAdmin: false)))
                .code,
            codigo,
            reason: '$nombre no edita');
        expect(cloud.server, isEmpty, reason: '$nombre: nada llega a la nube');

        await escucha.cancel();
        await repo.dispose();
        await session.dispose();
      }
    });

    test('lo que la nube rechazaría se rechaza en el cliente, sin escribir', () async {
      final (:cloud, session: _, :repo) = abrir();

      Future<Failure?> intento({
        required String uid,
        required String name,
        required OperatorRole role,
        required bool isAdmin,
      }) async {
        final resultado = await repo.authorizeAccount(
            uid: uid, name: name, role: role, isAdmin: isAdmin, active: true);
        return resultado.isLeft() ? _fallo(resultado) : null;
      }

      final uidCorto = await intento(
          uid: 'ab', name: 'Nuevo Uno', role: OperatorRole.dock, isAdmin: false);
      expect((uidCorto as ValidationFailure).field, 'uid');
      final sinNombre = await intento(
          uid: 'uid-nuevo-1', name: '  ', role: OperatorRole.dock, isAdmin: false);
      expect((sinNombre as ValidationFailure).field, 'name');
      final nombreLargo = await intento(
          uid: 'uid-nuevo-1', name: 'n' * 81, role: OperatorRole.dock, isAdmin: false);
      expect((nombreLargo as ValidationFailure).field, 'name');
      final muelleAdmin = await intento(
          uid: 'uid-nuevo-1', name: 'Nuevo Uno', role: OperatorRole.dock, isAdmin: true);
      expect((muelleAdmin as ValidationFailure).field, 'role');
      final propio = await intento(
          uid: 'uid-admin-1', name: 'Nuevo Uno', role: OperatorRole.dock, isAdmin: false);
      expect((propio as ValidationFailure).field, 'uid');
      expect(propio.message, contains('tu propia cuenta'));

      expect(cloud.server, isEmpty, reason: 'nada de esto llega a la transacción');
    });

    test('al perder isAdmin o authorized cancela la escucha de inmediato', () async {
      final (:cloud, :session, :repo) = abrir();
      cloud.server['authorized/uid-dock-1'] = _documento('Muelle Uno', AccountRole.dock);
      final vistos = <List<AuthorizedAccount>>[];
      final escucha = repo.watchAccounts().listen(vistos.add);
      addTearDown(escucha.cancel);
      await _hasta(() => vistos.lastOrNull?.isNotEmpty == true);
      expect(cloud.collectionListeners('authorized'), 1);

      // Pierde solo el privilegio: la escucha se cierra y la lista se vacía.
      session.setOperator(_admin.copyWith(isAdmin: false));
      await _hasta(() => cloud.collectionListeners('authorized') == 0);
      expect(vistos.last, isEmpty);

      // Lo que cambie en la nube desde entonces no entra.
      cloud.server['authorized/uid-office-1'] = _documento('Ofi Uno', AccountRole.office);
      cloud.emitCollection('authorized');
      await _hasta(() => false, vueltas: 5);
      expect(vistos.last, isEmpty);

      // Recupera el privilegio: la escucha se vuelve a abrir sola.
      session.setOperator(_admin);
      await _hasta(() => vistos.lastOrNull?.isNotEmpty == true);
      expect(cloud.collectionListeners('authorized'), 1);
      expect(vistos.last.map((c) => c.uid).toList(), ['uid-dock-1', 'uid-office-1']);

      // Pierde la autorización: se cierra otra vez.
      session.setOperator(const Operator(
          uid: 'uid-admin-1', name: 'Admin Uno', role: OperatorRole.office, authorized: false));
      await _hasta(() => cloud.collectionListeners('authorized') == 0);
      expect(vistos.last, isEmpty);

      // Cierra sesión: sigue cerrada.
      session.setOperator(null);
      await _hasta(() => false, vueltas: 5);
      expect(cloud.collectionListeners('authorized'), 0);
      expect(vistos.last, isEmpty);

      // Al irse el último que mira, también se cierra.
      session.setOperator(_admin);
      await _hasta(() => cloud.collectionListeners('authorized') == 1);
      await escucha.cancel();
      await _hasta(() => cloud.collectionListeners('authorized') == 0);
    });

    test('si la nube rechaza la lectura se suelta la escucha y se puede volver a intentar',
        () async {
      final (:cloud, :session, :repo) = abrir();
      cloud.server['authorized/uid-dock-1'] = _documento('Muelle Uno', AccountRole.dock);
      final vistos = <List<AuthorizedAccount>>[];
      final errores = <Object>[];
      final escucha = repo.watchAccounts().listen(vistos.add, onError: errores.add);
      addTearDown(escucha.cancel);
      await _hasta(() => vistos.lastOrNull?.isNotEmpty == true);

      cloud.failCollection('authorized', _denegado());
      await _hasta(() => errores.isNotEmpty);
      final fallo = errores.single as FirestoreFailure;
      expect(fallo.code, 'permission-denied');
      expect(fallo.message, contains('administrador'));
      expect(vistos.last, isEmpty);
      expect(cloud.collectionListeners('authorized'), 0,
          reason: 'la escucha que falló se suelta');

      // Una petición nueva abre la escucha otra vez.
      final segunda = repo.watchAccounts().listen(vistos.add, onError: errores.add);
      addTearDown(segunda.cancel);
      await _hasta(() =>
          cloud.collectionListeners('authorized') == 1 && vistos.lastOrNull?.isNotEmpty == true);
      expect(vistos.last.single.uid, 'uid-dock-1');
    });

    test('un fallo de la nube al escribir llega con la causa y la acción', () async {
      final (:cloud, session: _, :repo) = abrir();
      Future<Either<Failure, void>> crear() => repo.authorizeAccount(
          uid: 'uid-nuevo-1',
          name: 'Nuevo Uno',
          role: OperatorRole.dock,
          isAdmin: false,
          active: true);

      cloud.failNextTransactionCode = 'permission-denied';
      final denegado = _fallo(await crear());
      expect(denegado, isA<FirestoreFailure>());
      expect(denegado.code, 'permission-denied');
      expect(denegado.message, contains('administrador'));

      cloud.failNextTransactionCode = 'unavailable';
      final sinRed = _fallo(await crear());
      expect(sinRed.code, 'unavailable');
      expect(sinRed.message, contains('Sin conexión'));

      cloud.failNextTransactionCode = 'aborted';
      final raro = _fallo(await crear());
      expect(raro.code, 'aborted');
      expect(raro.message, contains('no reconoce'));

      expect(cloud.server, isEmpty);
    });

    test('sin respuesta de la nube vence el plazo de 45 s', () async {
      expect(FirestoreAccountAdminRepository.defaultNetworkTimeout,
          const Duration(seconds: 45));
      final (:cloud, session: _, :repo) =
          abrir(plazo: const Duration(milliseconds: 40));
      // Una transacción que no termina ocupa la cola de la nube falsa: la
      // siguiente se queda esperando y vence su plazo.
      unawaited(cloud.instance.runTransaction<void>((_) => Completer<void>().future));
      final lento = _fallo(await repo.authorizeAccount(
          uid: 'uid-nuevo-1',
          name: 'Nuevo Uno',
          role: OperatorRole.dock,
          isAdmin: false,
          active: true));
      expect(lento.code, 'timeout');
      expect(lento.message, contains('Sin respuesta'));
      expect(cloud.server, isEmpty);
    });

    test('dispose() suelta la escucha y la sesión, sin StateError', () async {
      final (:cloud, :session, :repo) = abrir();
      cloud.server['authorized/uid-dock-1'] = _documento('Muelle Uno', AccountRole.dock);
      final vistos = <List<AuthorizedAccount>>[];
      final escucha = repo.watchAccounts().listen(vistos.add);
      addTearDown(escucha.cancel);
      await _hasta(() => vistos.lastOrNull?.isNotEmpty == true);
      expect(cloud.collectionListeners('authorized'), 1);
      // Sin administrador la lista queda vacía antes de soltar.
      session.setOperator(null);
      await _hasta(() => cloud.collectionListeners('authorized') == 0);

      await repo.dispose();
      expect(cloud.collectionListeners('authorized'), 0);

      // Cambios de sesión después de dispose no tocan nada.
      session.setOperator(_admin);
      session.setOperator(_admin.copyWith(isAdmin: false));
      session.setOperator(null);
      await _hasta(() => false, vueltas: 5);
      expect(cloud.collectionListeners('authorized'), 0);
      // Una petición después de dispose termina en seguida, sin escuchar.
      expect(await repo.watchAccounts().toList(), [[]]);
    });
  });

  group('sin la nube: el adaptador local y la fábrica', () {
    test('la lista está vacía y las escrituras se rechazan con el texto de siempre',
        () async {
      const repo = LocalOnlyAccountAdminRepository();
      expect(repo.supportsCloud, isFalse);
      expect(await repo.watchAccounts().toList(), [[]]);

      final crear = _fallo(await repo.authorizeAccount(
          uid: 'uid-nuevo-1',
          name: 'Nuevo Uno',
          role: OperatorRole.dock,
          isAdmin: false,
          active: true));
      expect(crear.code, 'no_cloud');
      final editar = _fallo(await repo.updateAccount(const AuthorizedAccount(
          uid: 'uid-x', name: 'X', role: OperatorRole.dock, active: true, isAdmin: false)));
      expect(editar.code, 'no_cloud');
      // T-112: el mismo texto que la sincronización sin nube.
      expect(crear.message, editar.message);
      expect(crear.message,
          _fallo(await const LocalOnlyOperationSync().close('x')).message);
      expect(crear.message, startsWith('Esta compilación no tiene la nube configurada'));
      await repo.dispose();
    });

    test('sin Firebase la fábrica entrega el adaptador sin nube', () {
      expect(openAccountAdminRepository(const LocalSessionRepository()),
          isA<LocalOnlyAccountAdminRepository>());
    });

    test('puedeAdministrarCuentasProvider sigue a la sesión en vivo', () async {
      final session = _MemorySession(_admin);
      addTearDown(session.dispose);
      final container = ProviderContainer(overrides: [
        sessionRepositoryProvider.overrideWith((ref) async => session),
      ]);
      addTearDown(container.dispose);
      final vivo = container.listen(puedeAdministrarCuentasProvider, (_, __) {});
      addTearDown(vivo.close);

      await _hasta(() => container.read(puedeAdministrarCuentasProvider) == true);
      session.setOperator(const Operator(
          uid: 'uid-admin-1', name: 'Admin Uno', role: OperatorRole.office));
      await _hasta(() => container.read(puedeAdministrarCuentasProvider) == false);
      session.setOperator(_admin);
      await _hasta(() => container.read(puedeAdministrarCuentasProvider) == true);
      session.setOperator(_muelle);
      await _hasta(() => container.read(puedeAdministrarCuentasProvider) == false);
      session.setOperator(null);
      await _hasta(() => false, vueltas: 5);
      expect(container.read(puedeAdministrarCuentasProvider), isFalse);
    });
  });
  group('la entrada en «Nube y cuenta» (D3 y D4)', () {
    testWidgets(
        'el administrador autorizado lee «Oficina · Administrador» y entra con el botón',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      final session = _MemorySession(_admin);
      final admin = _MemoryAdminRepo(_cuentasSinteticas());
      addTearDown(() async {
        await admin.dispose();
        await session.dispose();
      });
      await tester
          .pumpWidget(_app(session: session, admin: admin, inicio: const CloudPage()));
      await tester.pumpAndSettle();

      expect(find.text('Admin Uno · Oficina · Administrador'), findsOneWidget);
      expect(find.text('Cuenta autorizada'), findsOneWidget);
      final boton = find.byKey(const ValueKey('admin-accounts-button'));
      expect(boton, findsOneWidget);
      expect(find.text('Administrar cuentas'), findsOneWidget);
      // Táctil: 48 dp o más, en alto y en ancho.
      expect(tester.getSize(boton).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(boton).width, greaterThanOrEqualTo(48));

      await _tocar(tester, boton);
      await tester.pumpAndSettle();
      expect(find.byType(AccountAdminPage), findsOneWidget);
      expect(find.byKey(const ValueKey('account-card-uid-office-1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'la oficina, el muelle y un administrador sin autorizar no ven el botón',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      final casos = <(Operator, String)>[
        (_oficina, 'Ofi Uno · Oficina'),
        (_muelle, 'Muelle Uno · Muelle'),
        (_adminDesactivado, 'Admin Uno · Oficina'),
      ];
      for (final (actor, etiqueta) in casos) {
        final session = _MemorySession(actor);
        final admin = _MemoryAdminRepo(_cuentasSinteticas());
        await tester.pumpWidget(_app(
            session: session,
            admin: admin,
            inicio: const CloudPage(),
            clave: ValueKey('nube-${actor.uid}-${actor.authorized}-${actor.role.name}')));
        await tester.pumpAndSettle();
        expect(find.text(etiqueta), findsOneWidget);
        expect(find.byKey(const ValueKey('admin-accounts-button')), findsNothing,
            reason: etiqueta);
        expect(find.text('Administrar cuentas'), findsNothing, reason: etiqueta);
        expect(tester.takeException(), isNull, reason: etiqueta);
        await tester.pumpWidget(const SizedBox());
        await admin.dispose();
        await session.dispose();
      }
    });
  });

  group('la pantalla «Administrar cuentas»', () {
    /// Monta la pantalla con [cuentas] y la sesión del administrador.
    Future<({ _MemorySession session, _MemoryAdminRepo admin })> montar(
        WidgetTester tester, List<AuthorizedAccount> cuentas,
        {Widget? inicio}) async {
      final session = _MemorySession(_admin);
      final admin = _MemoryAdminRepo(cuentas);
      addTearDown(() async {
        await admin.dispose();
        await session.dispose();
      });
      await tester.pumpWidget(_app(session: session, admin: admin, inicio: inicio));
      await tester.pumpAndSettle();
      return (session: session, admin: admin);
    }

    testWidgets('lista las cuentas con su rol y su estado, y filtra sin perder el conteo',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      await montar(tester, _cuentasSinteticas());

      expect(find.text('Administrar cuentas'), findsOneWidget);
      expect(find.text('2 activas · 1 desactivada'), findsOneWidget);
      expect(find.byKey(const ValueKey('accounts-shown')), findsNothing);
      for (final uid in ['uid-admin-1', 'uid-office-1', 'uid-dock-1']) {
        expect(find.byKey(ValueKey('account-card-$uid')), findsOneWidget);
      }
      // El orden de la lista: activas primero y luego por nombre.
      double alto(String uid) =>
          tester.getTopLeft(find.byKey(ValueKey('account-card-$uid'))).dy;
      expect(alto('uid-admin-1'), lessThan(alto('uid-office-1')));
      expect(alto('uid-office-1'), lessThan(alto('uid-dock-1')));
      // El estado con texto, no solo con color.
      expect(find.text('Rol: Administrador'), findsOneWidget);
      expect(find.text('Rol: Oficina'), findsOneWidget);
      expect(find.text('Rol: Muelle'), findsOneWidget);
      expect(find.text('Activa'), findsNWidgets(2));
      expect(find.text('Desactivada'), findsOneWidget);

      // «Tu cuenta»: se reconoce y no se puede desactivar; a la otra sí.
      expect(find.text('Tu cuenta'), findsOneWidget);
      expect(find.byKey(const ValueKey('account-own-note')), findsOneWidget);
      expect(
          tester
              .widget<OutlinedButton>(
                  find.byKey(const ValueKey('account-deactivate-uid-admin-1')))
              .onPressed,
          isNull,
          reason: 'nadie se desactiva a sí mismo');
      expect(
          tester
              .widget<OutlinedButton>(
                  find.byKey(const ValueKey('account-deactivate-uid-office-1')))
              .onPressed,
          isNotNull);

      // Filtros: el conteo no se mueve, la lista sí.
      final desactivadas = find.byKey(const ValueKey('account-filter-desactivadas'));
      await _tocar(tester, desactivadas);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('account-card-uid-dock-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('account-card-uid-admin-1')), findsNothing);
      expect(find.byKey(const ValueKey('account-card-uid-office-1')), findsNothing);
      expect(find.text('Se ven 1 cuenta de 3.'), findsOneWidget);
      expect(find.text('2 activas · 1 desactivada'), findsOneWidget);

      final activas = find.byKey(const ValueKey('account-filter-activas'));
      await tester.tap(activas);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('account-card-uid-dock-1')), findsNothing);
      expect(find.byKey(const ValueKey('account-card-uid-office-1')), findsOneWidget);
      expect(find.text('Se ven 2 cuentas de 3.'), findsOneWidget);

      final todas = find.byKey(const ValueKey('account-filter-todas'));
      await tester.tap(todas);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('account-card-uid-dock-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('accounts-shown')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('enseña el UID abreviado y el botón copia el entero', (tester) async {
      _tamano(tester, const Size(360, 800));
      await montar(tester, [
        ..._cuentasSinteticas(),
        _cuenta(_uidDeFirebase, 'Muelle Dos', AccountRole.dock, activa: false),
      ]);
      expect(find.text('aB3xY9kQ…dE5f'), findsOneWidget);
      expect(find.textContaining(_uidDeFirebase), findsNothing,
          reason: 'el UID entero no se enseña en la tarjeta');

      String? copiado;
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copiado = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));

      final copiar =
          find.byKey(const ValueKey('account-copy-uid-$_uidDeFirebase'));
      await _tocar(tester, copiar);
      await tester.pumpAndSettle();
      expect(copiado, _uidDeFirebase);
      expect(find.text('UID de Muelle Dos copiado.'), findsOneWidget);
      await _quePaseElAviso(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('autoriza una cuenta: la nota de Spark, la validación al escribir y lo que se guarda',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      final (:session, :admin) = await montar(tester, _cuentasSinteticas());
      await tester.tap(find.byKey(const ValueKey('account-authorize-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('authorize-dialog')), findsOneWidget);
      expect(find.text(_notaDeSpark), findsOneWidget);
      FilledButton guardar() =>
          tester.widget<FilledButton>(find.byKey(const ValueKey('authorize-save')));
      // Vacío no guarda; el motivo aparece al escribir.
      expect(guardar().onPressed, isNull);

      await tester.enterText(find.byKey(const ValueKey('authorize-uid')), 'ab');
      await tester.pump();
      expect(find.textContaining('entre 4 y 128'), findsOneWidget);
      expect(guardar().onPressed, isNull);
      await tester.enterText(find.byKey(const ValueKey('authorize-uid')), 'ab cd');
      await tester.pump();
      expect(find.textContaining('solo lleva letras'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('authorize-uid')), '  uid-nuevo-1  ');
      await tester.pump();
      expect(guardar().onPressed, isNull, reason: 'falta el nombre');
      await tester.enterText(find.byKey(const ValueKey('authorize-name')), '   ');
      await tester.pump();
      expect(guardar().onPressed, isNull, reason: 'un nombre de espacios no vale');

      // Tu propio UID ya está autorizado: se dice y no guarda.
      await tester.enterText(find.byKey(const ValueKey('authorize-uid')), 'uid-admin-1');
      await tester.enterText(find.byKey(const ValueKey('authorize-name')), '  Nuevo Uno  ');
      await tester.pump();
      expect(find.textContaining('tu propia cuenta'), findsOneWidget);
      expect(guardar().onPressed, isNull);

      await tester.enterText(find.byKey(const ValueKey('authorize-uid')), '  uid-nuevo-1  ');
      await tester.pump();
      expect(guardar().onPressed, isNotNull);

      // El rol explica qué puede hacer quien lo lleva.
      expect(find.text(descripcionDeRol(AccountRole.dock)), findsOneWidget,
          reason: 'el muelle es el rol por omisión');
      final oficina = find.byKey(const ValueKey('authorize-role-office'));
      await _tocar(tester, oficina);
      await tester.pumpAndSettle();
      expect(find.text(descripcionDeRol(AccountRole.office)), findsOneWidget);

      // Y puede nacer desactivada.
      final activa = find.byKey(const ValueKey('authorize-active'));
      await _tocar(tester, activa);
      await tester.pumpAndSettle();
      expect(find.text('Queda registrada, pero sin acceso hasta que la actives.'),
          findsOneWidget);

      await _tocar(tester, find.byKey(const ValueKey('authorize-save')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('authorize-dialog')), findsNothing);
      expect(admin.autorizadas.single,
          (uid: 'uid-nuevo-1', name: 'Nuevo Uno', role: OperatorRole.office, isAdmin: false, active: false));
      expect(find.byKey(const ValueKey('account-card-uid-nuevo-1')), findsOneWidget);
      expect(find.text('Rol: Oficina'), findsNWidgets(2));
      expect(find.text('2 activas · 2 desactivadas'), findsOneWidget);
      expect(find.textContaining('Cuenta registrada: Nuevo Uno queda desactivada'),
          findsOneWidget);
      await _quePaseElAviso(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sin cuentas lo dice, y también cuando el filtro no encuentra nada',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      await montar(tester, const []);
      expect(find.text('Todavía no hay cuentas en la lista. Autoriza la primera con su UID.'),
          findsOneWidget);
      expect(find.text('0 activas · 0 desactivadas'), findsOneWidget);
      expect(find.byKey(const ValueKey('account-authorize-button')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await montar(tester, _cuentasSinteticas().take(2).toList());
      final desactivadas = find.byKey(const ValueKey('account-filter-desactivadas'));
      await _tocar(tester, desactivadas);
      await tester.pumpAndSettle();
      expect(find.text('No hay cuentas desactivadas.'), findsOneWidget);
      expect(find.byKey(const ValueKey('account-card-uid-admin-1')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('editar: en la propia cuenta solo el nombre; en otra, también el rol',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      final (:session, :admin) = await montar(tester, _cuentasSinteticas());
      FilledButton guardar() =>
          tester.widget<FilledButton>(find.byKey(const ValueKey('edit-save')));
      ChoiceChip chip(AccountRole rol) =>
          tester.widget<ChoiceChip>(find.byKey(ValueKey('edit-role-${rol.name}')));

      // La propia cuenta: el rol no se cambia y se dice por qué.
      await _tocar(tester, find.byKey(const ValueKey('account-edit-uid-admin-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('edit-own-note')), findsOneWidget);
      for (final rol in AccountRole.values) {
        expect(chip(rol).onSelected, isNull, reason: 'el rol ${rol.name} no se cambia');
      }
      expect(chip(AccountRole.admin).selected, isTrue);
      await tester.enterText(find.byKey(const ValueKey('edit-name')), '');
      await tester.pump();
      expect(guardar().onPressed, isNull, reason: 'sin nombre no guarda');
      await tester.enterText(
          find.byKey(const ValueKey('edit-name')), '  Admin Renombrado  ');
      await tester.pump();
      expect(guardar().onPressed, isNotNull);
      await _tocar(tester, find.byKey(const ValueKey('edit-save')));
      await tester.pumpAndSettle();
      final propia = admin.actualizadas.single;
      expect(propia.uid, 'uid-admin-1');
      expect(propia.name, 'Admin Renombrado');
      expect(propia.accountRole, AccountRole.admin);
      expect(propia.active, isTrue);
      expect(find.text('Admin Renombrado'), findsOneWidget);
      expect(find.textContaining('Cuenta guardada: Admin Renombrado · Administrador'),
          findsOneWidget);
      await _quePaseElAviso(tester);

      // Otra cuenta: el nombre y el rol.
      await _tocar(tester, find.byKey(const ValueKey('account-edit-uid-dock-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('edit-own-note')), findsNothing);
      expect(chip(AccountRole.office).onSelected, isNotNull);
      expect(chip(AccountRole.dock).selected, isTrue);
      await tester.enterText(find.byKey(const ValueKey('edit-name')), 'Muelle Dos');
      await _tocar(tester, find.byKey(const ValueKey('edit-role-office')));
      await tester.pumpAndSettle();
      expect(chip(AccountRole.office).selected, isTrue);
      expect(find.text(descripcionDeRol(AccountRole.office)), findsOneWidget);
      await _tocar(tester, find.byKey(const ValueKey('edit-save')));
      await tester.pumpAndSettle();
      final otra = admin.actualizadas.last;
      expect(otra.uid, 'uid-dock-1');
      expect(otra.name, 'Muelle Dos');
      expect(otra.accountRole, AccountRole.office);
      expect(otra.active, isFalse, reason: 'desactivada sigue: el rol no la enciende');
      expect(find.text('Rol: Oficina'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('activar y desactivar piden confirmación y dicen qué pasa en el otro equipo',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      final (:session, :admin) = await montar(tester, _cuentasSinteticas());

      // Desactivar a la oficina: se puede cancelar y no cambia nada.
      await _tocar(tester, find.byKey(const ValueKey('account-deactivate-uid-office-1')));
      await tester.pumpAndSettle();
      expect(find.text('¿Desactivar a Ofi Uno?'), findsOneWidget);
      expect(
          find.text('Al desactivar a Ofi Uno, su equipo dejará de sincronizar en tiempo '
              'real. Sus movimientos locales no se borran.'),
          findsOneWidget);
      expect(find.byKey(const ValueKey('account-confirm-reinforced')), findsNothing);
      await _tocar(tester, find.byKey(const ValueKey('account-confirm-cancel')));
      await tester.pumpAndSettle();
      expect(admin.actualizadas, isEmpty);

      // Se confirma.
      await _tocar(tester, find.byKey(const ValueKey('account-deactivate-uid-office-1')));
      await tester.pumpAndSettle();
      await _tocar(tester, find.byKey(const ValueKey('account-confirm-ok')));
      await tester.pumpAndSettle();
      final desactivada = admin.actualizadas.single;
      expect(desactivada.uid, 'uid-office-1');
      expect(desactivada.active, isFalse);
      expect(desactivada.accountRole, AccountRole.office, reason: 'el rol no cambia');
      expect(find.text('Desactivada'), findsNWidgets(2));
      await _arriba(tester);
      expect(find.text('1 activa · 2 desactivadas'), findsOneWidget);
      await _quePaseElAviso(tester);

      // Y se vuelve a activar al muelle.
      await _tocar(tester, find.byKey(const ValueKey('account-activate-uid-dock-1')));
      await tester.pumpAndSettle();
      expect(find.text('¿Activar a Muelle Uno?'), findsOneWidget);
      expect(
          find.text('Al activar a Muelle Uno, su equipo vuelve a sincronizar en tiempo '
              'real y envía los movimientos que tenía pendientes.'),
          findsOneWidget);
      await _tocar(tester, find.byKey(const ValueKey('account-confirm-ok')));
      await tester.pumpAndSettle();
      final activada = admin.actualizadas.last;
      expect(activada.uid, 'uid-dock-1');
      expect(activada.active, isTrue);
      await _arriba(tester);
      expect(find.text('2 activas · 1 desactivada'), findsOneWidget);
      await _quePaseElAviso(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('la confirmación reforzada cuando va a quedar un solo administrador',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      const refuerzo = ValueKey('account-confirm-reinforced');
      final (session: _, :admin) = await montar(tester, [
        _cuenta('uid-admin-1', 'Admin Uno', AccountRole.admin),
        _cuenta('uid-admin-2', 'Admin Dos', AccountRole.admin),
        _cuenta('uid-office-1', 'Ofi Uno', AccountRole.office),
      ]);
      expect(find.textContaining('queda 1 administrador activo'), findsNothing);

      // Desactivar al otro administrador: con dos, se refuerza.
      await _tocar(tester, find.byKey(const ValueKey('account-deactivate-uid-admin-2')));
      await tester.pumpAndSettle();
      expect(find.text('¿Desactivar al administrador Admin Dos?'), findsOneWidget);
      expect(find.byKey(refuerzo), findsOneWidget);
      expect(find.textContaining('queda 1 administrador activo'), findsOneWidget);
      expect(find.textContaining('Siempre debe quedar al menos uno'), findsOneWidget);
      expect(find.byKey(const ValueKey('account-confirm-ok')), findsNothing,
          reason: 'es la reforzada, con su propio botón');
      await _tocar(tester, find.byKey(const ValueKey('account-confirm-cancel')));
      await tester.pumpAndSettle();
      expect(admin.actualizadas, isEmpty);

      // Quitarle el rol, también.
      await _tocar(tester, find.byKey(const ValueKey('account-edit-uid-admin-2')));
      await tester.pumpAndSettle();
      await _tocar(tester, find.byKey(const ValueKey('edit-role-office')));
      await tester.pumpAndSettle();
      await _tocar(tester, find.byKey(const ValueKey('edit-save')));
      await tester.pumpAndSettle();
      expect(find.text('¿Quitar el rol de administrador a Admin Dos?'), findsOneWidget);
      expect(find.byKey(refuerzo), findsOneWidget);
      await _tocar(tester, find.byKey(const ValueKey('account-confirm-reinforced-ok')));
      await tester.pumpAndSettle();
      final degradada = admin.actualizadas.single;
      expect(degradada.uid, 'uid-admin-2');
      expect(degradada.accountRole, AccountRole.office);
      expect(degradada.active, isTrue);
      await _quePaseElAviso(tester);

      // Con tres administradores activos basta la confirmación normal.
      await tester.pumpWidget(const SizedBox());
      await montar(tester, [
        _cuenta('uid-admin-1', 'Admin Uno', AccountRole.admin),
        _cuenta('uid-admin-2', 'Admin Dos', AccountRole.admin),
        _cuenta('uid-admin-3', 'Admin Tres', AccountRole.admin),
        _cuenta('uid-office-1', 'Ofi Uno', AccountRole.office),
      ]);
      await _tocar(tester, find.byKey(const ValueKey('account-deactivate-uid-admin-2')));
      await tester.pumpAndSettle();
      expect(find.text('¿Desactivar a Admin Dos?'), findsOneWidget);
      expect(find.byKey(refuerzo), findsNothing);
      expect(find.byKey(const ValueKey('account-confirm-ok')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('al perder el privilegio o la autorización en vivo, cierra el acceso y lo dice',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      final (:session, admin: _) = await montar(tester, _cuentasSinteticas(),
          inicio: const _Escalera());
      await tester.tap(find.byKey(const ValueKey('abrir-cuentas')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('account-card-uid-office-1')), findsOneWidget);

      // Con un diálogo abierto: se cierra y queda el estado bloqueado.
      await _tocar(tester, find.byKey(const ValueKey('account-edit-uid-office-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('edit-dialog')), findsOneWidget);
      session.setOperator(_adminSinPrivilegio);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('edit-dialog')), findsNothing,
          reason: 'nada de lo que se confirme ahí se puede guardar');
      expect(find.byKey(const ValueKey('account-blocked-title')), findsOneWidget);
      expect(find.text('Administración de cuentas cerrada'), findsOneWidget);
      expect(
          find.text('Esta cuenta ya no es administradora: otro administrador le quitó '
              'el rol. Se cerró la administración de cuentas; para recuperarlo, '
              'pídeselo a otro administrador.'),
          findsOneWidget);
      expect(find.byKey(const ValueKey('account-card-uid-office-1')), findsNothing);
      expect(find.byKey(const ValueKey('account-authorize-button')), findsNothing);

      session.setOperator(_adminDesactivado);
      await tester.pumpAndSettle();
      expect(
          find.text('Tu cuenta está desactivada. Se cerró la administración de cuentas: '
              'lo que registres se queda solo en este equipo hasta que el '
              'responsable la reactive. Pídele al responsable que la reactive.'),
          findsOneWidget);

      session.setOperator(null);
      await tester.pumpAndSettle();
      expect(
          find.text('La sesión se cerró. Para administrar cuentas, vuelve a iniciar '
              'sesión con una cuenta de administrador.'),
          findsOneWidget);

      // «Volver» saca de la pantalla.
      await _tocar(tester, find.byKey(const ValueKey('account-blocked-back')));
      await tester.pumpAndSettle();
      expect(find.byType(AccountAdminPage), findsNothing);
      expect(find.byKey(const ValueKey('abrir-cuentas')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('si la lectura falla lo dice y «Reintentar» vuelve a pedir la lista',
        (tester) async {
      _tamano(tester, const Size(360, 800));
      final session = _MemorySession(_admin);
      final admin = _MemoryAdminRepo(_cuentasSinteticas())
        ..falloDeLectura = const FirestoreFailure(
            code: 'permission-denied',
            message: 'La nube no permitió leer la lista de cuentas.');
      addTearDown(() async {
        await admin.dispose();
        await session.dispose();
      });
      await tester.pumpWidget(_app(session: session, admin: admin));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('accounts-error')), findsOneWidget);
      expect(find.text('La nube no permitió leer la lista de cuentas.'), findsOneWidget);
      expect(find.byKey(const ValueKey('account-card-uid-office-1')), findsNothing);
      expect(find.byKey(const ValueKey('account-authorize-button')), findsOneWidget,
          reason: 'la sesión sigue siendo de administrador');

      admin.falloDeLectura = null;
      await _tocar(tester, find.byKey(const ValueKey('accounts-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('accounts-error')), findsNothing);
      expect(find.byKey(const ValueKey('account-card-uid-office-1')), findsOneWidget);
      expect(admin.escuchas, 2, reason: 'una petición nueva, no la misma');
      expect(tester.takeException(), isNull);
    });

    testWidgets('si la nube rechaza un cambio, la lista no cambia y se avisa', (tester) async {
      _tamano(tester, const Size(360, 800));
      final (:session, :admin) = await montar(tester, _cuentasSinteticas());
      admin.falloDeEscritura = const FirestoreFailure(
          code: 'permission-denied',
          message: 'La nube no aceptó el cambio en la lista de cuentas.');
      await _tocar(tester, find.byKey(const ValueKey('account-deactivate-uid-office-1')));
      await tester.pumpAndSettle();
      await _tocar(tester, find.byKey(const ValueKey('account-confirm-ok')));
      await tester.pumpAndSettle();
      expect(find.text('La nube no aceptó el cambio en la lista de cuentas.'), findsOneWidget);
      await _arriba(tester);
      expect(find.text('2 activas · 1 desactivada'), findsOneWidget,
          reason: 'lo que la nube no aceptó no se pinta como hecho');
      expect(admin.cuentas.firstWhere((c) => c.uid == 'uid-office-1').active, isTrue);
      await _quePaseElAviso(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('accesibilidad: 360×800 y 1366×690, claro y oscuro, letra 1.0/1.45/2.0', () {
    // La pauta de contraste cuenta los píxeles de cada texto y se queda con el
    // color claro y el oscuro más frecuentes. Con la fuente cuadrada de las
    // pruebas cada letra es un bloque del color exacto. Con las fuentes reales
    // del producto, que cargan las pruebas del aviso (D6) y la de capturas,
    // los bordes suavizados de letras pequeñas dan un color mezclado y la
    // pauta falla sin que el diseño haya cambiado. Las fuentes, una vez
    // cargadas, no se descargan: este grupo va antes de cualquiera que las
    // cargue, y esta prueba lo avisa si un día deja de ir antes.
    testWidgets('aún está la fuente cuadrada de las pruebas', (tester) async {
      // Con el tema del producto: es el que nombra sus fuentes.
      await tester.pumpWidget(MaterialApp(
        theme: BayStreamTema.claro(muelle: true),
        home: const Scaffold(body: Row(children: [Text('iiiiW'), Text('WWWWW')])),
      ));
      expect(tester.getSize(find.text('iiiiW')).width,
          tester.getSize(find.text('WWWWW')).width,
          reason: 'Con la fuente cuadrada todas las letras miden lo mismo. Si aquí '
              'miden distinto, una prueba anterior cargó las fuentes reales y '
              'este grupo tiene que ir antes que ella.');
      await tester.pumpWidget(const SizedBox());
    });

    /// Las 12 combinaciones: dos tamaños, dos temas y tres escalas de letra.
    final combinaciones = <({bool muelle, bool oscuro, double letra})>[
      for (final muelle in [true, false])
        for (final oscuro in [false, true])
          for (final letra in [1.0, 1.45, 2.0])
            (muelle: muelle, oscuro: oscuro, letra: letra),
    ];

    String donde(String pantalla, ({bool muelle, bool oscuro, double letra}) c) =>
        '$pantalla en ${c.muelle ? '360×800 (muelle)' : '1366×690 (oficina)'}, '
        '${c.oscuro ? 'noche' : 'día'}, letra ${c.letra}';

    Future<void> montarEn(
      WidgetTester tester, {
      required bool muelle,
      required bool oscuro,
      required double letra,
      Widget? inicio,
      GlobalKey? captura,
    }) async {
      _tamano(tester, muelle ? const Size(360, 800) : const Size(1366, 690), letra);
      final session = _MemorySession(_admin);
      final admin = _MemoryAdminRepo(_cuentasSinteticas());
      addTearDown(() async {
        await admin.dispose();
        await session.dispose();
      });
      await tester.pumpWidget(_app(
          session: session,
          admin: admin,
          muelle: muelle,
          oscuro: oscuro,
          inicio: inicio,
          clave: UniqueKey(),
          captura: captura));
      await tester.pumpAndSettle();
    }

    /// Las cuatro pautas de `meetsGuideline`, y antes, ningún desborde.
    Future<void> revisar(WidgetTester tester, String sitio) async {
      expect(tester.takeException(), isNull, reason: 'sin recortes ni desbordes en $sitio');
      final semantics = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: sitio);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline), reason: sitio);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: sitio);
      await expectLater(tester, meetsGuideline(textContrastGuideline), reason: sitio);
      semantics.dispose();
    }

    testWidgets('«Nube y cuenta» del administrador cumple las 4 pautas y el botón es táctil',
        (tester) async {
      for (final c in combinaciones) {
        await montarEn(tester,
            muelle: c.muelle, oscuro: c.oscuro, letra: c.letra, inicio: const CloudPage());
        final sitio = donde('Nube y cuenta', c);
        final boton = find.byKey(const ValueKey('admin-accounts-button'));
        expect(find.text('Admin Uno · Oficina · Administrador'), findsOneWidget, reason: sitio);
        expect(tester.getSize(boton).height, greaterThanOrEqualTo(48), reason: sitio);
        expect(tester.getSize(boton).width, greaterThanOrEqualTo(48), reason: sitio);
        await revisar(tester, sitio);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('«Administrar cuentas» cumple las 4 pautas, arriba y en las tarjetas',
        (tester) async {
      for (final c in combinaciones) {
        await montarEn(tester, muelle: c.muelle, oscuro: c.oscuro, letra: c.letra);
        await revisar(tester, '${donde('Administrar cuentas', c)}, arriba');
        await _abajo(tester);
        await revisar(tester, '${donde('Administrar cuentas', c)}, en las tarjetas');
        expect(find.byKey(const ValueKey('account-card-uid-dock-1')), findsOneWidget,
            reason: 'al final está el muelle desactivado');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('el diálogo «Autorizar cuenta» cumple las 4 pautas', (tester) async {
      for (final c in combinaciones) {
        await montarEn(tester, muelle: c.muelle, oscuro: c.oscuro, letra: c.letra);
        final sitio = donde('Autorizar cuenta', c);
        final autorizar = find.byKey(const ValueKey('account-authorize-button'));
        await _bajarHasta(tester, autorizar);
        expect(autorizar, findsOneWidget, reason: 'la entrada está en $sitio');
        await _tocar(tester, autorizar);
        await tester.pumpAndSettle();
        expect(find.text(_notaDeSpark), findsOneWidget, reason: sitio);
        await revisar(tester, sitio);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('capturas sintéticas con las fuentes del producto', (tester) async {
      await t117CargarFuentes();

      Future<void> captura(
        String nombre, {
        required bool muelle,
        required bool oscuro,
        double letra = 1.0,
        Widget? inicio,
        bool dialogoDeAutorizar = false,
        bool abajo = false,
      }) async {
        final clave = GlobalKey();
        await montarEn(tester,
            muelle: muelle, oscuro: oscuro, letra: letra, inicio: inicio, captura: clave);
        if (dialogoDeAutorizar) {
          await _tocar(tester, find.byKey(const ValueKey('account-authorize-button')));
          await tester.pumpAndSettle();
          expect(find.text(_notaDeSpark), findsOneWidget, reason: nombre);
        }
        if (abajo) await _abajo(tester);
        expect(tester.takeException(), isNull, reason: nombre);
        _guardarCaptura(nombre, await _capturarPng(tester, clave));
        await tester.pumpWidget(const SizedBox());
      }

      // «Nube y cuenta» con la entrada a la administración.
      const nube = [
        ('nube-entrada-360x800-dia', true, false),
        ('nube-entrada-360x800-noche', true, true),
        ('nube-entrada-1366x690-dia', false, false),
        ('nube-entrada-1366x690-noche', false, true),
      ];
      for (final (nombre, muelle, oscuro) in nube) {
        await captura(nombre, muelle: muelle, oscuro: oscuro, inicio: const CloudPage());
      }

      // La pantalla con las tres cuentas: el administrador («Tu cuenta»), una
      // oficina activa y un muelle desactivado. Arriba, y luego las tarjetas.
      const cuentas = [
        ('cuentas-360x800-dia', true, false),
        ('cuentas-360x800-noche', true, true),
        ('cuentas-1366x690-dia', false, false),
        ('cuentas-1366x690-noche', false, true),
      ];
      for (final (nombre, muelle, oscuro) in cuentas) {
        await captura(nombre, muelle: muelle, oscuro: oscuro);
        await captura('$nombre-tarjetas', muelle: muelle, oscuro: oscuro, abajo: true);
      }

      // Con la letra a 2.0 en el teléfono.
      await captura('cuentas-360x800-letra2-dia', muelle: true, oscuro: false, letra: 2.0);
      await captura('cuentas-360x800-letra2-noche', muelle: true, oscuro: true, letra: 2.0);
      await captura('cuentas-360x800-letra2-noche-tarjetas',
          muelle: true, oscuro: true, letra: 2.0, abajo: true);

      // El diálogo «Autorizar cuenta», con la nota de Spark.
      const autorizar = [
        ('autorizar-360x800-dia', true, false),
        ('autorizar-360x800-noche', true, true),
        ('autorizar-1366x690-dia', false, false),
        ('autorizar-1366x690-noche', false, true),
      ];
      for (final (nombre, muelle, oscuro) in autorizar) {
        await captura(nombre,
            muelle: muelle, oscuro: oscuro, dialogoDeAutorizar: true);
      }
    });
  });

  group('el aviso al desactivarse la cuenta con la sesión abierta (D6)', () {
    const aviso = ValueKey('aviso-cuenta-desactivada');

    /// Deja que la sesión y el aviso se pinten.
    Future<void> cuadros(WidgetTester tester, [int cuantos = 3]) async {
      for (var i = 0; i < cuantos; i++) {
        await tester.pump();
      }
    }

    Future<void> quePase(WidgetTester tester) async {
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
    }

    testWidgets('sale una vez cuando la misma cuenta pasa de autorizada a desactivada',
        (tester) async {
      final cambiar = await t131Pump(tester, T131Cabecera.banda, cuenta: _muelle);
      // El aviso va en la página del viaje, dentro de su Scaffold.
      expect(find.byType(AvisoDeLaDesactivacion), findsOneWidget);
      expect(find.byKey(aviso), findsNothing);

      cambiar(_muelleDesactivado);
      await cuadros(tester);
      expect(find.byKey(aviso), findsOneWidget);
      expect(find.text(textoDeLaDesactivacion), findsOneWidget);

      // El estado se repite (otro dato de la cuenta cambia): no sale otra vez.
      await quePase(tester);
      expect(find.byKey(aviso), findsNothing);
      cambiar(_muelleDesactivado.copyWith(name: 'Muelle Renombrado'));
      await cuadros(tester);
      expect(find.byKey(aviso), findsNothing, reason: 'una sola vez por desactivación');

      // Si la reactivan y la vuelven a desactivar, es otra noticia.
      cambiar(_muelle);
      await cuadros(tester);
      expect(find.byKey(aviso), findsNothing, reason: 'reactivar no es noticia');
      cambiar(_muelleDesactivado);
      await cuadros(tester);
      expect(find.byKey(aviso), findsOneWidget);
      await quePase(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('una cuenta que ya estaba desactivada al abrirse no es noticia',
        (tester) async {
      final cambiar = await t131Pump(tester, T131Cabecera.banda, cuenta: _muelleDesactivado);
      await cuadros(tester);
      expect(find.byKey(aviso), findsNothing);
      // La nube repite el estado, o llega la copia local: sigue sin ser noticia.
      cambiar(_muelleDesactivado.copyWith(cached: true));
      await cuadros(tester);
      expect(find.byKey(aviso), findsNothing);
      // Ni cambiar a otra cuenta que ya estaba desactivada.
      cambiar(const Operator(
          uid: 'uid-dock-2', name: 'Muelle Dos', role: OperatorRole.dock, authorized: false));
      await cuadros(tester);
      expect(find.byKey(aviso), findsNothing, reason: 'esa cuenta no estuvo autorizada aquí');
    });

    testWidgets('cerrar sesión no es noticia', (tester) async {
      final cambiar = await t131Pump(tester, T131Cabecera.banda, cuenta: _muelle);
      cambiar(null);
      await cuadros(tester, 6);
      expect(find.byKey(aviso), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('también en la oficina, en su columna', (tester) async {
      final cambiar = await t131Pump(tester, T131Cabecera.cabecera, cuenta: _oficina);
      expect(find.byType(AvisoDeLaDesactivacion), findsOneWidget);
      cambiar(const Operator(
          uid: 'uid-office-1', name: 'Ofi Uno', role: OperatorRole.office, authorized: false));
      await cuadros(tester, 5);
      expect(find.byKey(aviso), findsOneWidget);
      expect(find.text(textoDeLaDesactivacion), findsOneWidget);
      await quePase(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('también en el inicio, sin ningún plano abierto', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);
      final cuentas = StreamController<Operator?>.broadcast();
      addTearDown(cuentas.close);
      late ProviderContainer container;
      late ({Directory directory, LocalVesselRepositoryImpl repository}) store;

      // El inicio lee el almacén del equipo: se abre uno de verdad, temporal.
      await tester.runAsync(() async {
        store = await testProfileStore();
        container = ProviderContainer(overrides: [
          movementLogRepositoryProvider.overrideWith((ref) async => T74MemoryLog()),
          vesselRepositoryProvider.overrideWithValue(ParserOnlyRepository()),
          localVesselRepositoryProvider.overrideWith((ref) async => store.repository),
          operatorProvider.overrideWith((ref) async* {
            yield _muelle;
            yield* cuentas.stream;
          }),
        ]);
        try {
          await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: BayStreamTema.claro(muelle: true),
              home: const VesselOverviewPage(),
            ),
          ));
          await cuadros(tester, 8);
          expect(find.text('Abre un plano de estiba'), findsOneWidget,
              reason: 'es el inicio, sin viaje');
          expect(find.byType(AvisoDeLaDesactivacion), findsOneWidget);
          expect(find.byKey(aviso), findsNothing);

          cuentas.add(_muelleDesactivado);
          await cuadros(tester, 5);
          expect(find.byKey(aviso), findsOneWidget);
          expect(find.text(textoDeLaDesactivacion), findsOneWidget);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await store.repository.close();
          await store.directory.delete(recursive: true);
        }
      });
    });
  });
}
