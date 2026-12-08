import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/export_list.dart';
import '../../domain/repositories/export_list_repository.dart';
import '../services/export_list_parser_service.dart';

/// Implementación de [ExportListRepository] sobre [ExportListParserService].
///
/// Cualquier excepción del lector se convierte en `Left`: nada llega como
/// excepción al llamador. La lectura ocurre en el hilo de quien llama, con el
/// lector del constructor (por defecto, `const ExportListParserService()`).
///
/// - Si el libro no se puede leer como listado, `Left` de `ValidationFailure`
///   con el campo `listado` y el mensaje del lector.
/// - Cualquier otro error se anota con `debugPrint` y vuelve como `Left` de
///   `ValidationFailure`, también con el campo `listado` y con un mensaje
///   que no expone el detalle técnico.
class ExportListRepositoryImpl implements ExportListRepository {
  final ExportListParserService _parser;

  const ExportListRepositoryImpl({ExportListParserService parser = const ExportListParserService()})
      : _parser = parser;

  @override
  Future<Either<Failure, ExportList>> parseExportList(List<int> bytes,
      {String fileName = 'listado.xlsx'}) async {
    try {
      return Right(_parser.parseXlsx(bytes, fileName: fileName));
    } on ExportListParsingException catch (e) {
      return Left(ValidationFailure(message: e.message, field: 'listado'));
    } catch (e, stack) {
      debugPrint('Error inesperado al leer el listado: $e\n$stack');
      return const Left(ValidationFailure(
          message: 'No se pudo leer el listado por un error interno de la '
              'aplicación; el detalle técnico quedó en el registro. Revisa que '
              'sea el Excel de la agencia e inténtalo de nuevo.',
          field: 'listado'));
    }
  }
}
