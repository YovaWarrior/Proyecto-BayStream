import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/movement.dart';
import '../../domain/entities/operation.dart';

/// T-72 · Tres cajas propias para la bitácora (T-79a 4.1), fuera del límite
/// de cinco viajes recientes: un movimiento sin enviar no puede perderse por
/// abrir otros archivos.
class HiveMovementDataSource {
  static const int schemaVersion = 1;

  final Box<String> _operations;
  final Box<String> _movements;
  final Box<String> _device;

  /// UUID de esta instalación, creado una vez.
  final String deviceId;
  int _sequence;
  Future<void> _writes = Future.value();

  HiveMovementDataSource._(
      this._operations, this._movements, this._device, this.deviceId, this._sequence);

  /// Mismo directorio y motor que el almacén de viajes y perfiles. En Web,
  /// `directory: null` usa IndexedDB del origen.
  static Future<HiveMovementDataSource> open({
    required String? directory,
    String namespace = 'baystream',
  }) async {
    final opened = <Box<String>>[];
    try {
      for (final name in ['operations', 'movements', 'device']) {
        opened.add(await Hive.openBox<String>('${namespace}_$name', path: directory));
      }
    } catch (_) {
      for (final box in opened) {
        await box.close();
      }
      rethrow;
    }
    final [operations, movements, device] = opened;
    var deviceId = device.get('deviceId');
    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await device.put('deviceId', deviceId);
      await device.flush();
    }
    // La secuencia no se guarda aparte: sale de los movimientos propios, así
    // no hay dos escrituras que puedan quedar a medias (T-79a 4.1).
    var sequence = 0;
    for (final record in movements.values) {
      final movement = _decodeMovement(record).movement;
      if (movement.deviceId == deviceId && movement.sequence > sequence) {
        sequence = movement.sequence;
      }
    }
    return HiveMovementDataSource._(operations, movements, device, deviceId, sequence);
  }

  /// Devuelve el número de secuencia siguiente para esta instalación y avanza
  /// el contador en memoria.
  ///
  /// El contador no se guarda aparte: al abrir sale del mayor `sequence` entre
  /// los movimientos guardados de este dispositivo. Llamarlo ya consume el
  /// número, aunque el movimiento que lo recibe no llegue a guardarse.
  ///
  /// El repositorio lo pone en `Movement.sequence` al registrar un movimiento;
  /// desempata el orden de la bitácora cuando la hora y el dispositivo
  /// coinciden.
  int nextSequence() => ++_sequence;

  Future<void> _write(Future<void> Function() operation) {
    final result = _writes.then((_) => operation());
    // Una escritura fallida se informa al llamador, sin bloquear las siguientes.
    _writes = result.then<void>((_) {}, onError: (Object error, StackTrace stack) {});
    return result;
  }

  /// Guarda o reemplaza el registro de un movimiento, con la clave de su id,
  /// y escribe a disco antes de terminar.
  ///
  /// El registro lleva la versión del esquema, el movimiento y su estado de
  /// envío, así que sobrescribe por completo el anterior: quien llama debe
  /// entregar el registro completo. Espera su turno en la cola de escritura.
  Future<void> putMovement(MovementRecord record) => _write(() async {
        await _movements.put(record.movement.id, _encodeMovement(record));
        await _movements.flush();
      });

  /// T-79 · Lo que trae la nube llega por tandas: una sola escritura a disco.
  Future<void> putMovements(Iterable<MovementRecord> records) => _write(() async {
        await _movements.putAll({
          for (final record in records) record.movement.id: _encodeMovement(record)
        });
        await _movements.flush();
      });

  /// Devuelve el registro guardado con ese id, con su estado de envío, o
  /// `null` si no existe.
  ///
  /// Lee de la caja en memoria, sin esperar la cola de escritura. Un registro
  /// con otra versión de esquema lanza `FormatException` al decodificarse, y
  /// un estado de envío que no se reconoce se lee como `localOnly`.
  MovementRecord? movement(String id) {
    final record = _movements.get(id);
    return record == null ? null : _decodeMovement(record);
  }

  /// Devuelve los registros de los movimientos de esa operación, en el orden
  /// de las claves de la caja, que no es el de la hora.
  ///
  /// No filtra por estado de envío: entran los propios, los recibidos y los
  /// rechazados. Si no hay ninguno, la lista es vacía.
  List<MovementRecord> movements(String operationId) => _movements.values
      .map(_decodeMovement)
      .where((r) => r.movement.operationId == operationId)
      .toList();

  /// Guarda o reemplaza una operación, con la clave de su id, y escribe a
  /// disco antes de terminar.
  ///
  /// El registro lleva la versión del esquema y el `toJson()` completo de la
  /// operación: es la copia con la que la app vuelve a abrir la operación en
  /// este dispositivo. Espera su turno en la cola de escritura.
  Future<void> putOperation(Operation operation) => _write(() async {
        await _operations.put(operation.id, jsonEncode({
          'schemaVersion': schemaVersion,
          'data': operation.toJson(),
        }));
        await _operations.flush();
      });

  /// Devuelve la operación guardada con ese id, o `null` si no existe.
  ///
  /// Lee de la caja en memoria, sin esperar la cola de escritura. Un registro
  /// con otra versión de esquema lanza `FormatException` al decodificarse.
  Operation? operation(String id) {
    final record = _operations.get(id);
    return record == null ? null : _decodeOperation(record);
  }

  /// Devuelve las operaciones guardadas en este dispositivo, de la más
  /// reciente a la más antigua por `createdAt`.
  ///
  /// Entra todo lo guardado, publicado o no. Un registro con otra versión de
  /// esquema lanza `FormatException` al decodificarse.
  List<Operation> operations() => _operations.values.map(_decodeOperation).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Borra de este dispositivo la operación con ese id y escribe a disco.
  ///
  /// Es un borrado solo local: no toca sus movimientos ni la nube. Si el id
  /// no existe, no cambia nada. Espera su turno en la cola de escritura.
  Future<void> deleteOperation(String id) => _write(() async {
        await _operations.delete(id);
        await _operations.flush();
      });

  /// Espera la cola de escritura y cierra las tres cajas, también si falla el
  /// cierre de alguna.
  ///
  /// Cierra la del dispositivo en un `finally`, para no dejarla abierta si
  /// falla otra. Después de cerrar, la fuente no sirve para más.
  Future<void> close() async {
    await _writes;
    try {
      await _movements.close();
      await _operations.close();
    } finally {
      await _device.close();
    }
  }

  static String _encodeMovement(MovementRecord record) => jsonEncode({
        'schemaVersion': schemaVersion,
        'data': record.movement.toJson(),
        'send': {'state': record.state.name, 'rejection': record.rejection},
      });

  static Map<String, dynamic> _data(String record) {
    final json = jsonDecode(record) as Map<String, dynamic>;
    final version = json['schemaVersion'];
    // Una versión desconocida no se interpreta a ciegas.
    if (version != schemaVersion) {
      throw FormatException('Versión de bitácora local no admitida: $version');
    }
    return json;
  }

  static MovementRecord _decodeMovement(String record) {
    final json = _data(record);
    final send = Map<String, dynamic>.from(json['send'] as Map? ?? const {});
    return MovementRecord(
      Movement.fromJson(Map<String, dynamic>.from(json['data'] as Map)),
      SendState.values.firstWhere((s) => s.name == send['state'],
          orElse: () => SendState.localOnly),
      rejection: send['rejection'] as String?,
    );
  }

  static Operation _decodeOperation(String record) =>
      Operation.fromJson(Map<String, dynamic>.from(_data(record)['data'] as Map));
}
