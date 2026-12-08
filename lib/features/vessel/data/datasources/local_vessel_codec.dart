import 'dart:convert';

import '../../domain/entities/entities.dart';

/// Esquema compartido por las dos colecciones del almacén local.
class LocalVesselCodec {
  static const int schemaVersion = 1;

  const LocalVesselCodec();

  /// Convierte el viaje en el texto JSON con que se guarda en el almacén
  /// local.
  ///
  /// Emite dos claves: `schemaVersion` y `data`. Dentro de `data` va lo que
  /// emite el `toJson()` del viaje, sin la clave `bays`. Lo guarda
  /// `HiveVesselDataSource` en su caja de viajes y lo lee `decodeVoyage`, que
  /// reconstruye las bahías desde los contenedores: cambiar una clave rompe
  /// los viajes ya guardados.
  String encodeVoyage(VesselVoyage voyage) =>
      _encode(voyage.toJson(includeBays: false));

  /// Reconstruye un viaje del texto que produjo `encodeVoyage`.
  ///
  /// Acepta también un documento sin envoltura, como los JSON históricos.
  /// Lanza `FormatException` si la versión declarada no es la del esquema;
  /// los campos que falten o vengan con otro tipo dependen de
  /// `VesselVoyage.fromJson`.
  VesselVoyage decodeVoyage(String record) =>
      VesselVoyage.fromJson(_decode(record));

  /// Convierte el perfil en el texto JSON con que se guarda en la caja de
  /// perfiles, con la misma envoltura de versión y `data`.
  ///
  /// Dentro de `data` va lo que emite el `toJson()` del perfil: cambiar una
  /// clave rompe los perfiles ya guardados en el almacén local.
  String encodeProfile(VesselProfile profile) => _encode(profile.toJson());

  /// Reconstruye un perfil del texto que produjo `encodeProfile`.
  ///
  /// Aplica las mismas reglas de versión y de envoltura que `decodeVoyage`;
  /// los campos que falten o vengan con otro tipo dependen de
  /// `VesselProfile.fromJson`.
  VesselProfile decodeProfile(String record) =>
      VesselProfile.fromJson(_decode(record));

  String _encode(Map<String, dynamic> data) => jsonEncode({
        'schemaVersion': schemaVersion,
        'data': data,
      });

  Map<String, dynamic> _decode(String record) {
    final json = jsonDecode(record) as Map<String, dynamic>;
    // Ausencia equivale a v1; una versión desconocida no se interpreta a ciegas.
    final version =
        json.containsKey('schemaVersion') ? json['schemaVersion'] : 1;
    if (version is! int || version != schemaVersion) {
      throw FormatException('Versión de almacén local no admitida: $version');
    }
    // También admite un documento v1 sin envoltura, como los JSON históricos.
    return json.containsKey('data')
        ? json['data'] as Map<String, dynamic>
        : json;
  }
}
