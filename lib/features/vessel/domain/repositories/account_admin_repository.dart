import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/authorized_account.dart';
import '../entities/movement.dart';

/// T-149 (RF-035; 10.181) · Contrato de la lista de autorizados
/// (`authorized/{uid}`), que solo administra una cuenta de administrador.
/// Nunca pide ni guarda correos: los usuarios se crean en Firebase Console y
/// aquí se autoriza su UID.
abstract class AccountAdminRepository {
  /// Falso en una compilación sin Firebase configurado.
  bool get supportsCloud;

  /// Emite las cuentas al suscribirse y en cada cambio, primero las activas
  /// y luego por nombre. Solo escucha la nube con una sesión de administrador
  /// autorizada; si la sesión se cierra o pierde `authorized` o `isAdmin`,
  /// cancela la escucha y emite la lista vacía.
  Stream<List<AuthorizedAccount>> watchAccounts();

  /// Crea `authorized/{uid}` con los seis campos de la nube. Si el UID ya está
  /// autorizado, devuelve un fallo de validación: esa cuenta se edita desde la
  /// lista, no se sobrescribe.
  Future<Either<Failure, void>> authorizeAccount({
    required String uid,
    required String name,
    required OperatorRole role,
    required bool isAdmin,
    required bool active,
  });

  /// Guarda la cuenta con los seis campos completos (así un documento antiguo
  /// de tres campos queda normalizado). Solo actualiza una cuenta que existe
  /// y ninguno puede desactivarse ni quitarse el rol de administrador a sí
  /// mismo.
  Future<Either<Failure, void>> updateAccount(AuthorizedAccount account);

  /// Deja de escuchar la sesión y la lista de autorizados y termina el flujo
  /// de `watchAccounts`.
  ///
  /// La implementación que trabaja sin nube no tiene nada que liberar, pero
  /// acepta la llamada.
  Future<void> dispose();
}
