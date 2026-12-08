import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/composicion.dart' show accountAdminRepositoryProvider;
export '../../di/composicion.dart' show accountAdminRepositoryProvider;
import '../../domain/entities/authorized_account.dart';
import 'sync_providers.dart';

/// T-149 · La lista de cuentas en vivo. Se suelta al salir de la pantalla y
/// la escucha de la nube con ella: nadie lee `authorized/` de más.
final accountsProvider =
    StreamProvider.autoDispose<List<AuthorizedAccount>>((ref) async* {
  final repo = await ref.watch(accountAdminRepositoryProvider.future);
  yield* repo.watchAccounts();
});

/// T-149 (D3 y D4) · Si la sesión abierta administra cuentas ahora mismo.
/// Sigue a `operatorProvider`, que escucha la lista de autorizados en tiempo
/// real: si el privilegio cambia en la nube, la entrada y la pantalla de
/// administración se cierran sin reiniciar.
final puedeAdministrarCuentasProvider = Provider<bool>((ref) {
  final operador = ref.watch(operatorProvider).value;
  return operador != null && operador.authorized && operador.isAdmin;
});
