// T-151 · Arreglo de fondo de O-120-8 y T120-E2-02 (`docs/T151-RESULTADOS.md`;
// SPRINT-4.md 10.188).
//
// En la oficina el plano va dentro de la columna. Sobre una celda vacía, al
// 100 %, el primer dedo dejaba sola en la arena al arrastre de la columna, que
// arrancaba sin que el dedo se moviera y tapaba el plano con su
// `IgnorePointer`: el segundo dedo nunca llegaba y la escala quedaba en 1.000.
// Ahora la columna lleva un `Listener` por encima de su `Scrollable`, que le
// entrega al plano los contactos que bajaron dentro de su caja, y con dos
// puestos la columna se congela (`contactosDelPlanoProvider`).
//
// R2 a R8 y R10 son las rojas de la Fase 1 que no estaban en la suite (R1 y R9
// voltearon en `test/t120_pellizco_test.dart`). Cuáles eran de verdad rojas
// contra `0f63467` está en la tabla real del informe (guardia (d) de 10.188).
// N1 a N11 son las no-regresiones: verdes antes y después. Las de guardias
// miran el conteo, que la 10.188 pide que siempre vuelva a 0.
//
// Con eventos sintéticos por `tester.sendEventToBinding`, como T-120: no es
// una pantalla táctil de verdad. Buque sintético de T-117 (BUQUE MANUAL,
// TSTU) y, para Carga con plan, el de T-133.
import 'package:baystream/core/design/design.dart';
import 'package:baystream/features/vessel/presentation/pages/vessel_overview_page.dart';
import 'package:baystream/features/vessel/presentation/providers/plano_providers.dart';
import 'package:baystream/features/vessel/presentation/widgets/loading_controls.dart'
    show LoadingCell;
import 'package:baystream/features/vessel/presentation/widgets/loading_plan_controls.dart'
    show BayPlanMode;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/t117_oficina_support.dart';
import 'support/t133_marca_support.dart';

/// La ventana de 1366 × 690, la de las pruebas de T-120.
const _ventana = Size(1366, 690);

final _windows = TargetPlatformVariant.only(TargetPlatform.windows);
final _android = TargetPlatformVariant.only(TargetPlatform.android);

/// Una celda vacía de la bahía 002, en la fila 00 (el centro) y el nivel 90.
final _celdaVacia = find.byKey(const ValueKey('cell-0-90'));

/// Un contenedor de la bahía 002 (TSTU0000011): su toque abre el detalle.
final _celdaOcupada = find.byKey(const ValueKey('cell-1-82'));

/// Una celda vacía cualquiera: una `BsCelda` sin `onTap`. Es la clave que
/// llevan las celdas de todos los buques, también las del plan de carga.
final _celdaLibre = find
    .byWidgetPredicate((w) =>
        w is BsCelda &&
        w.onTap == null &&
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('cell-'))
    .first;

final _columnaDelPlano = find.byKey(const ValueKey('columna-del-plano'));

/// El `Listener` del plano, que cuenta en el teléfono y no en la oficina.
final _escuchaDelPlano = find.byKey(const ValueKey('plan-zoom-gesture'));

/// Un cuadro de 60 Hz.
const _cuadro = Duration(milliseconds: 16);

String _tamano(Size t) => '${t.width.toInt()} × ${t.height.toInt()}';

double _zoom(ProviderContainer scope) => scope.read(planZoomProvider);

int _contactos(ProviderContainer scope) =>
    scope.read(contactosDelPlanoProvider);

ScrollPosition _columna(WidgetTester tester) => tester
    .state<ScrollableState>(find
        .descendant(of: _columnaDelPlano, matching: find.byType(Scrollable))
        .first)
    .position;

/// Si la columna está congelada.
bool _congelada(WidgetTester tester) =>
    tester.widget<CustomScrollView>(_columnaDelPlano).physics
        is NeverScrollableScrollPhysics;

ScrollPosition _rejilla(WidgetTester tester, Finder celda) =>
    Scrollable.of(tester.element(celda), axis: Axis.horizontal).position;

/// Si una bajada en [punto] llegaría al `Listener` del plano.
bool _elPlanoRecibe(WidgetTester tester, Offset punto) {
  final resultado = HitTestResult();
  WidgetsBinding.instance.hitTestInView(resultado, punto, tester.view.viewId);
  final escucha = tester.renderObject(_escuchaDelPlano);
  return resultado.path.any((entrada) => identical(entrada.target, escucha));
}

/// Lleva [objetivo] a la vista y comprueba que su centro está sobre el plano:
/// si no, la prueba no estaría midiendo un pellizco.
Future<Offset> _sobreElPlano(WidgetTester tester, Finder objetivo) async {
  await Scrollable.ensureVisible(tester.element(objetivo), alignment: 0.5);
  await tester.pumpAndSettle();
  final centro = tester.getCenter(objetivo);
  expect(_elPlanoRecibe(tester, centro), isTrue,
      reason: 'el centro de ${objetivo.toString()} tiene que caer sobre el '
          'plano');
  return centro;
}

/// Un punto del plano que está a la vista en la columna.
Offset _puntoDelPlano(WidgetTester tester) {
  final visible = tester
      .getRect(_escuchaDelPlano)
      .intersect(tester.getRect(_columnaDelPlano));
  expect(visible.isEmpty, isFalse, reason: 'algo del plano está a la vista');
  return visible.center;
}

/// Un pellizco con los dos dedos todavía puestos.
class _Pellizco {
  _Pellizco(this.uno, this.dos, this.escala);
  final TestPointer uno;
  final TestPointer dos;
  final double escala;
}

/// Dos dedos: el primero en [foco] y el segundo a 40 dp a la derecha, que se
/// separan hasta 160 dp (×4) en seis cuadros. Con [camina], el primero camina
/// esa distancia antes de que baje el segundo, y entonces el segundo baja a
/// 70 dp, para que empiecen igual de separados. Deja los dos puestos.
Future<_Pellizco> _separar(
  WidgetTester tester,
  ProviderContainer scope,
  Offset foco, {
  Offset camina = Offset.zero,
  int puntero = 11,
}) async {
  final uno = TestPointer(puntero);
  final dos = TestPointer(puntero + 1);
  await tester.sendEventToBinding(uno.down(foco));
  if (camina != Offset.zero) {
    await tester.sendEventToBinding(uno.move(foco + camina));
  }
  await tester.pump();
  final segundo = foco + camina + const Offset(40, 0);
  await tester.sendEventToBinding(dos.down(segundo));
  await tester.pump();
  for (var i = 1; i <= 6; i++) {
    await tester
        .sendEventToBinding(uno.move(foco + camina - Offset(10.0 * i, 0)));
    await tester.sendEventToBinding(dos.move(segundo + Offset(10.0 * i, 0)));
    await tester.pump(_cuadro);
  }
  return _Pellizco(uno, dos, _zoom(scope));
}

Future<void> _levantar(WidgetTester tester, _Pellizco pellizco) async {
  await tester.sendEventToBinding(pellizco.uno.up());
  await tester.sendEventToBinding(pellizco.dos.up());
  await tester.pumpAndSettle();
}

/// Un dedo baja en [desde] y camina hasta [hasta] en seis cuadros; luego se
/// levanta y todo se asienta.
Future<void> _arrastrar(
  WidgetTester tester,
  Offset desde,
  Offset hasta, {
  int puntero = 21,
}) async {
  final dedo = TestPointer(puntero);
  await tester.sendEventToBinding(dedo.down(desde));
  await tester.pump();
  final paso = (hasta - desde) / 6;
  for (var i = 1; i <= 6; i++) {
    await tester.sendEventToBinding(dedo.move(desde + paso * i.toDouble()));
    await tester.pump(_cuadro);
  }
  await tester.sendEventToBinding(dedo.up());
  await tester.pumpAndSettle();
}

/// Que el foco se pierda y vuelva, con los contactos que estén puestos.
Future<void> _perderElFoco(WidgetTester tester) async {
  for (final estado in [
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(estado);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  group(
      'T-151 · R2 a R8 · el pellizco que empezaba donde la columna arrancaba sola',
      () {
    for (final (id, tamano, plataforma) in [
      ('R2', const Size(915, 412), _android),
      ('R3', const Size(1280, 800), _android),
      ('R4', const Size(1920, 1080), _windows),
    ]) {
      testWidgets(
          '$id · ${_tamano(tamano)} · celda vacía, al 100 %: dos dedos amplían',
          (tester) async {
        final scope = await t117Pump(tester, tamano: tamano);
        final foco = await _sobreElPlano(tester, _celdaVacia);
        final pellizco = await _separar(tester, scope, foco);
        debugPrint('$id · ${_tamano(tamano)}, celda vacía al 100 %: escala '
            '${pellizco.escala.toStringAsFixed(3)}');
        expect(pellizco.escala, greaterThan(2.5),
            reason: 'el plano ve el segundo dedo y amplía hasta el tope');
        expect(tester.takeException(), isNull);
      }, variant: plataforma);
    }

    for (final tamano in [const Size(1280, 800), const Size(915, 412)]) {
      testWidgets(
          'R5 · ${_tamano(tamano)} · celda ocupada y el primer dedo camina '
          '30 dp antes de que baje el segundo: dos dedos amplían',
          (tester) async {
        final scope = await t117Pump(tester, tamano: tamano);
        final foco = await _sobreElPlano(tester, _celdaOcupada);
        final pellizco =
            await _separar(tester, scope, foco, camina: const Offset(30, 0));
        debugPrint('R5 · ${_tamano(tamano)}, contenedor con 30 dp antes: '
            'escala ${pellizco.escala.toStringAsFixed(3)}');
        expect(pellizco.escala, greaterThan(2.5),
            reason: 'aunque la columna ya arrastrara, el plano ve el segundo '
                'dedo');
        expect(tester.takeException(), isNull);
      }, variant: _android);
    }

    testWidgets(
        'R6 · 1280 × 800 · el hueco entre bloques (la línea de tapa): dos '
        'dedos amplían', (tester) async {
      final scope = await t117Pump(tester, tamano: const Size(1280, 800));
      final foco = await _sobreElPlano(
          tester, find.byKey(const ValueKey('linea-de-tapa')));
      final pellizco = await _separar(tester, scope, foco);
      debugPrint('R6 · 1280 × 800, línea de tapa: escala '
          '${pellizco.escala.toStringAsFixed(3)}');
      expect(pellizco.escala, greaterThan(2.5),
          reason:
              'lo que no es celda tampoco tiene quién retenga a la columna');
      expect(tester.takeException(), isNull);
    }, variant: _android);

    testWidgets(
        'R7 · 915 × 412 · Descarga · celda vacía, al 100 %: dos dedos amplían',
        (tester) async {
      final scope = await t117Pump(tester,
          tamano: const Size(915, 412), modo: BayPlanMode.discharge);
      final foco = await _sobreElPlano(tester, _celdaVacia);
      final pellizco = await _separar(tester, scope, foco);
      debugPrint('R7 · 915 × 412, Descarga, celda vacía: escala '
          '${pellizco.escala.toStringAsFixed(3)}');
      expect(pellizco.escala, greaterThan(2.5),
          reason:
              'en Descarga la celda vacía tampoco pone a nadie en la arena');
      expect(tester.takeException(), isNull);
    }, variant: _android);

    for (final tamano in [const Size(1280, 800), const Size(915, 412)]) {
      testWidgets(
          'R8 · ${_tamano(tamano)} · Carga con plan · celda vacía, destino de '
          'arrastre, al 100 %: dos dedos amplían', (tester) async {
        final scope =
            await t133PumpCarga(tester, tamano: tamano, muelle: false);
        final foco = await _sobreElPlano(tester, _celdaLibre);
        final pellizco = await _separar(tester, scope, foco);
        debugPrint('R8 · ${_tamano(tamano)}, Carga con plan, celda vacía: '
            'escala ${pellizco.escala.toStringAsFixed(3)}');
        expect(pellizco.escala, greaterThan(2.5),
            reason: 'PlanDragCell es MetaData y DragTarget: no retiene a la '
                'columna, y el plano tiene que ver el segundo dedo');
        expect(tester.takeException(), isNull);
      }, variant: _android);
    }
  });

  testWidgets(
      'R10 · 1366 × 690 · dos contactos sin levantar y el foco perdido: un '
      'toque en un contenedor vuelve a abrir su detalle', (tester) async {
    final scope = await t117Pump(tester, tamano: _ventana);
    final foco = tester.getCenter(_celdaVacia);
    await tester.sendEventToBinding(TestPointer(11).down(foco));
    await tester.pump();
    await tester
        .sendEventToBinding(TestPointer(12).down(foco + const Offset(80, 0)));
    await tester.pump();
    expect(_contactos(scope), 2, reason: 'el plano conoce a los dos');
    await _perderElFoco(tester);
    expect(_contactos(scope), 0,
        reason: 'guardia (a): al perder el foco no queda ninguno');
    expect(_congelada(tester), isFalse);

    // El contenedor queda debajo del pliegue: se trae a la vista, sobre el
    // plano, y se toca ahí.
    await tester.tapAt(await _sobreElPlano(tester, _celdaOcupada));
    await tester.pumpAndSettle();
    expect(scope.read(celdaSeleccionadaProvider)?.containerId, 'TSTU0000011',
        reason: 'la columna ya no está arrastrando con el contacto viejo');
    expect(tester.takeException(), isNull);
  }, variant: _windows);

  group('T-151 · N1 a N3 y N7 a N9 · lo que ya funcionaba sigue igual', () {
    for (final (tamano, plataforma) in [
      (_ventana, _windows),
      (const Size(1280, 800), _android),
      (const Size(915, 412), _android),
    ]) {
      testWidgets(
          'N1 · ${_tamano(tamano)} · un dedo desde una celda vacía, al 100 %, '
          'desplaza la columna', (tester) async {
        final scope = await t117Pump(tester, tamano: tamano);
        final foco = await _sobreElPlano(tester, _celdaVacia);
        final columna = _columna(tester);
        expect(columna.maxScrollExtent, greaterThan(100),
            reason: 'la columna tiene algo que desplazar');
        final antes = columna.pixels;
        await _arrastrar(tester, foco, foco - const Offset(0, 90), puntero: 31);
        final movida = columna.pixels - antes;
        debugPrint('N1 · ${_tamano(tamano)}, celda vacía: 90 dp hacia arriba, '
            'la columna se movió ${movida.toStringAsFixed(1)} dp');
        expect(movida, greaterThan(60), reason: 'un dedo sigue desplazándola');
        expect(_contactos(scope), 0, reason: 'levantado el dedo, ninguno');
        expect(tester.takeException(), isNull);
      }, variant: plataforma);
    }

    for (final (tamano, plataforma) in [
      (_ventana, _windows),
      (const Size(1280, 800), _android),
    ]) {
      testWidgets(
          'N2 · ${_tamano(tamano)} · un dedo desde un contenedor, al 100 %, '
          'desplaza la columna y no abre el detalle', (tester) async {
        final scope = await t117Pump(tester, tamano: tamano);
        final foco = await _sobreElPlano(tester, _celdaOcupada);
        final columna = _columna(tester);
        final antes = columna.pixels;
        await _arrastrar(tester, foco, foco - const Offset(0, 90), puntero: 31);
        final movida = columna.pixels - antes;
        debugPrint('N2 · ${_tamano(tamano)}, contenedor: 90 dp hacia arriba, '
            'la columna se movió ${movida.toStringAsFixed(1)} dp');
        expect(movida, greaterThan(30));
        expect(scope.read(celdaSeleccionadaProvider), isNull,
            reason: 'arrastrar no es tocar');
        expect(tester.takeException(), isNull);
      }, variant: plataforma);
    }

    testWidgets(
        'N3 · 1366 × 690 · con la escala en 2: un dedo en vertical desplaza '
        'la columna y en horizontal, la rejilla', (tester) async {
      final scope = await t117Pump(tester, tamano: _ventana);
      scope.read(planZoomProvider.notifier).fijar(2);
      await tester.pumpAndSettle();
      final foco = await _sobreElPlano(tester, _celdaOcupada);
      final rejilla = _rejilla(tester, _celdaOcupada);
      expect(rejilla.maxScrollExtent, greaterThan(100),
          reason: 'al 200 % la bahía no cabe');

      final columna = _columna(tester);
      final columnaAntes = columna.pixels;
      await _arrastrar(tester, foco, foco - const Offset(0, 60), puntero: 31);
      expect(columna.pixels, greaterThan(columnaAntes),
          reason: 'el vertical sigue siendo de la columna');

      final ahora = tester.getCenter(_celdaOcupada);
      final rejillaAntes = _rejilla(tester, _celdaOcupada).pixels;
      final columnaQuieta = columna.pixels;
      await _arrastrar(tester, ahora, ahora - const Offset(60, 0), puntero: 32);
      expect(_rejilla(tester, _celdaOcupada).pixels, greaterThan(rejillaAntes),
          reason: 'el horizontal sigue siendo de la rejilla');
      expect(columna.pixels, closeTo(columnaQuieta, 0.01));
      expect(scope.read(celdaSeleccionadaProvider), isNull);
      expect(tester.takeException(), isNull);
    }, variant: _windows);

    testWidgets(
        'N4 · 1280 × 800 · Contenido: el toque en un contenedor abre su '
        'detalle, y en una celda vacía no hace nada', (tester) async {
      final scope = await t117Pump(tester, tamano: const Size(1280, 800));
      await _sobreElPlano(tester, _celdaVacia);
      await tester.tap(_celdaOcupada);
      await tester.pumpAndSettle();
      expect(scope.read(celdaSeleccionadaProvider)?.containerId, 'TSTU0000011');
      scope.read(celdaSeleccionadaProvider.notifier).limpiar();
      await tester.pumpAndSettle();

      await tester.tap(_celdaVacia);
      await tester.pumpAndSettle();
      expect(scope.read(celdaSeleccionadaProvider), isNull,
          reason: 'una celda vacía no tiene detalle');
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      expect(tester.takeException(), isNull);
    }, variant: _android);

    testWidgets(
        'N4 · 915 × 412 · Descarga: el toque en un contenedor pendiente llega '
        'a la celda', (tester) async {
      final scope = await t117Pump(tester,
          tamano: const Size(915, 412), modo: BayPlanMode.discharge);
      await _sobreElPlano(tester, _celdaOcupada);
      await tester.tap(_celdaOcupada);
      await tester.pumpAndSettle();
      // Sin operación guardada en este arnés, la celda dice por qué no
      // registra: un aviso, que lleva su texto largo y su corto.
      final aviso = find.byType(SnackBar);
      expect(aviso, findsOneWidget);
      expect(
        find.descendant(
            of: aviso, matching: find.textContaining('operación guardada')),
        findsWidgets,
      );
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      expect(tester.takeException(), isNull);
    }, variant: _android);

    testWidgets(
        'N4 · 1280 × 800 · Carga con plan: el toque en una celda de carga '
        'abre su detalle', (tester) async {
      final scope = await t133PumpCarga(tester,
          tamano: const Size(1280, 800), muelle: false);
      await _sobreElPlano(tester, find.byType(LoadingCell).first);
      await tester.tap(find.byType(LoadingCell).first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      expect(tester.takeException(), isNull);
    }, variant: _android);

    for (final tamano in [
      const Size(360, 800),
      const Size(412, 915),
      const Size(360, 640),
    ]) {
      testWidgets(
          'N7 · ${_tamano(tamano)} · en el teléfono dos dedos que empiezan en '
          'una celda vacía amplían, y no publican conteo', (tester) async {
        final scope = await t117Pump(tester, tamano: tamano);
        final foco = await _sobreElPlano(tester, _celdaVacia);
        final pellizco = await _separar(tester, scope, foco);
        debugPrint('N7 · ${_tamano(tamano)}, teléfono, celda vacía: escala '
            '${pellizco.escala.toStringAsFixed(3)}');
        expect(pellizco.escala, greaterThan(2.5),
            reason: 'el teléfono no cambia');
        expect(_contactos(scope), 0, reason: 'sin columna no hay conteo');
        expect(tester.takeException(), isNull);
      }, variant: _android);
    }

    testWidgets(
        'N7 · 360 × 800 → 1280 × 800 · al pasar del teléfono a la oficina a '
        'mitad de un pellizco, la columna nace libre', (tester) async {
      final scope = await t117Pump(tester, tamano: const Size(360, 800));
      final foco = await _sobreElPlano(tester, _celdaVacia);
      final pellizco = await _separar(tester, scope, foco);
      expect(pellizco.escala, greaterThan(2.5));

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(_columnaDelPlano, findsOneWidget, reason: 'es la oficina');
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse,
          reason: 'los dedos viejos no cuentan');
      expect(_zoom(scope), closeTo(pellizco.escala, 1e-9),
          reason: 'la escala se queda donde quedó');
      expect(tester.takeException(), isNull);
    }, variant: _android);

    testWidgets(
        'N8 · 1366 × 690 · celda ocupada, sin mover el primer dedo antes: dos '
        'dedos amplían', (tester) async {
      final scope = await t117Pump(tester, tamano: _ventana);
      final foco = await _sobreElPlano(tester, _celdaOcupada);
      final pellizco = await _separar(tester, scope, foco);
      debugPrint('N8 · 1366 × 690, contenedor sin caminar: escala '
          '${pellizco.escala.toStringAsFixed(3)}');
      expect(pellizco.escala, greaterThan(2.5));
      expect(tester.takeException(), isNull);
    }, variant: _windows);

    testWidgets(
        'N9 · 1366 × 690 · celda vacía con la escala en 2: dos dedos amplían',
        (tester) async {
      final scope = await t117Pump(tester, tamano: _ventana);
      scope.read(planZoomProvider.notifier).fijar(2);
      await tester.pumpAndSettle();
      final foco = tester.getCenter(_celdaVacia);
      final pellizco = await _separar(tester, scope, foco);
      debugPrint('N9 · 1366 × 690, celda vacía a 2: escala '
          '${pellizco.escala.toStringAsFixed(3)}');
      expect(pellizco.escala, greaterThan(2.5));
      expect(tester.takeException(), isNull);
    }, variant: _windows);
  });

  group('T-151 · N10 y N11 · la silueta no es el plano, y la columna vuelve',
      () {
    testWidgets(
        'N10 · 1280 × 800 · un dedo en el plano y otro en la silueta: no '
        'amplía y la columna sigue con los dedos', (tester) async {
      final scope = await t117Pump(tester, tamano: const Size(1280, 800));
      final foco = await _sobreElPlano(tester, _celdaVacia);
      final silueta =
          tester.getCenter(find.byKey(const ValueKey('silueta-del-viaje')));
      expect(_elPlanoRecibe(tester, silueta), isFalse,
          reason: 'la silueta no es el plano');
      final columna = _columna(tester);
      final antes = columna.pixels;

      final uno = TestPointer(11);
      final dos = TestPointer(12);
      await tester.sendEventToBinding(uno.down(foco));
      await tester.pump();
      await tester.sendEventToBinding(dos.down(silueta));
      await tester.pump();
      // Los dos hacia arriba: la columna va con el dedo que siga (en Android,
      // con el último), y arriba de todo no tendría a dónde ir.
      for (var i = 1; i <= 6; i++) {
        await tester.sendEventToBinding(uno.move(foco - Offset(0, 15.0 * i)));
        await tester
            .sendEventToBinding(dos.move(silueta - Offset(0, 15.0 * i)));
        await tester.pump(_cuadro);
      }
      expect(_zoom(scope), 1, reason: 'solo hay un contacto del plano');
      expect(_congelada(tester), isFalse);
      await tester.sendEventToBinding(uno.up());
      await tester.sendEventToBinding(dos.up());
      await tester.pumpAndSettle();
      expect(_zoom(scope), 1);
      expect(columna.pixels, greaterThan(antes),
          reason: 'los dedos desplazaron la columna');
      expect(tester.takeException(), isNull);
    }, variant: _android);

    // Desde un contenedor el pellizco ya ocurría: esa variante mide lo mismo
    // en la base y después. Desde una celda vacía solo ocurre con el arreglo
    // de T-151, así que en la base no pasa de su precondición.
    for (final (desde, celda) in [
      ('un contenedor', _celdaOcupada),
      ('una celda vacía', _celdaVacia),
    ]) {
      for (final (tamano, plataforma) in [
        (const Size(1280, 800), _android),
        (_ventana, _windows),
      ]) {
        testWidgets(
            'N11 · ${_tamano(tamano)} · tras un pellizco que empieza en $desde, '
            'un dedo nuevo vuelve a desplazar la columna', (tester) async {
          final scope = await t117Pump(tester, tamano: tamano);
          final foco = await _sobreElPlano(tester, celda);
          final pellizco = await _separar(tester, scope, foco);
          expect(pellizco.escala, greaterThan(2.5));
          await _levantar(tester, pellizco);
          expect(_congelada(tester), isFalse,
              reason: 'levantados los dos, libre');

          final columna = _columna(tester);
          final antes = columna.pixels;
          final punto = _puntoDelPlano(tester);
          await _arrastrar(tester, punto, punto - const Offset(0, 90),
              puntero: 21);
          final movida = columna.pixels - antes;
          debugPrint('N11 · ${_tamano(tamano)}, tras un pellizco desde '
              '$desde un dedo nuevo movió la columna '
              '${movida.toStringAsFixed(1)} dp');
          expect(movida, greaterThan(30));
          expect(_contactos(scope), 0);
          expect(tester.takeException(), isNull);
        }, variant: plataforma);
      }
    }
  });

  group('T-151 · guardias de 10.188', () {
    testWidgets(
        'guardia (b) · 1366 × 690 · en la oficina el Listener del plano no '
        'cuenta contactos: solo le quedan las señales y el touchpad',
        (tester) async {
      await t117Pump(tester, tamano: _ventana);
      final oido = tester.widget<Listener>(_escuchaDelPlano);
      expect(oido.onPointerDown, isNull);
      expect(oido.onPointerMove, isNull);
      expect(oido.onPointerUp, isNull);
      expect(oido.onPointerCancel, isNull);
      expect(oido.onPointerSignal, isNotNull,
          reason: 'la rueda y Ctrl + rueda');
      expect(oido.onPointerPanZoomStart, isNotNull, reason: 'el touchpad');
      expect(oido.onPointerPanZoomUpdate, isNotNull);
      expect(oido.onPointerPanZoomEnd, isNotNull);
    }, variant: _windows);

    testWidgets(
        'guardia (b) · 360 × 800 · en el teléfono el Listener del plano cuenta '
        'los contactos, como siempre', (tester) async {
      await t117Pump(tester, tamano: const Size(360, 800));
      final oido = tester.widget<Listener>(_escuchaDelPlano);
      expect(oido.onPointerDown, isNotNull);
      expect(oido.onPointerMove, isNotNull);
      expect(oido.onPointerUp, isNotNull);
      expect(oido.onPointerCancel, isNotNull);
      expect(oido.onPointerSignal, isNotNull);
      expect(oido.onPointerPanZoomStart, isNotNull);
    }, variant: _android);

    testWidgets(
        'guardias (a) y (b) · 1366 × 690 · un contacto cuenta uno y no '
        'congela; dos cuentan dos y congelan; sin ninguno, 0', (tester) async {
      final scope = await t117Pump(tester, tamano: _ventana);
      final foco = tester.getCenter(_celdaVacia);
      expect(_contactos(scope), 0);

      final uno = TestPointer(11);
      await tester.sendEventToBinding(uno.down(foco));
      await tester.pump();
      expect(_contactos(scope), 1, reason: 'ni dos (doble conteo) ni cero');
      expect(_congelada(tester), isFalse,
          reason: 'un dedo desplaza la columna');

      final dos = TestPointer(12);
      await tester.sendEventToBinding(dos.down(foco + const Offset(80, 0)));
      await tester.pump();
      expect(_contactos(scope), 2,
          reason: 'ni cuatro: el Listener de adentro no vuelve a contar');
      expect(_congelada(tester), isTrue,
          reason: 'con dos, la columna se congela');

      // Al levantar uno (D7 de 10.188): la columna se libera, pero el dedo
      // que queda no la desplaza hasta levantarse.
      final columna = _columna(tester);
      final antes = columna.pixels;
      await tester.sendEventToBinding(uno.up());
      await tester.pump();
      expect(_contactos(scope), 1);
      expect(_congelada(tester), isFalse);
      for (var i = 1; i <= 4; i++) {
        await tester.sendEventToBinding(dos.move(foco + Offset(80, -15.0 * i)));
        await tester.pump(_cuadro);
      }
      expect(columna.pixels, closeTo(antes, 0.01),
          reason: 'el dedo que queda no la desplaza');
      expect(_zoom(scope), 1, reason: 'un dedo solo no amplifica');

      // Cancelado el último, como lo cancela el sistema.
      await tester.sendEventToBinding(dos.cancel());
      await tester.pump();
      expect(_contactos(scope), 0,
          reason: 'guardia (a): el último que se va lo deja en 0');
      expect(_congelada(tester), isFalse);
      expect(tester.takeException(), isNull);
    }, variant: _windows);

    testWidgets(
        'guardia (c) · 1280 × 800 · un dedo en el plano y otro en la silueta: '
        'cuenta uno y no congela', (tester) async {
      final scope = await t117Pump(tester, tamano: const Size(1280, 800));
      final foco = tester.getCenter(_celdaVacia);
      final silueta =
          tester.getCenter(find.byKey(const ValueKey('silueta-del-viaje')));
      expect(_contactos(scope), 0);

      final uno = TestPointer(11);
      await tester.sendEventToBinding(uno.down(foco));
      await tester.pump();
      expect(_contactos(scope), 1);

      final dos = TestPointer(12);
      await tester.sendEventToBinding(dos.down(silueta));
      await tester.pump();
      expect(_contactos(scope), 1,
          reason: 'límite estricto: solo lo que baja dentro de la caja');
      expect(_congelada(tester), isFalse);
      await tester.sendEventToBinding(uno.cancel());
      await tester.pump();
      expect(_contactos(scope), 0);
      await tester.sendEventToBinding(dos.up());
      await tester.pump();
      expect(_contactos(scope), 0, reason: 'el de la silueta nunca estuvo');
      expect(tester.takeException(), isNull);
    }, variant: _android);

    // En la oficina el detalle nunca es hoja: desde 1200 dp va al panel fijo, y
    // antes abre el panel flotante, que vive en el mismo `Stack` de la página,
    // encima de la columna. Es el vecino más cercano al `Listener` nuevo.
    testWidgets(
        'guardia (c) · 915 × 412 · con el panel flotante abierto encima, dos '
        'dedos sobre el panel no llegan al plano; cerrado, todo responde',
        (tester) async {
      final scope = await t117Pump(tester, tamano: const Size(915, 412));
      await _sobreElPlano(tester, _celdaOcupada);
      await tester.tap(_celdaOcupada);
      await tester.pumpAndSettle();
      final panel = find.byKey(const ValueKey('panel-flotante'));
      expect(panel, findsOneWidget, reason: 'sin panel fijo, el detalle flota');

      // Donde el panel tapa el plano: ahí los dedos caen dentro de la caja del
      // plano, y contarían si el panel los dejara pasar.
      final tapado =
          tester.getRect(panel).intersect(tester.getRect(_escuchaDelPlano));
      debugPrint('guardia (c) · 915 × 412, el panel flotante tapa del plano '
          '${tapado.width.toStringAsFixed(0)} × '
          '${tapado.height.toStringAsFixed(0)} dp');
      expect(tapado.width, greaterThanOrEqualTo(240),
          reason: 'el panel tapa bastante plano');
      expect(tapado.height, greaterThan(0));
      final pellizco = await _separar(
          tester, scope, Offset(tapado.left + 80, tapado.center.dy));
      expect(pellizco.escala, 1,
          reason: 'el panel está encima: el plano no ve los dedos');
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      await _levantar(tester, pellizco);
      expect(_zoom(scope), 1);
      expect(panel, findsOneWidget, reason: 'el panel sigue abierto');

      await tester.tap(find.byKey(const ValueKey('cerrar-panel')));
      await tester.pumpAndSettle();
      expect(panel, findsNothing);

      // El remate arranca de un contenedor, donde el pellizco ya funcionaba en
      // la base: así esta prueba mide lo mismo antes y después.
      final centro = await _sobreElPlano(tester, _celdaOcupada);
      final otro = await _separar(tester, scope, centro);
      expect(otro.escala, greaterThan(2.5),
          reason: 'cerrado el panel, el plano vuelve a ver los dedos');
      await _levantar(tester, otro);
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      expect(tester.takeException(), isNull);
    }, variant: _android);

    testWidgets(
        'guardia (c) · 1280 × 800 · Carga con plan · con el diálogo de detalle '
        'abierto encima, dos dedos sobre el diálogo no llegan al plano',
        (tester) async {
      final scope = await t133PumpCarga(tester,
          tamano: const Size(1280, 800), muelle: false);
      final celda = find.byType(LoadingCell).first;
      await _sobreElPlano(tester, celda);
      await tester.tap(celda);
      await tester.pumpAndSettle();
      final dialogo = find.byType(AlertDialog);
      expect(dialogo, findsOneWidget);

      // El diálogo de Carga ocupa el alto que necesita y la ruta modal lo
      // centra: su rect mide el ancho disponible, y la barrera tapa el resto.
      // Los dedos van donde el rect cubre el plano.
      final tapado =
          tester.getRect(dialogo).intersect(tester.getRect(_escuchaDelPlano));
      debugPrint('guardia (c) · 1280 × 800, el diálogo tapa del plano '
          '${tapado.width.toStringAsFixed(0)} × '
          '${tapado.height.toStringAsFixed(0)} dp');
      expect(tapado.width, greaterThanOrEqualTo(240),
          reason: 'el diálogo tapa bastante plano');
      expect(tapado.height, greaterThan(0));
      final pellizco = await _separar(
          tester, scope, Offset(tapado.center.dx, tapado.center.dy));
      expect(pellizco.escala, 1,
          reason: 'el diálogo está encima: el plano no ve los dedos');
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      await _levantar(tester, pellizco);
      expect(_zoom(scope), 1);
      expect(dialogo, findsOneWidget, reason: 'el diálogo sigue abierto');

      Navigator.of(tester.element(dialogo)).pop();
      await tester.pumpAndSettle();
      expect(dialogo, findsNothing);

      final centro = await _sobreElPlano(tester, celda);
      final otro = await _separar(tester, scope, centro);
      expect(otro.escala, greaterThan(2.5),
          reason: 'cerrado el diálogo, el plano vuelve a ver los dedos');
      await _levantar(tester, otro);
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      expect(tester.takeException(), isNull);
    }, variant: _android);

    testWidgets(
        'guardia (a) · 1366 × 690 · al perder el foco con dos contactos '
        'puestos, el conteo vuelve a 0 y la columna queda libre',
        (tester) async {
      final scope = await t117Pump(tester, tamano: _ventana);
      final foco = tester.getCenter(_celdaVacia);
      await tester.sendEventToBinding(TestPointer(11).down(foco));
      await tester.pump();
      await tester
          .sendEventToBinding(TestPointer(12).down(foco + const Offset(80, 0)));
      await tester.pump();
      expect(_contactos(scope), 2);
      expect(_congelada(tester), isTrue);

      await _perderElFoco(tester);
      expect(_contactos(scope), 0, reason: '_soltarTodo() lo deja en 0');
      expect(_congelada(tester), isFalse);
      expect(scope.read(pellizcoDelPlanoProvider), isFalse);
      expect(tester.takeException(), isNull);
    }, variant: _windows);

    testWidgets(
        'guardia (a) · 1280 × 800 → 360 × 800 → 1280 × 800 · al cruzar los '
        '600 dp a mitad de un pellizco el conteo vuelve a 0 y la columna no '
        'queda congelada', (tester) async {
      final scope = await t117Pump(tester, tamano: const Size(1280, 800));
      final foco = await _sobreElPlano(tester, _celdaVacia);
      await _separar(tester, scope, foco);
      expect(_contactos(scope), 2);
      expect(_congelada(tester), isTrue);

      // La ventana se estrecha a un teléfono con los dos dedos puestos.
      tester.view.physicalSize = const Size(360, 800);
      await tester.pumpAndSettle();
      expect(_columnaDelPlano, findsNothing, reason: 'es el teléfono');
      expect(_contactos(scope), 0, reason: 'guardia (a): al cruzar, 0');

      // Y vuelve a la oficina: los dedos viejos no cuentan.
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      final columna = _columna(tester);
      final antes = columna.pixels;
      final punto = _puntoDelPlano(tester);
      await _arrastrar(tester, punto, punto - const Offset(0, 60), puntero: 21);
      expect(columna.pixels, greaterThan(antes),
          reason: 'un dedo nuevo desplaza la columna');
      expect(tester.takeException(), isNull);
    }, variant: _android);

    testWidgets(
        'guardia (a) · 1280 × 800 · al desmontarse el plano a mitad de un '
        'pellizco el conteo vuelve a 0, y al volver a armar la oficina la '
        'columna no está congelada', (tester) async {
      final scope = await t117Pump(tester, tamano: const Size(1280, 800));
      final foco = await _sobreElPlano(tester, _celdaVacia);
      await _separar(tester, scope, foco);
      expect(_contactos(scope), 2);
      expect(_congelada(tester), isTrue);

      // La página se va (otra ruta, o cerrar el viaje) con los dos puestos.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(_contactos(scope), 0,
          reason: 'guardia (a): dispose() lo deja en 0');

      // Y vuelve, con el mismo contenedor: la columna nace libre.
      await tester.pumpWidget(UncontrolledProviderScope(
        container: scope,
        child: MaterialApp(
          theme: BayStreamTema.claro(),
          darkTheme: BayStreamTema.oscuro(),
          home: const VesselOverviewPage(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(_columnaDelPlano, findsOneWidget);
      expect(_contactos(scope), 0);
      expect(_congelada(tester), isFalse);
      expect(tester.takeException(), isNull);
    }, variant: _android);
  });
}
