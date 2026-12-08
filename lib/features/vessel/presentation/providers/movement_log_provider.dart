import 'package:flutter_riverpod/flutter_riverpod.dart';

// T-152 (RNF-005) · El almacén de la bitácora se construye en
// di/composicion.dart y se reexporta con su nombre y su ruta de siempre.
export '../../di/composicion.dart' show movementLogRepositoryProvider;

final operationSourcesRevisionProvider =
    NotifierProvider<OperationSourcesRevision, int>(
        OperationSourcesRevision.new);

class OperationSourcesRevision extends Notifier<int> {
  @override
  int build() => 0;
  void changed() => state++;
}
