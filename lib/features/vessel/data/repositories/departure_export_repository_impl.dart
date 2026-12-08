import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import '../../domain/entities/operation.dart';
import '../../domain/repositories/departure_export_repository.dart';
import '../../domain/services/departure_baplie_review.dart';

/// Implementación de [DepartureExportRepository] sobre `FilePicker`.
///
/// Guarda con el selector nativo de archivos, sin estado y sin tocar ningún
/// almacén. El texto llega ya generado: aquí solo se preparan el nombre y los
/// bytes que recibe el selector.
///
/// - El nombre propuesto es `BayStream_<buque>_<viaje>_salida.edi`. El viaje
///   es el del plan de carga (el de la operación, salvo que el plan declare
///   otro). Cada parte va recortada y con `_` en lugar de los caracteres
///   `<>:"/\|?*` y de los caracteres de control; si queda vacía, `sin_dato`.
/// - Los bytes son los del texto tal cual. Si alguno no cabe en un byte,
///   lanza `StateError` antes de abrir el selector.
///
/// Devuelve lo que devuelve el selector. La pantalla del BAPLIE de salida lo
/// da por exportado cuando no es `null` (o siempre en Web).
class DepartureExportRepositoryImpl implements DepartureExportRepository {
  const DepartureExportRepositoryImpl();

  @override
  Future<String?> save(Operation operation, String edi) {
    String safe(String value) {
      final name = value.trim().replaceAll(
            RegExp(r'[<>:"/\\|?*\x00-\x1f]'),
            '_',
          );
      return name.isEmpty ? 'sin_dato' : name;
    }

    return FilePicker.platform.saveFile(
      dialogTitle: 'Guardar BAPLIE de salida',
      // T-130 (10.90, ajuste 5): el nombre lleva el viaje del plan de carga,
      // el mismo que el TDT del archivo; es el de la operación salvo que el
      // plan se haya agregado con otro.
      fileName:
          'BayStream_${safe(operation.vesselName)}_${safe(operation.departureVoyageNumber)}_salida.edi',
      type: FileType.custom,
      allowedExtensions: ['edi'],
      bytes: Uint8List.fromList(DepartureCharacterSet.bytes(edi)),
    );
  }
}
