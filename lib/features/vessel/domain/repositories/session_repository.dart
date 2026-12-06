import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/movement.dart';

/// T-79 · Quien opera con cuenta (T-79a 3.3). El rol y el nombre salen de
/// `authorized/{uid}`, que escribe Carlos en la consola; nunca de lo que diga
/// el cliente. La app no tiene registro: las cuentas las crea Carlos.
class Operator extends Equatable {
  final String uid;
  final String name;
  final OperatorRole role;

  /// Falso si la cuenta no está en la lista de autorizados o está inactiva.
  /// Sus movimientos se registran y esperan; no se rechazan (T-79a 4.5).
  final bool authorized;

  /// Rol y nombre de la copia local, porque no se pudo leer la lista (sin
  /// red). Así el muelle arranca sin conexión con el último operador.
  final bool cached;

  /// T-149 (RF-035; 10.181, D1 y D2): la cuenta de oficina con `admin: true`
  /// en `authorized/{uid}` administra cuentas. Solo puede ser verdadero en una
  /// oficina autorizada. El administrador opera además como oficina, y su rol
  /// sigue siendo `office`: así los clientes 1.0.4 lo leen sin cambios (un
  /// tercer valor de `role` los dejaría «sin autorizar»).
  final bool isAdmin;

  const Operator({
    required this.uid,
    required this.name,
    required this.role,
    this.authorized = true,
    this.cached = false,
    this.isAdmin = false,
  })  : assert(!isAdmin || authorized, 'un administrador inactivo no administra'),
        assert(!isAdmin || role == OperatorRole.office,
            'el administrador es una cuenta de oficina');

  MovementAuthor get author => MovementAuthor(uid: uid, name: name, role: role);

  /// Una copia con los campos indicados. Si el cambio deja la cuenta sin
  /// autorizar o la saca de la oficina, deja de ser administradora: es la
  /// misma regla que aplica la nube.
  Operator copyWith({
    String? uid,
    String? name,
    OperatorRole? role,
    bool? authorized,
    bool? cached,
    bool? isAdmin,
  }) {
    final nextRole = role ?? this.role;
    final nextAuthorized = authorized ?? this.authorized;
    return Operator(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      role: nextRole,
      authorized: nextAuthorized,
      cached: cached ?? this.cached,
      isAdmin: (isAdmin ?? this.isAdmin) &&
          nextAuthorized &&
          nextRole == OperatorRole.office,
    );
  }

  @override
  List<Object?> get props => [uid, name, role, authorized, cached, isAdmin];

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'role': role.name,
        'authorized': authorized,
        'isAdmin': isAdmin,
      };

  factory Operator.fromJson(Map<String, dynamic> json) {
    final role = OperatorRole.values.firstWhere((r) => r.name == json['role'],
        orElse: () => OperatorRole.dock);
    final authorized = json['authorized'] as bool? ?? false;
    return Operator(
      uid: json['uid'] as String,
      name: json['name'] as String,
      role: role,
      authorized: authorized,
      cached: true,
      // Una copia de 1.0.4 no trae `isAdmin`: se lee como falso (T-149).
      isAdmin: json['isAdmin'] == true && authorized && role == OperatorRole.office,
    );
  }
}

abstract class SessionRepository {
  /// Falso en una compilación sin Firebase: la app sigue en el modo de un
  /// solo dispositivo y no ofrece iniciar sesión.
  bool get supportsAccounts;

  /// Emite el operador actual al suscribirse y en cada cambio; null sin
  /// sesión. Incluye el último operador conocido cuando no hay red.
  Stream<Operator?> watchOperator();
  Operator? get current;

  Future<Either<Failure, Operator>> signIn(String email, String password);
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, void>> sendPasswordReset(String email);

  /// Pregunta al servidor si la sesión sigue valiendo. Si la cuenta se
  /// deshabilitó, cierra la sesión; los movimientos pendientes esperan.
  Future<void> verify();

  Future<void> dispose();
}
