import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/session_repository.dart';
import '../providers/sync_providers.dart';
import 'avisos_del_viaje.dart';

/// T-149 (D6; 10.181) · El texto del aviso: dice qué pasó con la cuenta,
/// qué pasa con lo que se registre y qué hacer (T-152, 10.195).
const String textoDeLaDesactivacion =
    'Tu cuenta fue desactivada: lo que registres se queda solo en este equipo '
    'hasta que el responsable la reactive. Pídele al responsable que la '
    'reactive.';

/// T-149 · El aviso cuando la cuenta se desactiva mientras la sesión está
/// abierta. La lista de autorizados ya se escucha en tiempo real y el motor
/// pausa la sincronización sin reiniciar (T-79a 4.5); aquí solo se dice una
/// vez, la primera vez que la misma cuenta pasa de autorizada a desactivada.
///
/// No es noticia lo que ya estaba así al abrirse, ni cerrar sesión, ni entrar
/// con una cuenta que ya estaba desactivada. No dibuja nada: va en la página
/// del viaje, dentro de su `Scaffold`, hermano de `AvisoDelCierre`.
class AvisoDeLaDesactivacion extends ConsumerStatefulWidget {
  const AvisoDeLaDesactivacion({super.key});

  @override
  ConsumerState<AvisoDeLaDesactivacion> createState() =>
      _AvisoDeLaDesactivacionState();
}

class _AvisoDeLaDesactivacionState
    extends ConsumerState<AvisoDeLaDesactivacion> {
  /// La cuenta que se vio autorizada en el último cambio, si alguna.
  String? _autorizada;

  static String? _cuentaAutorizada(Operator? operator) =>
      operator != null && operator.authorized ? operator.uid : null;

  @override
  void initState() {
    super.initState();
    // Lo que ya estaba al armarse esta página no es noticia.
    _autorizada = _cuentaAutorizada(ref.read(operatorProvider).value);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Operator?>>(operatorProvider, (_, siguiente) {
      final antes = _autorizada;
      final ahora = siguiente.value;
      _autorizada = _cuentaAutorizada(ahora);
      // Solo de autorizada a desactivada, de la misma cuenta y con la sesión
      // abierta (si cerró sesión, `ahora` es nulo).
      if (antes == null || !mounted) return;
      if (ahora == null || ahora.uid != antes || ahora.authorized) return;
      ScaffoldMessenger.of(context).showSnackBar(avisoDelViaje(
        key: const ValueKey('aviso-cuenta-desactivada'),
        texto: textoDeLaDesactivacion,
        duracion: const Duration(seconds: 10),
      ));
    });
    return const SizedBox.shrink();
  }
}
