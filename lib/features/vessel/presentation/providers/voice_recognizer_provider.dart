// T-152 (RNF-005) · La construcción del reconocedor vive en di/composicion.dart.
// Se reexporta con su nombre y su ruta de siempre, así quien lo lee o lo
// sobrescribe en las pruebas no cambia.
export '../../di/composicion.dart' show voiceRecognizerProvider;
