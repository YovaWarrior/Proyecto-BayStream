/// Por qué el reconocedor de voz no entregó texto, para que la pantalla le
/// diga al operador qué hacer: `unavailable` si el equipo o el navegador no
/// tiene reconocedor, `permission` si falta el permiso del micrófono,
/// `network` si el servicio no pudo conectarse, `noMatch` si no entendió
/// nada o se agotó la espera, y `language` si no hay ningún idioma español
/// disponible.
enum VoiceFailure { unavailable, permission, network, noMatch, language }

/// Solo entrega texto. Nunca busca ni registra movimientos.
abstract class VoiceRecognizer {
  bool get supported;
  /// Empieza a escuchar y va entregando por [onTranscript] el texto
  /// entendido, también el parcial, hasta que el servicio termina
  /// ([onDone]) o algo falla ([onFailure]).
  ///
  /// Escucha en español: el idioma pedido al construir el reconocedor o, si
  /// no, el del sistema cuando es español, y si no, el primero en español que
  /// ofrezca el servicio; sin ninguno, falla con [VoiceFailure.language].
  /// Si el equipo no tiene reconocedor (`supported` en falso), avisa por
  /// [onFailure] con [VoiceFailure.unavailable] y no hace nada más. Llamarlo
  /// otra vez deja sin efecto la escucha anterior: su texto ya no se entrega.
  Future<void> start({
    required void Function(String transcript) onTranscript,
    required void Function(VoiceFailure failure) onFailure,
    required void Function() onDone,
  });
  /// Termina la escucha pidiendo al servicio que se detenga; los avisos de
  /// esa escucha siguen llegando a quien los recibe.
  Future<void> stop();
  /// Cancela la escucha y deja de atender sus avisos: después de aquí no
  /// llega más texto, ningún fallo ni el cierre de esa escucha.
  Future<void> cancel();
}
