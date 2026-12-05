// T-151 · El receptor de los contactos del plano (`ContactosDelPlano`, en
// `plan_drag_confirmation.dart`), sin widget de por medio (`docs/T151-RESULTADOS.md`;
// SPRINT-4.md 10.188, guardia (c)).
//
// Va en su propio archivo, y no junto a las demás de T-151
// (`test/t151_contactos_del_plano_test.dart`), para que aquella siga compilando
// contra `0f63467`, donde este receptor no existe: la corrida roja de R1 a R10
// contra la base solo necesita encima de ella el provider del conteo.
import 'package:baystream/features/vessel/presentation/widgets/plan_drag_confirmation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'guardia (c) · sin un plano inscrito, el receptor ignora todo sin '
      'lanzar', () {
    final receptor = ContactosDelPlano();
    expect(receptor.dentro(Offset.zero), isFalse,
        reason: 'sin caja armada y con tamaño, nada cae dentro');
    const posicion = Offset(100, 100);
    const toque = PointerDeviceKind.touch;
    receptor
      ..entregar(const PointerDownEvent(position: posicion, kind: toque))
      ..entregar(const PointerMoveEvent(position: posicion, kind: toque))
      ..entregar(const PointerUpEvent(position: posicion, kind: toque))
      ..entregar(const PointerCancelEvent(position: posicion, kind: toque));
  });
}
