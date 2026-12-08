import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/composicion.dart' show portColorsRepositoryProvider;
export '../../di/composicion.dart' show portColorsRepositoryProvider;
import '../../domain/entities/port_color_assignments.dart';

/// T-115 · Flujo en vivo de las asignaciones de las 9 ranuras libres (`15..23`).
final portColorAssignmentsProvider =
    StreamProvider<PortColorAssignments>((ref) async* {
  final repo = await ref.watch(portColorsRepositoryProvider.future);
  yield* repo.watchAssignments();
});
