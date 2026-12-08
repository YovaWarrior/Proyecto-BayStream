import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../../domain/entities/entities.dart';
import '../../domain/entities/app_theme_preference.dart';
import '../../domain/repositories/local_vessel_repository.dart';
import 'local_vessel_codec.dart';
import 'local_store_compaction.dart';

/// Perfiles, viajes y preferencias del dispositivo en el mismo motor local.
class HiveVesselDataSource {
  final Box<String> _profiles;
  final Box<String> _voyages;
  final Box<String> _settings;
  final LocalVesselCodec _codec = const LocalVesselCodec();
  Future<void> _voyageWrites = Future.value();

  HiveVesselDataSource._(this._profiles, this._voyages, this._settings);

  /// En Windows/Android se inyecta el directorio privado de la aplicación.
  /// En Web, `directory: null` utiliza IndexedDB del origen actual.
  /// No usa `Hive.init` ni cierra cajas ajenas a este almacén.
  static Future<HiveVesselDataSource> open({
    required String? directory,
    String namespace = 'baystream',
  }) async {
    final profiles =
        await Hive.openBox<String>('${namespace}_profiles', path: directory);
    try {
      final voyages =
          await Hive.openBox<String>('${namespace}_voyages', path: directory);
      try {
        final settings = await Hive.openBox<String>('${namespace}_settings', path: directory);
        return HiveVesselDataSource._(profiles, voyages, settings);
      } catch (_) {
        await voyages.close();
        rethrow;
      }
    } catch (_) {
      await profiles.close();
      rethrow;
    }
  }

  Future<void> _writeVoyages(Future<void> Function() operation) {
    final result = _voyageWrites.then((_) => operation());
    // Una escritura fallida se informa al llamador, sin bloquear las siguientes.
    _voyageWrites = result.then<void>((_) {}, onError: (Object error, StackTrace stack) {});
    return result;
  }

  /// Guarda el viaje por su id en la caja `<namespace>_voyages` y deja como
  /// máximo los cinco últimos incorporados.
  ///
  /// El registro es el del codificador con un `savedOrder` al nivel superior:
  /// uno más que el del último si el id es nuevo, o el que ya tenía si estaba
  /// guardado. El orden de «Recientes» sale de ahí, no de la fecha del
  /// archivo. Al pasar de cinco borra los más antiguos por ese orden y
  /// compacta la caja; también la compacta al reemplazar un viaje.
  ///
  /// Espera su turno en la cola de escritura y hace `flush` antes de terminar.
  Future<void> saveVoyage(VesselVoyage voyage) => _writeVoyages(() async {
    final keys = _orderedKeys();
    final existing = _voyages.get(voyage.id);
    final order = existing == null
        ? (keys.isEmpty ? 1 : _savedOrder(_voyages.get(keys.last)!) + 1)
        : _savedOrder(existing);
    final record = jsonDecode(_codec.encodeVoyage(voyage)) as Map<String, dynamic>;
    // Hive ordena las claves, no las inserciones. El ordinal local persiste el
    // orden de incorporación; no depende del UUID ni de la fecha del archivo.
    record['savedOrder'] = order;
    await _voyages.put(voyage.id, jsonEncode(record));
    final excess = _voyages.length - LocalVesselRepository.recentVoyageLimit;
    if (excess > 0) {
      await _voyages.deleteAll(_orderedKeys().take(excess).toList());
    }
    await _voyages.flush();
    // En disco, quitar una clave deja un registro histórico hasta compactar.
    // El presupuesto de cinco no debe acumular los viajes descartados en el log.
    if (excess > 0 || existing != null) {
      await compactLocalStore(_voyages.compact);
    }
  });

  /// Devuelve el viaje guardado con ese id, o `null` si no está.
  ///
  /// Lee de la caja en memoria, sin esperar la cola de escritura. Un registro
  /// con otra versión de esquema lanza `FormatException` al decodificarse.
  VesselVoyage? getVoyageById(String id) {
    final record = _voyages.get(id);
    return record == null ? null : _codec.decodeVoyage(record);
  }

  int _savedOrder(String record) =>
      (jsonDecode(record) as Map<String, dynamic>)['savedOrder'] as int? ?? 0;

  List<String> _orderedKeys() {
    final orders = {for (final key in _voyages.keys.cast<String>())
      key: _savedOrder(_voyages.get(key)!)};
    return orders.keys.toList()..sort((a, b) {
      final order = orders[a]!.compareTo(orders[b]!);
      return order == 0 ? a.compareTo(b) : order;
    });
  }

  /// Devuelve los viajes guardados, del último incorporado al primero.
  ///
  /// El orden es el de `savedOrder` (y el de la clave si coincide), no el de
  /// la fecha del archivo; es el orden en que se listan los recientes.
  List<VesselVoyage> getAllVoyages() => _orderedKeys().reversed
      .map((key) => _codec.decodeVoyage(_voyages.get(key)!)).toList();

  /// Borra de la caja el viaje con ese id, escribe a disco y compacta.
  ///
  /// Compacta siempre, para que el viaje borrado no quede en el registro
  /// histórico del archivo. Si el id no existe, no cambia nada. Espera su
  /// turno en la cola de escritura.
  Future<void> deleteVoyage(String id) => _writeVoyages(() async {
    await _voyages.delete(id);
    await _voyages.flush();
    await compactLocalStore(_voyages.compact);
  });

  /// Guarda o reemplaza el perfil con la clave de `profile.key` y escribe a
  /// disco antes de terminar.
  ///
  /// A diferencia de los viajes y los ajustes, no pasa por la cola de
  /// escritura: quien necesite que dos guardados no se crucen debe
  /// serializarlos, como hace `LocalVesselRepositoryImpl`.
  Future<void> saveProfile(VesselProfile profile) async {
    await _profiles.put(profile.key, _codec.encodeProfile(profile));
    await _profiles.flush();
  }

  /// Devuelve el último puerto de escala confirmado que quedó guardado en los
  /// ajustes del dispositivo, o `null` si aún no hay ninguno.
  String? getLastConfirmedPortOfCall() => _settings.get('lastConfirmedPortOfCall');

  /// Devuelve si la barra de herramientas del plano queda recogida.
  ///
  /// Solo el valor guardado `false` la deja desplegada: sin valor guardado,
  /// o con otro texto, cuenta como recogida.
  bool getPlanToolbarCollapsed() =>
      _settings.get('planToolbarCollapsed') != 'false';

  /// Guarda, como texto, si la barra de herramientas del plano queda
  /// recogida. Es un ajuste del dispositivo y espera su turno en la cola de
  /// escritura.
  Future<void> setPlanToolbarCollapsed(bool collapsed) => _writeVoyages(() async {
    await _settings.put('planToolbarCollapsed', collapsed.toString());
    await _settings.flush();
  });

  /// Devuelve el tema elegido en este dispositivo; sin valor guardado, o con
  /// uno que no se reconoce, sigue al del sistema.
  AppThemePreference getThemePreference() => switch (_settings.get('themePreference')) {
    'light' => AppThemePreference.light,
    'dark' => AppThemePreference.dark,
    _ => AppThemePreference.system,
  };

  /// Guarda el tema elegido por su nombre interno en los ajustes del
  /// dispositivo.
  Future<void> setThemePreference(AppThemePreference preference) => _writeVoyages(() async {
    await _settings.put('themePreference', preference.name);
    await _settings.flush();
  });

  /// T-117 · Preferencias de la interfaz, en la misma caja de ajustes.
  String? getUiPreference(UiPreference key) => _settings.get('ui.${key.name}');

  /// Guarda una preferencia de la interfaz bajo `ui.<nombre>`; con `null`
  /// borra la entrada y la lectura vuelve al valor por defecto.
  Future<void> setUiPreference(UiPreference key, String? value) => _writeVoyages(() async {
    if (value == null) {
      await _settings.delete('ui.${key.name}');
    } else {
      await _settings.put('ui.${key.name}', value);
    }
    await _settings.flush();
  });

  /// Guarda el último puerto de escala confirmado; con `null` borra la
  /// entrada.
  Future<void> setLastConfirmedPortOfCall(String? port) => _writeVoyages(() async {
    if (port == null) {
      await _settings.delete('lastConfirmedPortOfCall');
    } else {
      await _settings.put('lastConfirmedPortOfCall', port);
    }
    await _settings.flush();
  });

  /// T-73 · Equivalencias del listado, en la misma caja de ajustes.
  CodeEquivalences getCodeEquivalences() {
    final record = _settings.get('codeEquivalences');
    return record == null
        ? CodeEquivalences.empty
        : CodeEquivalences.fromJson(jsonDecode(record) as Map<String, dynamic>);
  }

  /// Guarda las equivalencias del listado como JSON en los ajustes del
  /// dispositivo, reemplazando las anteriores.
  Future<void> saveCodeEquivalences(CodeEquivalences equivalences) => _writeVoyages(() async {
    await _settings.put('codeEquivalences', jsonEncode(equivalences.toJson()));
    await _settings.flush();
  });

  /// T-115 · Copia local de colores de puerto asignados por la oficina.
  PortColorAssignments getPortColorAssignments() {
    final record = _settings.get('portColorAssignments');
    if (record == null) return PortColorAssignments.empty;
    try {
      final decoded = jsonDecode(record);
      return decoded is Map<String, dynamic>
          ? PortColorAssignments.tryFromJson(decoded)
          : PortColorAssignments.empty;
    } catch (_) {
      return PortColorAssignments.empty;
    }
  }

  /// Guarda la copia local de los colores de puerto como JSON.
  ///
  /// Con una asignación vacía y sin fecha ni autor borra la entrada en vez de
  /// escribir una vacía, y la lectura vuelve a `PortColorAssignments.empty`.
  Future<void> savePortColorAssignments(PortColorAssignments assignments) =>
      _writeVoyages(() async {
        if (assignments.isEmpty &&
            assignments.updatedAt == null &&
            assignments.updatedBy == null) {
          await _settings.delete('portColorAssignments');
        } else {
          await _settings.put(
            'portColorAssignments',
            jsonEncode(assignments.toJson()),
          );
        }
        await _settings.flush();
      });

  /// Devuelve todos los perfiles guardados en este dispositivo, en el orden
  /// de las claves de la caja.
  List<VesselProfile> getAllProfiles() =>
      _profiles.values.map(_codec.decodeProfile).toList();

  /// Espera la cola de escritura y cierra las tres cajas, también si falla el
  /// cierre de alguna.
  ///
  /// Cierra primero la de viajes, después la de perfiles y al final la de
  /// ajustes. Después de cerrar, la fuente no sirve para más.
  Future<void> close() async {
    await _voyageWrites;
    try {
      await _voyages.close();
    } finally {
      try {
        await _profiles.close();
      } finally {
        await _settings.close();
      }
    }
  }
}
