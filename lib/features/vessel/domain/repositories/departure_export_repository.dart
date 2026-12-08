import '../entities/operation.dart';

/// Guardado local del BAPLIE por el mismo selector que los reportes PDF.
abstract class DepartureExportRepository {
  /// Guarda el BAPLIE de salida, ya generado en `edi`, con el selector de
  /// archivos y devuelve lo que este devuelva (`null` si el operador cancela).
  ///
  /// El nombre del archivo sale del buque y del viaje de la operación. No
  /// toca ningún almacén.
  Future<String?> save(Operation operation, String edi);
}
