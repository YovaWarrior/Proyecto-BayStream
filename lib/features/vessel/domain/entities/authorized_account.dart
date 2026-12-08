import 'package:equatable/equatable.dart';

import 'movement.dart';

/// T-149 (RF-035; 10.181, D1) · Los tres roles que ve quien administra las
/// cuentas. En la nube se guardan como `role` más `admin`: *Administrador* es
/// una oficina con `admin: true`, para que los clientes 1.0.4 la sigan
/// leyendo como oficina.
enum AccountRole {
  dock(OperatorRole.dock, false),
  office(OperatorRole.office, false),
  admin(OperatorRole.office, true);

  const AccountRole(this.operatorRole, this.isAdmin);

  /// El `role` que se guarda en `authorized/{uid}`.
  final OperatorRole operatorRole;

  /// El `admin` que se guarda en `authorized/{uid}`.
  final bool isAdmin;

  /// El rol de una cuenta por sus dos campos de la nube.
  static AccountRole of(OperatorRole role, bool isAdmin) => isAdmin
      ? AccountRole.admin
      : role == OperatorRole.office
          ? AccountRole.office
          : AccountRole.dock;
}

/// T-149 (RF-035; 10.181) · Una cuenta de la lista de autorizados
/// (`authorized/{uid}`). Solo lo que la nube guarda: sin correo ni contraseña,
/// que la app nunca pide para esta lista.
///
/// Los campos son los seis que exige `docs/T149-firestore.rules.propuesta`.
/// La entidad no valida al construirse, para que un documento viejo o mal
/// escrito se pueda leer; quien escribe usa [uidProblem], [nameProblem] y
/// [roleProblem], las mismas reglas que la nube.
class AuthorizedAccount extends Equatable {
  /// Lo que mide un nombre como máximo, igual que la regla de la nube.
  static const int maxNameLength = 80;

  /// La forma del UID que acepta la regla de la nube al crear.
  static final RegExp uidPattern = RegExp(r'^[A-Za-z0-9_.:-]{4,128}$');

  /// Identificador del usuario en Firebase Authentication.
  final String uid;

  /// El nombre con que firma lo que registra.
  final String name;

  /// El `role` de la nube: `dock` u `office`.
  final OperatorRole role;

  /// Si puede entrar y sincronizar. Desactivada, su equipo registra y espera.
  final bool active;

  /// El `admin` de la nube. Solo puede ser verdadero en una oficina.
  final bool isAdmin;

  /// Cuándo se guardó el último cambio. Nulo si la nube aún no confirmó la hora.
  final DateTime? updatedAt;

  /// La cuenta de administrador que hizo el último cambio.
  final String? updatedBy;

  const AuthorizedAccount({
    required this.uid,
    required this.name,
    required this.role,
    required this.active,
    required this.isAdmin,
    this.updatedAt,
    this.updatedBy,
  })  : assert(!isAdmin || role == OperatorRole.office,
            'el administrador es una cuenta de oficina'),
        assert(uid != '', 'la cuenta lleva su UID');

  /// El rol entre los tres que ve el administrador.
  AccountRole get accountRole => AccountRole.of(role, isAdmin);

  @override
  List<Object?> get props => [uid, name, role, active, isAdmin, updatedAt, updatedBy];
}

/// Por qué no sirve un [uid] para autorizar una cuenta, con la causa y la
/// acción. Nulo si sirve. Es la misma forma que `validAuthorizedUid`.
String? uidProblem(String uid) {
  final value = uid.trim();
  if (value.isEmpty) {
    return 'Falta el UID: cópialo en Firebase Console (Authentication), en los '
        'datos del usuario que creaste.';
  }
  if (value.length < 4 || value.length > 128) {
    return 'El UID tiene ${value.length} caracteres y necesita entre 4 y 128. '
        'Cópialo entero desde Firebase Console (Authentication).';
  }
  if (!AuthorizedAccount.uidPattern.hasMatch(value)) {
    return 'El UID solo lleva letras, números y los signos «_», «.», «:» y '
        '«-». Revísalo y cópialo de nuevo desde Firebase Console.';
  }
  return null;
}

/// Por qué no sirve un [name] para una cuenta, con la causa y la acción.
/// Nulo si sirve. Se mide sin los espacios de los extremos, que es como se
/// guarda.
String? nameProblem(String name) {
  final value = name.trim();
  if (value.isEmpty) {
    return 'Falta el nombre: es lo que lee quien revisa quién registró cada '
        'movimiento. Escríbelo.';
  }
  if (value.length > AuthorizedAccount.maxNameLength) {
    return 'El nombre tiene ${value.length} caracteres y admite hasta '
        '${AuthorizedAccount.maxNameLength}. Acórtalo.';
  }
  return null;
}

/// Por qué no sirve la pareja de un rol y el privilegio de administrador
/// (la regla de la nube: `!d.admin || d.role == 'office'`). Nulo si sirve.
String? roleProblem(OperatorRole role, bool isAdmin) {
  if (!isAdmin || role == OperatorRole.office) return null;
  return 'Un administrador es siempre una cuenta de oficina. Elige '
      '«Administrador» o quita el privilegio.';
}

/// Las cuentas como se listan: primero las activas, y dentro de cada grupo
/// por nombre sin distinguir mayúsculas. Se ordena en el cliente, para no
/// exigir a la nube un índice compuesto.
int compareAccounts(AuthorizedAccount a, AuthorizedAccount b) {
  final byActive = (b.active ? 1 : 0) - (a.active ? 1 : 0);
  if (byActive != 0) return byActive;
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  if (byName != 0) return byName;
  return a.uid.compareTo(b.uid);
}

/// Una copia ordenada de [accounts] (ver [compareAccounts]); no las cambia.
List<AuthorizedAccount> sortedAccounts(Iterable<AuthorizedAccount> accounts) {
  final copy = accounts.toList()..sort(compareAccounts);
  return List<AuthorizedAccount>.unmodifiable(copy);
}
