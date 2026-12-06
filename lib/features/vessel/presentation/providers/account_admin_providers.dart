import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/firestore_account_admin_repository.dart';
import '../../data/repositories/operation_sync_factory.dart';
import '../../domain/entities/authorized_account.dart';
import '../../domain/repositories/account_admin_repository.dart';
import 'sync_providers.dart';

/// T-149 · Repositorio de la lista de autorizados (`authorized/`).
///
/// Comprueba primero si la nube y las cuentas están activas antes de abrir
/// nada, como los colores de puerto (guardia b de `10.181`): en una
/// compilación sin Firebase la lista está vacía y las escrituras se rechazan.
final accountAdminRepositoryProvider =
    FutureProvider<AccountAdminRepository>((ref) async {
  if (!cloudAvailable) return const LocalOnlyAccountAdminRepository();
  final session = await ref.watch(sessionRepositoryProvider.future);
  if (!session.supportsAccounts) return const LocalOnlyAccountAdminRepository();
  final repo = openAccountAdminRepository(session);
  ref.onDispose(() => unawaited(repo.dispose()));
  return repo;
});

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
