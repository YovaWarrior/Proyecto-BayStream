import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../domain/entities/dangerous_goods.dart';
import '../../domain/entities/entities.dart';

// T-152 (RNF-005): `VoyageExportFormat` y su extensión viven desde esta tarea
// en domain/entities/voyage_export_format.dart, dentro del barrel de arriba.

/// Serializa y guarda viajes en formatos interoperables.
class ExportService {
  /// Encabezados en español (T-112), en el orden de las propiedades de
  /// [ContainerUnit]. Nada del producto vuelve a leer este CSV.
  static const List<String> csvHeaders = [
    'id',
    'Contenedor',
    'Tipo ISO',
    'Estado',
    'Posición',
    'Peso bruto (kg)',
    'Peso VGM (kg)',
    'Tara (kg)',
    'Puerto de carga',
    'Puerto de descarga',
    'Destino final',
    'Operador',
    'Peligroso',
    'Clase IMDG',
    'Número ONU',
    'Refrigerado',
    'Temperatura',
    'Unidad de temperatura',
    'Sobredimensionado',
    'Sobrealtura (cm)',
    'Sobreancho izquierdo (cm)',
    'Sobreancho derecho (cm)',
    'Sobrelongitud frontal (cm)',
    'Sobrelongitud trasera (cm)',
    // T-144: al final, para que ninguna columna cambie de posición.
    'DGS declarados',
  ];

  const ExportService();

  /// CSV con todas las propiedades de [ContainerUnit] y BOM UTF-8 para Excel.
  String serializeCsv(VesselVoyage voyage) {
    final buffer = StringBuffer('\ufeff')
      ..write(csvHeaders.join(','))
      ..write('\r\n');

    for (final container in voyage.containers) {
      final values = <Object?>[
        container.id,
        container.containerId,
        container.isoSizeType,
        _statusValue(container.status),
        container.stowagePosition?.rawCode,
        container.grossWeight,
        container.vgmWeight,
        container.tareWeight,
        container.portOfLoading,
        container.portOfDischarge,
        container.finalDestination,
        container.operatorCode,
        _yesNo(container.isDangerous),
        _dangerousGoodsField(container, (d) => d.hazardClass) ??
            container.imdgClass,
        _dangerousGoodsField(container, (d) => d.unNumber) ??
            container.unNumber,
        _yesNo(container.isReefer),
        container.temperature,
        container.temperatureUnit,
        _yesNo(container.isOverDimension),
        container.overHeight,
        container.overWidthLeft,
        container.overWidthRight,
        container.overLengthFront,
        container.overLengthRear,
        container.dangerousGoods?.length,
      ];
      buffer
        ..write(values.map(_escapeCsvField).join(','))
        ..write('\r\n');
    }

    return buffer.toString();
  }

  /// Valores en español en el CSV (T-112); lo guardado no cambia.
  static String _statusValue(ContainerStatus status) => switch (status) {
        ContainerStatus.full => 'lleno',
        ContainerStatus.empty => 'vacío',
        ContainerStatus.unknown => 'desconocido',
      };

  static String _yesNo(bool value) => value ? 'sí' : 'no';

  /// T-144 · Con dos o más DGS, todas las declaraciones en el orden del
  /// archivo, separadas por « | », y «sin dato» donde falta, para que «Clase
  /// IMDG» y «Número ONU» se emparejen por posición. Con una o ninguna devuelve
  /// null y la celda queda como antes (10.123). La barra vertical no la lee
  /// Excel ni como número ni como fecha, y no es separador de campo en ninguna
  /// configuración regional (el «;» sí lo es en la española).
  static String? _dangerousGoodsField(
      ContainerUnit container, String? Function(DangerousGoods) value) {
    final declarations = container.dangerousGoods;
    if (declarations == null || declarations.length < 2) return null;
    return declarations
        .map((d) => value(d)?.trim())
        .map((v) => v == null || v.isEmpty ? 'sin dato' : v)
        .join(' | ');
  }

  /// JSON completo del viaje, reutilizando la serialización del dominio.
  String serializeJson(VesselVoyage voyage) {
    return const JsonEncoder.withIndent('  ').convert(voyage.toJson());
  }

  /// Devuelve el contenido del viaje en el formato pedido, como bytes UTF-8.
  ///
  /// Con `csv` es el CSV con BOM y con `json` el JSON con sangría de dos
  /// espacios, con las bahías incluidas. Con `pdf` lanza `UnsupportedError`:
  /// esos bytes los genera `PdfReportService` y `saveVoyage` los recibe ya
  /// hechos en `pdfBytes`.
  Uint8List bytesFor(VesselVoyage voyage, VoyageExportFormat format) {
    final content = switch (format) {
      VoyageExportFormat.csv => serializeCsv(voyage),
      VoyageExportFormat.json => serializeJson(voyage),
      VoyageExportFormat.pdf => throw UnsupportedError(
          'Los bytes PDF deben ser generados por RF-025.',
        ),
    };
    return Uint8List.fromList(utf8.encode(content));
  }

  /// Abre el selector nativo y guarda los bytes también en Web.
  Future<String?> saveVoyage(
    VesselVoyage voyage,
    VoyageExportFormat format, {
    Uint8List? pdfBytes,
  }) {
    final bytes = format == VoyageExportFormat.pdf
        ? pdfBytes ??
            (throw ArgumentError.value(
              pdfBytes,
              'pdfBytes',
              'Es obligatorio para exportar PDF.',
            ))
        : bytesFor(voyage, format);
    final fileName = buildFileName(voyage, format);

    return FilePicker.platform.saveFile(
      dialogTitle: 'Guardar reporte del viaje',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: [format.extension],
      bytes: bytes,
    );
  }

  /// Construye el nombre del archivo de exportación:
  /// `BayStream_<buque>_<viaje>.<extensión>`.
  ///
  /// El buque y el viaje van recortados y con `_` en lugar de los caracteres
  /// `<>:"/\|?*`; si alguno queda vacío, `sin_dato`. La extensión es el
  /// nombre interno del formato.
  String buildFileName(VesselVoyage voyage, VoyageExportFormat format) {
    final vesselName = _safeFileNamePart(voyage.vessel.name);
    final voyageNumber = _safeFileNamePart(voyage.voyageNumber);
    return 'BayStream_${vesselName}_$voyageNumber.${format.extension}';
  }

  /// Carácter que fuerza a Excel a leer el campo como texto.
  ///
  /// Se elige la tabulación y no la comilla simple porque Excel oculta la
  /// tabulación al importar y en cambio muestra la comilla como parte del
  /// dato. Tampoco se usa `="0030410"`: esa forma es una fórmula, y sería
  /// introducir el defecto 5.4 mientras se corrige el de los ceros.
  static const String _excelTextGuard = '\t';

  /// Indica si Excel interpretaría el campo como algo distinto del texto que
  /// trae, y por tanto hay que protegerlo.
  ///
  /// Cubre los dos defectos a la vez, porque son el mismo mecanismo:
  ///
  /// - **Ceros a la izquierda (C-6).** La posición de estiba es de siete
  ///   dígitos: `0030410` es bahía 003, fila 04, nivel 10. Excel la lee como
  ///   número y la deja en `30410`.
  /// - **Inyección de fórmulas (defecto 5.4 de la auditoría).** Un campo que
  ///   empieza en `=`, `+`, `@` o un carácter de control se evalúa al abrir
  ///   el archivo. El contenido viene de un BAPLIE de terceros.
  ///
  /// El signo menos se trata aparte: `-18.5` es una temperatura legítima y
  /// tiene que seguir siendo un número en Excel. Solo se protege cuando lo
  /// que sigue al signo no forma un número, que es cuando es una fórmula.
  static bool _needsExcelTextGuard(String text) {
    if (text.isEmpty) return false;
    if (RegExp(r'^0\d').hasMatch(text)) return true;
    if (RegExp(r'^[=+@\t\r\n]').hasMatch(text)) return true;
    if (text.startsWith('-') && double.tryParse(text) == null) return true;
    return false;
  }

  String _escapeCsvField(Object? value) {
    final text = value?.toString() ?? '';
    final guarded = _needsExcelTextGuard(text);
    final protected = guarded ? '$_excelTextGuard$text' : text;
    final escaped = protected.replaceAll('"', '""');
    // Un campo protegido se entrecomilla siempre: la tabulación suelta queda
    // a merced de cómo cada lector delimite los campos.
    final needsQuotes = guarded ||
        escaped.contains(',') ||
        escaped.contains('"') ||
        escaped.contains('\r') ||
        escaped.contains('\n');
    return needsQuotes ? '"$escaped"' : escaped;
  }

  String _safeFileNamePart(String value) {
    final sanitized = value.trim().replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    return sanitized.isEmpty ? 'sin_dato' : sanitized;
  }
}
