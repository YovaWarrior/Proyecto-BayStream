import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/movement.dart';
import '../../domain/entities/port_color_assignments.dart';
import '../../domain/repositories/local_vessel_repository.dart';
import '../../domain/repositories/port_colors_repository.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/services/un_locode.dart';

/// Sin la nube configurada (o en pruebas sin Firebase): no abre Firestore ni
/// toca Hive; devuelve siempre la tabla vacía (solo tabla fija + FNV-1a).
class LocalOnlyPortColorsRepository implements PortColorsRepository {
  const LocalOnlyPortColorsRepository();

  static const _noCloud = FirestoreFailure(
    code: 'no_cloud',
    message: 'Esta compilación no tiene la nube configurada: los colores de '
        'puerto usan la tabla fija y el cálculo automático. Para compartir '
        'asignaciones, pide al responsable una compilación con la nube.',
  );

  @override
  bool get supportsCloud => false;

  @override
  Stream<PortColorAssignments> watchAssignments() =>
      Stream<PortColorAssignments>.value(PortColorAssignments.empty);

  @override
  Future<Either<Failure, PortColorAssignments>> assignSlot(
    int slot,
    String portCode,
  ) async =>
      const Left(_noCloud);

  @override
  Future<Either<Failure, PortColorAssignments>> clearSlot(int slot) async =>
      const Left(_noCloud);

  @override
  Future<void> dispose() async {}
}

class _ValidationAbort implements Exception {
  final String message;
  const _ValidationAbort(this.message);
}

/// T-115 · Sincronización en tiempo real de `config/port_colors` con respaldo
/// local en Hive (`${namespace}_settings`, clave `'portColorAssignments'`).
///
/// - Sin cuenta o sin autorización: cancela la escucha y emite vacío (10.6).
/// - Con cuenta autorizada: emite primero la copia local de Hive (soporte
///   offline inmediato) y luego aplica los cambios del servidor. Si no hay red
///   y Firestore responde `!exists && isFromCache`, conserva la copia local.
/// - Solo la oficina autorizada (incluido el administrador) escribe, mediante
///   `runTransaction` con timeout y manejo explícito de `!snap.exists` en la
///   primera escritura del documento.
class FirestorePortColorsRepository implements PortColorsRepository {
  static const Duration defaultNetworkTimeout = Duration(seconds: 45);

  final FirebaseFirestore _db;
  final SessionRepository _session;
  final LocalVesselRepository _local;
  final Duration _networkTimeout;

  final _changes = StreamController<PortColorAssignments>.broadcast();
  PortColorAssignments _current = PortColorAssignments.empty;
  StreamSubscription<Operator?>? _sessionSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _docSub;
  bool _listeningAuthorized = false;
  bool _receivedServerSnapshot = false;
  bool _disposed = false;
  int _generation = 0;

  FirestorePortColorsRepository(
    this._db,
    this._session,
    this._local, {
    Duration networkTimeout = defaultNetworkTimeout,
  }) : _networkTimeout = networkTimeout {
    _onOperator(_session.current);
    _sessionSub = _session.watchOperator().listen(_onOperator);
  }

  DocumentReference<Map<String, dynamic>> get _doc =>
      _db.collection('config').doc('port_colors');

  @override
  bool get supportsCloud => true;

  @override
  Stream<PortColorAssignments> watchAssignments() async* {
    yield _current;
    yield* _changes.stream;
  }

  void _set(PortColorAssignments next) {
    if (_disposed || next == _current) return;
    _current = next;
    _changes.add(next);
  }

  void _onOperator(Operator? operator) {
    if (_disposed) return;
    final authorized = operator != null && operator.authorized;
    if (!authorized) {
      _generation++;
      _listeningAuthorized = false;
      _receivedServerSnapshot = false;
      unawaited(_docSub?.cancel());
      _docSub = null;
      _set(PortColorAssignments.empty);
      return;
    }
    if (_listeningAuthorized && _docSub != null) return;
    _listeningAuthorized = true;
    _receivedServerSnapshot = false;
    final generation = ++_generation;
    unawaited(_emitCachedIfStillWaiting(generation));
    _docSub = _doc.snapshots(includeMetadataChanges: true).listen(
      (snapshot) {
        if (_disposed || generation != _generation || !_listeningAuthorized) {
          return;
        }
        // Sin red y sin copia en caché de Firestore: no borrar la copia local.
        if (!snapshot.exists && snapshot.metadata.isFromCache) return;
        if (!snapshot.metadata.isFromCache) {
          _receivedServerSnapshot = true;
        }
        if (!snapshot.exists) {
          unawaited(_saveLocal(PortColorAssignments.empty));
          _set(PortColorAssignments.empty);
          return;
        }
        final parsed = fromFirestoreMap(snapshot.data());
        unawaited(_saveLocal(parsed));
        _set(parsed);
      },
      onError: (Object _) {
        // Sin red o error transitorio: conserva lo último conocido en memoria/Hive.
      },
    );
  }

  Future<void> _emitCachedIfStillWaiting(int generation) async {
    try {
      final result = await _local.getPortColorAssignments();
      if (_disposed ||
          generation != _generation ||
          !_listeningAuthorized ||
          _receivedServerSnapshot) {
        return;
      }
      result.fold((_) {}, _set);
    } catch (_) {
      // Un fallo en caché local no impide continuar con la escucha remota.
    }
  }

  Future<void> _saveLocal(PortColorAssignments assignments) async {
    try {
      await _local.savePortColorAssignments(assignments);
    } catch (_) {
      // Un fallo al persistir la copia local no anula el estado en memoria.
    }
  }

  Either<Failure, Operator> _requireOffice() {
    final operator = _session.current;
    if (operator == null) {
      return const Left(FirestoreFailure(
        code: 'no_session',
        message: 'Cambiar los colores de puerto exige sesión: inicia sesión '
            'con una cuenta de oficina.',
      ));
    }
    if (!operator.authorized || operator.role != OperatorRole.office) {
      return const Left(FirestoreFailure(
        code: 'not_office',
        message: 'Solo una cuenta de oficina autorizada puede cambiar los '
            'colores de puerto: inicia sesión con una o pide al responsable '
            'que autorice la tuya.',
      ));
    }
    return Right(operator);
  }

  @override
  Future<Either<Failure, PortColorAssignments>> assignSlot(
    int slot,
    String portCode,
  ) async {
    final officeResult = _requireOffice();
    if (officeResult.isLeft()) {
      return officeResult.map((_) => PortColorAssignments.empty);
    }
    final office = officeResult.getOrElse(() => throw StateError('sin oficina'));
    if (slot < PortColorAssignments.firstFreeSlot ||
        slot > PortColorAssignments.lastFreeSlot) {
      return Left(ValidationFailure(
        field: 'slot',
        message: 'La ranura $slot no es asignable: elige una ranura entre '
            '${PortColorAssignments.firstFreeSlot} y '
            '${PortColorAssignments.lastFreeSlot}.',
      ));
    }
    final formatError = validarPuertoAsignable(portCode);
    if (formatError != null) {
      return Left(ValidationFailure(field: 'portCode', message: formatError));
    }
    final normalized = portCode.trim().toUpperCase();
    if (PortColorAssignments.isFixedPort(normalized)) {
      return Left(ValidationFailure(
        field: 'portCode',
        message: '«$normalized» ya tiene color fijo en la paleta y no se '
            'reasigna. Elige otro puerto.',
      ));
    }
    return _mutate(
      office: office,
      action: 'asignar el color de puerto',
      transform: (current) {
        final error = current.validateAssignment(slot, normalized);
        if (error != null) throw _ValidationAbort(error);
        return current.withSlot(slot, normalized, updatedBy: office.uid);
      },
    );
  }

  @override
  Future<Either<Failure, PortColorAssignments>> clearSlot(int slot) async {
    final officeResult = _requireOffice();
    if (officeResult.isLeft()) {
      return officeResult.map((_) => PortColorAssignments.empty);
    }
    final office = officeResult.getOrElse(() => throw StateError('sin oficina'));
    if (slot < PortColorAssignments.firstFreeSlot ||
        slot > PortColorAssignments.lastFreeSlot) {
      return Left(ValidationFailure(
        field: 'slot',
        message: 'La ranura $slot no es asignable: elige una ranura entre '
            '${PortColorAssignments.firstFreeSlot} y '
            '${PortColorAssignments.lastFreeSlot}.',
      ));
    }
    return _mutate(
      office: office,
      action: 'liberar la ranura de color',
      transform: (current) => current.withoutSlot(slot, updatedBy: office.uid),
    );
  }

  Future<Either<Failure, PortColorAssignments>> _mutate({
    required Operator office,
    required String action,
    required PortColorAssignments Function(PortColorAssignments current)
        transform,
  }) async {
    try {
      final saved = await _db.runTransaction<PortColorAssignments>((tx) async {
        final snap = await tx.get(_doc);
        // Guardia (c): primera escritura cuando config/port_colors aún no existe.
        final current = snap.exists
            ? fromFirestoreMap(snap.data())
            : PortColorAssignments.empty;
        final next = transform(current);
        tx.set(_doc, <String, Object?>{
          'schema': PortColorAssignments.schema,
          'slots': <String, String>{
            for (final entry in next.slots.entries)
              '${entry.key}': entry.value,
          },
          'updatedAt': FieldValue.serverTimestamp(),
          'updatedBy': office.uid,
        });
        return next;
      }).timeout(_networkTimeout);
      await _saveLocal(saved);
      _set(saved);
      return Right(saved);
    } on _ValidationAbort catch (abort) {
      return Left(ValidationFailure(field: 'portCode', message: abort.message));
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
            'La nube no aceptó los colores de puerto: la cuenta no es de '
                'oficina autorizada o las reglas publicadas todavía no lo '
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
    debugPrint('Error de Firestore al $action (${error.code}): ${error.message}');
    return 'No se pudo $action: la nube respondió con un error que BayStream '
        'no reconoce; el código quedó en el registro. Revisa la conexión e '
        'inténtalo de nuevo.';
  }

  /// Decodifica el documento `config/port_colors` de Firestore.
  static PortColorAssignments fromFirestoreMap(Map<String, dynamic>? data) {
    if (data == null) return PortColorAssignments.empty;
    final rawUpdatedAt = data['updatedAt'];
    final DateTime? updatedAt = switch (rawUpdatedAt) {
      final Timestamp ts => ts.toDate(),
      final DateTime dt => dt,
      final String text => DateTime.tryParse(text),
      _ => null,
    };
    return PortColorAssignments.tryFromJson(<String, dynamic>{
      ...data,
      if (updatedAt != null) 'updatedAt': updatedAt,
    });
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _sessionSub?.cancel();
    await _docSub?.cancel();
    await _changes.close();
  }
}
