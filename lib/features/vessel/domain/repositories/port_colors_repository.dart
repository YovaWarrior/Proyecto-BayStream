import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/port_color_assignments.dart';

/// T-115 · Contrato de lectura y escritura de las 9 ranuras libres de colores
/// de puerto (`config/port_colors`), con respaldo local para trabajar sin red.
abstract class PortColorsRepository {
  /// Falso en una compilación sin Firebase configurada.
  bool get supportsCloud;

  /// Emite las asignaciones vigentes al suscribirse y en cada cambio.
  /// Sin cuenta o sin autorización emite [PortColorAssignments.empty].
  Stream<PortColorAssignments> watchAssignments();

  /// Asigna [portCode] a [slot] (`15..23`) en la nube y actualiza la copia local.
  Future<Either<Failure, PortColorAssignments>> assignSlot(
    int slot,
    String portCode,
  );

  /// Libera la ranura [slot] (`15..23`) en la nube y actualiza la copia local.
  Future<Either<Failure, PortColorAssignments>> clearSlot(int slot);

  /// Deja de escuchar la nube y de seguir la sesión, y termina el flujo de
  /// `watchAssignments`.
  ///
  /// La implementación que trabaja sin nube no tiene nada que liberar, pero
  /// acepta la llamada.
  Future<void> dispose();
}
