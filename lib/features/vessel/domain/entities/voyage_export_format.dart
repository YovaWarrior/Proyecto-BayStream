// T-152 (RNF-005): el formato de exportación lo nombran la pantalla (el menú
// «Exportar») y el exportador de `data/`, así que vive en el dominio, que es
// la única capa que los dos pueden importar.

/// Formatos disponibles desde el único punto de exportación del viaje.
enum VoyageExportFormat { pdf, csv, json }

/// Lo que la pantalla y el exportador le piden a un formato: la etiqueta
/// del menú «Exportar» y la extensión del archivo, que es su nombre interno.
extension VoyageExportFormatX on VoyageExportFormat {
  String get label => switch (this) {
        VoyageExportFormat.pdf => 'PDF',
        VoyageExportFormat.csv => 'CSV',
        VoyageExportFormat.json => 'JSON',
      };

  String get extension => name;
}
