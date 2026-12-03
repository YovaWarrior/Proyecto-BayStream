import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/firestore_port_colors_repository.dart';
import '../../data/repositories/operation_sync_factory.dart';
import '../../domain/entities/port_color_assignments.dart';
import '../../domain/repositories/port_colors_repository.dart';
import 'sync_providers.dart';
import 'vessel_providers.dart';

/// T-115 · Repositorio de colores de puerto (`config/port_colors`).
///
/// Comprueba primero si la nube y las cuentas están activas antes de abrir el
/// almacén local, de modo que las pruebas de widget sin Firebase no tocan Hive
/// ni `path_provider` (guardia b de `10.181`).
final portColorsRepositoryProvider =
    FutureProvider<PortColorsRepository>((ref) async {
  if (!cloudAvailable) return const LocalOnlyPortColorsRepository();
  final session = await ref.watch(sessionRepositoryProvider.future);
  if (!session.supportsAccounts) return const LocalOnlyPortColorsRepository();
  final local = await ref.watch(localVesselRepositoryProvider.future);
  final repo = openPortColorsRepository(session, local);
  ref.onDispose(() => unawaited(repo.dispose()));
  return repo;
});

/// T-115 · Flujo en vivo de las asignaciones de las 9 ranuras libres (`15..23`).
final portColorAssignmentsProvider =
    StreamProvider<PortColorAssignments>((ref) async* {
  final repo = await ref.watch(portColorsRepositoryProvider.future);
  yield* repo.watchAssignments();
});
