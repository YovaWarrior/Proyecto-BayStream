// T-152 (RNF-005) · Guarda de capas sobre el lib/ de verdad.
//
// La autoprueba de T-99 (test/t99_instrumentos_test.dart) ejercita el
// instrumento con textos sintéticos: dice que cuenta bien, no que el árbol
// esté limpio. Entre T-99 y T-152 las violaciones pasaron de 11 a 15 sin que
// nada lo impidiera. Esta prueba corre el mismo instrumento sobre los
// archivos reales y frena la suite en cuanto aparece una.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/t99_capas.dart';

void main() {
  test('RNF-005 · capas: el lib/ real no tiene violaciones', () {
    final raiz = Directory.current.path;
    final lib = fuentesDeLib(raiz);
    expect(lib.fuentes, isNotEmpty, reason: 'No se encontró lib/ desde $raiz');
    final r = revisarCapas(lib.fuentes, nombreDelPaquete(raiz));
    expect(
      r.violaciones,
      isEmpty,
      reason: 'Violaciones de capas (reglas 1 a 3 de tool/t99_capas.dart):\n'
          '${r.violaciones.map((v) => '${v.archivo}:${v.linea} · ${v.regla} · ${v.importa}').join('\n')}',
    );
  });
}
