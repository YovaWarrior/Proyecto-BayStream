import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/design.dart';
import '../../../../core/utils/iso_coordinate_parser.dart';
import '../../../../core/utils/voyage_number.dart';
import '../../di/composicion.dart' show exportServiceProvider, pdfReportServiceProvider;
import '../../domain/entities/entities.dart';
import '../../domain/repositories/operation_sync_repository.dart';
import '../../domain/services/discharge_sequence.dart';
import '../../domain/services/operation_progress.dart';
import '../../domain/services/operation_sources.dart';
import '../providers/vessel_providers.dart';
import '../providers/discharge_provider.dart' show offersDischarge;
import '../providers/loading_operation_provider.dart';
import '../providers/oficina_providers.dart';
import '../providers/plan_attach_provider.dart';
import '../providers/plano_providers.dart';
import '../providers/sync_providers.dart';
import '../providers/voyage_ui_state.dart';
import '../formatters/cuentas_de_los_filtros.dart';
import '../formatters/operation_text.dart';
import '../formatters/vessel_error_message.dart';
import '../widgets/voyage_summary_card.dart';
import '../widgets/reserved_slots_list_view.dart';
import '../widgets/containers_list_view.dart';
import '../widgets/inicio_view.dart';
import '../widgets/bay_plan_view.dart';
import '../widgets/container_search_delegate.dart';
import '../widgets/detalle_contenedor.dart';
import '../widgets/en_vivo_del_viaje.dart';
import '../widgets/filtros_de_la_lista.dart';
import '../widgets/hatch_operation_controls.dart';
import '../widgets/loading_plan_controls.dart'
    show BayPlanMode, SelectorDelModo;
import '../widgets/aviso_del_listado.dart';
import '../widgets/aviso_del_cierre.dart';
import '../widgets/aviso_del_plan.dart';
import '../widgets/avisos_del_viaje.dart';
import '../widgets/aviso_de_la_desactivacion.dart';
import '../widgets/dialogo_agregar_plan.dart';
import '../widgets/navegacion_del_viaje.dart';
import '../widgets/voyage_stats_view.dart';
import '../widgets/sync_status_chip.dart';
import 'export_list_import_page.dart';
import 'departure_baplie_page.dart';
import 'operation_progress_page.dart';
import 'vessel_geometry_page.dart';
import 'vessel_profiles_page.dart';
import 'recent_voyages_page.dart';
import 'stowage_alerts_page.dart';
import 'parameters_page.dart';
import 'voyage_comparison_page.dart';
import 'discharge_sequence_page.dart';

/// Página principal de la aplicación BayStream
///
/// Sin viaje es el inicio (`DESIGN.md` 9.1). Con un archivo leído, el plano
/// abre en previo («ver primero, confirmar después», `DESIGN.md` 7): se mira,
/// se busca y se colorea; para operar, publicar o exportar hay que confirmar
/// el perfil y la escala desde la banda. Confirmado, es lo de siempre.
///
/// Con un viaje, la navegación es adaptable (`DESIGN.md` 8 y 13.7): por
/// debajo de 600 dp la barra inferior (Plano · Lista · Avance · Estadísticas
/// · Más) y, en el muelle con una escala, la banda de la marca arriba; desde
/// 600 dp el riel con la marca encima y la cabecera de la oficina; desde
/// 1200 dp, además, el panel lateral de 360 con el detalle de la celda y
/// «En vivo». «Más» abre una hoja con lo que antes eran las ocho acciones
/// de la barra.
class VesselOverviewPage extends ConsumerStatefulWidget {
  const VesselOverviewPage({super.key});

  @override
  ConsumerState<VesselOverviewPage> createState() => _VesselOverviewPageState();
}

/// Por qué sale el panel flotante de la oficina (`DESIGN.md` 14.3): por el
/// mouse en el borde, que lo cierra al irse; o por el botón, por un toque en
/// el borde o por una celda, que lo dejan abierto hasta cerrarlo.
enum _PorQueFlota { mouse, boton, celda }

class _VesselOverviewPageState extends ConsumerState<VesselOverviewPage> {
  /// El panel flotante de la oficina: sin valor, guardado.
  _PorQueFlota? _flota;
  Timer? _abrirPorElMouse;
  Timer? _cerrarPorElMouse;

  /// Si el panel lateral está fijo a la vista (desde 1200 dp y sin ocultar),
  /// según el último `build`.
  bool _panelFijo = false;

  /// El registro de Atrás donde se anotó el flotante abierto (`DESIGN.md` 8).
  CerrablesDeAtras? _registro;
  late final VoidCallback _cerrarAlVolver = _cerrarFlotante;

  /// Cuánto espera el mouse en el borde y cuánto tarda en irse (14.3).
  static const Duration esperaDelBorde = Duration(milliseconds: 250);
  static const Duration esperaAlSalir = Duration(milliseconds: 400);

  /// T-120 · El desplazamiento de la Lista, que recuerda dónde estaba al
  /// cambiar de pestaña y empieza arriba al llegar desde Estadísticas.
  final _DesplazamientoQueRecuerda _scrollDeLaLista =
      _DesplazamientoQueRecuerda();

  /// T-120 (`DESIGN.md` 18.5) · Al llegar a la Lista desde una barra de
  /// Estadísticas, Atrás vuelve a Estadísticas una vez: se anota aquí y se
  /// olvida al cambiar de pestaña o de filtro.
  CerrablesDeAtras? _registroDeVolver;
  late final VoidCallback _volverAEstadisticas = _alVolverAEstadisticas;

  /// El destino que puso Estadísticas: mientras los filtros sigan así, Atrás
  /// vuelve.
  String? _destinoDeEstadisticas;

  /// D9 (10.149) · El título de la Lista: desde Estadísticas, la Lista se
  /// abre con él arriba de lo que se ve.
  final GlobalKey _tituloDeLaLista = GlobalKey(debugLabel: 'titulo-de-la-lista');

  /// O-120-4 (T-120, entrega 2) · Desde Estadísticas, la Lista se dispone
  /// en el primer cuadro arriba, y salta a su título en el siguiente: ese
  /// cuadro enseñaba el resumen del viaje (se veía en Windows y en la Web).
  /// Mientras tanto la Lista se dispone, pero no se pinta.
  bool _listaSinSaltar = false;

  @override
  void dispose() {
    _abrirPorElMouse?.cancel();
    _cerrarPorElMouse?.cancel();
    _registro?.olvidar(_cerrarAlVolver);
    _registroDeVolver?.olvidar(_volverAEstadisticas);
    _scrollDeLaLista.dispose();
    super.dispose();
  }

  /// T-120 (10.46) · Desde una barra de Estadísticas: la Lista filtrada por
  /// ese puerto ([puerto] `null` es «Sin destino»), sin naviera ni carga
  /// especial (la barra cuenta todas), arriba.
  void _irALaListaPorPuerto(String? puerto) {
    _olvidarVolver();
    final destino = puerto ?? FiltrosDeLaLista.sinDestino;
    ref.read(selectedCarrierProvider.notifier).clear();
    ref.read(selectedSpecialCargoProvider.notifier).clear();
    ref.read(selectedDischargePortProvider.notifier).select(destino);
    _scrollDeLaLista.recordado = 0;
    if (_scrollDeLaLista.hasClients) _scrollDeLaLista.jumpTo(0);
    ref.read(destinoDelViajeProvider.notifier).ir(DestinoDelViaje.lista);
    _destinoDeEstadisticas = destino;
    final registro = ref.read(cerrablesDeAtrasProvider.notifier);
    _registroDeVolver = registro;
    registro.anotar(_volverAEstadisticas);
    // D9 (10.149): con el título («Contenedores (25), destino PAMIT», con
    // «Quitar filtros») arriba y las tarjetas debajo, no con el resumen del
    // viaje. La Lista se dispone en el cuadro siguiente: ahí se lleva el
    // título arriba. Por el riel o la barra, la Lista recuerda dónde estaba.
    // O-120-4: hasta ese salto, la Lista no se pinta.
    setState(() => _listaSinSaltar = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final titulo = _tituloDeLaLista.currentContext;
      if (titulo != null) Scrollable.ensureVisible(titulo, alignment: 0);
      setState(() => _listaSinSaltar = false);
    });
  }

  void _alVolverAEstadisticas() {
    _olvidarVolver();
    ref.read(destinoDelViajeProvider.notifier).ir(DestinoDelViaje.estadisticas);
  }

  void _olvidarVolver() {
    _registroDeVolver?.olvidar(_volverAEstadisticas);
    _registroDeVolver = null;
    _destinoDeEstadisticas = null;
  }

  void _abrirFlotante(_PorQueFlota por) {
    _abrirPorElMouse?.cancel();
    _cerrarPorElMouse?.cancel();
    if (_flota == null) {
      final registro = ref.read(cerrablesDeAtrasProvider.notifier);
      _registro = registro;
      registro.anotar(_cerrarAlVolver);
    }
    // Lo abierto a propósito no se va por el mouse.
    if (_flota == null || por != _PorQueFlota.mouse) setState(() => _flota = por);
  }

  void _cerrarFlotante() {
    _abrirPorElMouse?.cancel();
    _cerrarPorElMouse?.cancel();
    if (_flota == null) return;
    final conCelda = _flota == _PorQueFlota.celda;
    _registro?.olvidar(_cerrarAlVolver);
    _registro = null;
    setState(() => _flota = null);
    // Abierto por una celda, se cierra con su detalle (P5).
    if (conCelda) ref.read(celdaSeleccionadaProvider.notifier).limpiar();
  }

  void _entraElMouseAlBorde(PointerEnterEvent evento) {
    if (evento.kind != PointerDeviceKind.mouse) return;
    _cerrarPorElMouse?.cancel();
    if (_flota != null) return;
    _abrirPorElMouse?.cancel();
    _abrirPorElMouse =
        Timer(esperaDelBorde, () => _abrirFlotante(_PorQueFlota.mouse));
  }

  void _saleElMouse(PointerExitEvent _) {
    _abrirPorElMouse?.cancel();
    if (_flota != _PorQueFlota.mouse) return;
    _cerrarPorElMouse?.cancel();
    _cerrarPorElMouse = Timer(esperaAlSalir, _cerrarFlotante);
  }

  void _entraElMouseAlPanel(PointerEnterEvent _) => _cerrarPorElMouse?.cancel();

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(voyageUiStateProvider);
    final voyage = switch (ui) {
      Previo(:final voyage) => voyage,
      Publicado(:final voyage) => voyage,
      _ => null,
    };
    final preview = ui is Previo;

    final parametersButton = IconButton(
      key: const ValueKey('edit-geometry'),
      icon: const Icon(Icons.straighten),
      tooltip: 'Parámetros',
      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ParametersPage(
          onVesselParameters:
              voyage != null ? () => _askForGeometry(context) : null,
        ),
      )),
    );

    if (voyage == null) {
      return Scaffold(
        appBar: AppBar(
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('BayStream', maxLines: 2),
          ),
          centerTitle: true,
        // El inicio solo lleva Parámetros y Nube (DESIGN.md 9.1): la
        // carga, los recientes y los perfiles están en el cuerpo.
        actions: [parametersButton, const SyncAppBarButton()],
      ),
      // T-149 (D6): también en el inicio, la cuenta puede desactivarse con la
      // sesión abierta. El cuerpo sigue ocupando lo mismo que antes.
      body: Stack(
        fit: StackFit.expand,
        children: [
          switch (ui) {
            Leyendo(:final fileName) => _Leyendo(fileName: fileName),
            Fallo(:final mensaje) => _Fallo(
                mensaje: mensaje,
                onRetry: () => _loadBaplieFile(context),
              ),
            _ => InicioView(
                onPickFile: () => _loadBaplieFile(context),
                onOpenRecent: (recent) => _openRecent(context, recent),
              ),
          },
          const Positioned(top: 0, left: 0, child: AvisoDeLaDesactivacion()),
        ],
      ),
    );
    }

    final destino = ref.watch(destinoDelViajeProvider);
    // T-120: Atrás vuelve a Estadísticas solo mientras se sigue en la Lista
    // con el filtro que ella puso.
    ref.listen<DestinoDelViaje>(destinoDelViajeProvider, (_, ahora) {
      if (ahora != DestinoDelViaje.lista) _olvidarVolver();
    });
    ref.listen<FiltrosDeLaLista>(filtrosDeLaListaProvider, (_, ahora) {
      final puesto = _destinoDeEstadisticas;
      if (puesto == null) return;
      if (ahora.destino != puesto ||
          ahora.naviera != null ||
          ahora.cargas.isNotEmpty) {
        _olvidarVolver();
      }
    });
    final destinos = <DestinoDelViaje>[
      DestinoDelViaje.plano,
      DestinoDelViaje.lista,
      if (voyage.portOfCall != null) DestinoDelViaje.avance,
      DestinoDelViaje.estadisticas,
      DestinoDelViaje.mas,
    ];
    final alertas = ref.watch(cuentaDeAlertasProvider);
    final critica = ref.watch(alertaCriticaProvider);
    final medidas = BsMedidas.de(context);
    final ancho = MediaQuery.sizeOf(context).width;
    final conRiel = ancho >= AnchosDeNavegacion.riel;
    final conPanel = ancho >= AnchosDeNavegacion.panel;
    // Lo que la oficina recuerda en este equipo (14.4); el teléfono no lo lee.
    final preferencias = conRiel
        ? ref.watch(preferenciasDeLaOficinaProvider).value ??
            const PreferenciasDeLaOficina()
        : const PreferenciasDeLaOficina();
    final panelFijo = conRiel && conPanel && preferencias.panelVisible;
    final conBorde = conRiel && !panelFijo && preferencias.panelAlPasarElMouse;
    // Lo que la oficina tiene a la derecha de la columna central, para que
    // los avisos no salgan de ella (14.5).
    final derechaDeLaColumna = panelFijo
        ? medidas.anchoPanelLateral + 1
        : conBorde
            ? _BordeDelPanel.ancho
            : 0.0;
    final enOperacion = ui is Publicado && voyage.portOfCall != null;
    // Qué modos ofrece la escala: Descarga solo en un plano de llegada
    // (T-75), Carga siempre que haya escala.
    final modos = <BsModoDeOperacion>{
      if (offersDischarge(voyage)) BsModoDeOperacion.descarga,
      BsModoDeOperacion.carga,
    };
    final mode = ref.watch(bayPlanModeProvider);
    final modoDeOperacion = switch (mode) {
      BayPlanMode.discharge => BsModoDeOperacion.descarga,
      BayPlanMode.loading => BsModoDeOperacion.carga,
      _ => null,
    };
    void elegirModo(BsModoDeOperacion modo) =>
        ref.read(bayPlanModeProvider.notifier).elegir(
            modo == BsModoDeOperacion.descarga
                ? BayPlanMode.discharge
                : BayPlanMode.loading);
    void irA(DestinoDelViaje d) {
      if (d == DestinoDelViaje.mas) {
        _abrirMas(voyage, preview: preview, conRiel: conRiel, alertas: alertas);
        return;
      }
      ref.read(destinoDelViajeProvider.notifier).ir(d);
    }

    final buscar = IconButton(
      key: const ValueKey('buscar-contenedor'),
      icon: const Icon(Icons.search),
      tooltip: 'Buscar contenedor',
      onPressed: () => _openSearch(context, voyage),
    );

    final contenido = Column(
      children: [
        const RelojDelNaranja(),
        // T-127: si la oficina cambia el listado de la operación publicada,
        // el muelle lo recibe solo, avisa y vuelve a derivar el plano.
        const AvisoDelListado(),
        // T-130: y si agrega el plano de llegada o el plan de carga que
        // faltaba, el muelle lo recibe solo, avisa y ofrece abrirlo.
        const AvisoDelPlan(),
        // T-143 (O-139-1): y si la oficina cierra la operación, el muelle se
        // entera sin registrar nada, y lo dice una vez.
        const AvisoDelCierre(),
        // T-149 (D6): y si desactivan esta cuenta con la sesión abierta, se
        // dice una vez; la sincronización ya se pausó sola.
        const AvisoDeLaDesactivacion(),
        // Sin panel lateral a la vista, el movimiento se anuncia igual al
        // lector de pantalla (13.3, punto 5; 10.21, H3): solo el anuncio.
        if (!panelFijo && _flota == null) AnuncioDelMovimiento(voyage: voyage),
        if (ui is Previo) ...[
          BsBanda(
            key: const ValueKey('preview-banner'),
            texto: ui.texto,
            icono: Icons.info_outline,
            accion: 'Confirmar',
            onAccion: () => _confirmPreview(context),
          ),
          const _SinEvaluar(),
        ],
        Expanded(
          child: switch (destino) {
            DestinoDelViaje.plano ||
            DestinoDelViaje.mas =>
              BayPlanView(voyage: voyage),
            DestinoDelViaje.lista => _buildContainersListTab(context, voyage),
            DestinoDelViaje.avance => voyage.portOfCall == null
                ? BayPlanView(voyage: voyage)
                : OperationProgressBody(
                    voyage: voyage, onCelda: (cell) => _irACelda(cell)),
            DestinoDelViaje.estadisticas => VoyageStatsView(
                voyage: voyage,
                onBaySelected: _openBayPlan,
                // T-125 (10.68): lo que va a bordo, como la Lista.
                vaciosAsignados: ref.watch(assignedEmptiesProvider),
                // T-120 (10.46): un puerto abre la Lista filtrada.
                onPuerto: _irALaListaPorPuerto,
              ),
          },
        ),
      ],
    );

    // Atrás en Android (`DESIGN.md` 8): cierra primero lo abierto; en la raíz
    // pregunta con un previo y, publicado, vuelve al inicio con dos toques.
    // Los avisos de la página flotan por encima del pie del plano (la barra
    // de la operación o la leyenda), no sobre sus controles (10.29, H2); en
    // la oficina viven en la franja de cifras y no salen de la columna
    // central (14.5).
    Widget conAtras(Widget child) => AtrasDelViaje(
          previo: preview,
          conPanel: conRiel,
          onDescartarPrevio: () => _discardPreviewIfAny(context),
          onVolverAlInicio: () => _clear(context, preview: false),
          child: AvisosSobreElPie(
              conPlano: destino == DestinoDelViaje.plano,
              oficina: conRiel,
              derechaDeLaColumna: derechaDeLaColumna,
              child: child),
        );

    if (!conRiel) {
      // El teléfono: la barra inferior y, operando en el muelle, la banda de
      // la marca con Descarga / Carga en vez de la barra superior (13.8).
      final bandaDelMuelle = medidas.esMuelle && enOperacion;
      return conAtras(Scaffold(
        appBar: bandaDelMuelle
            ? null
            : AppBar(
                title: _TituloDelViaje(voyage: voyage),
                actions: [buscar, const SyncAppBarButton()],
              ),
        body: PanelLateralDisponible(
          disponible: false,
          child: Column(
            children: [
              if (bandaDelMuelle)
                _BandaDelMuelle(
                  voyage: voyage,
                  modo: modoDeOperacion,
                  modos: modos,
                  onModo: elegirModo,
                  acciones: [buscar],
                ),
              Expanded(child: contenido),
            ],
          ),
        ),
        bottomNavigationBar: BarraDelViaje(
          destinos: destinos,
          activo: destino,
          onDestino: irA,
          alertas: alertas,
          alertaCritica: critica,
        ),
      ));
    }

    // La oficina: el riel con la marca, la cabecera y el panel lateral, fijo
    // u oculto; oculto, sale flotante por el borde, por el botón o con el
    // detalle de una celda (`DESIGN.md` 14.3).
    _panelFijo = panelFijo;
    if (panelFijo && _flota != null) {
      // El panel quedó fijo: el flotante sobra.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _cerrarFlotante();
      });
    }
    ref.listen<ContainerUnit?>(celdaSeleccionadaProvider, (antes, ahora) {
      if (ahora != null && !_panelFijo) _abrirFlotante(_PorQueFlota.celda);
    });
    final conPlano =
        destino == DestinoDelViaje.plano || destino == DestinoDelViaje.mas;
    final franja = conPlano ? ref.watch(franjaDelPlanoProvider) ?? 0.0 : 0.0;
    final botonDelPanel = TapRegion(
      groupId: _PanelFlotante.grupo,
      child: IconButton(
        key: const ValueKey('boton-del-panel'),
        tooltip: panelFijo
            ? 'Ocultar el panel lateral'
            : _flota != null
                ? 'Cerrar el panel lateral'
                : 'Mostrar el panel lateral',
        icon: Icon(panelFijo || _flota != null
            ? Icons.view_sidebar
            : Icons.view_sidebar_outlined),
        onPressed: () {
          if (!panelFijo && _flota != null) {
            // Con el flotante abierto el botón dice «Cerrar el panel
            // lateral» y hace eso: el panel sigue oculto y la preferencia
            // no cambia (10.42, H1). Para fijarlo está «Fijar».
            _cerrarFlotante();
          } else if (conPanel) {
            ref
                .read(preferenciasDeLaOficinaProvider.notifier)
                .mostrarPanel(!panelFijo);
            if (_flota != null) _cerrarFlotante();
          } else {
            _abrirFlotante(_PorQueFlota.boton);
          }
        },
      ),
    );
    final columna = Column(
      children: [
        _CabeceraDeOficina(
          voyage: voyage,
          publicado: ui is Publicado,
          selector: conPlano
              ? (BsFormaDelSelector forma) =>
                  SelectorDelModo(voyage: voyage, forma: forma)
              : null,
          buscar: buscar,
          botonDelPanel: botonDelPanel,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, restricciones) => Stack(
              children: [
                Positioned.fill(child: contenido),
                if (_flota != null && !panelFijo)
                  Positioned(
                    top: 0,
                    right: 0,
                    bottom: franja,
                    width: math.min(medidas.anchoPanelLateral,
                        math.max(0.0, restricciones.maxWidth - 48)),
                    child: MouseRegion(
                      onEnter: _entraElMouseAlPanel,
                      onExit: _saleElMouse,
                      child: _PanelFlotante(
                        // Abierto a propósito, toma el foco: Esc lo cierra.
                        // Por el paso del mouse, no se lo quita a nadie.
                        conFoco: _flota != _PorQueFlota.mouse,
                        puedeFijarse: conPanel,
                        onFijar: () {
                          ref
                              .read(preferenciasDeLaOficinaProvider.notifier)
                              .mostrarPanel(true);
                          _cerrarFlotante();
                        },
                        onCerrar: _cerrarFlotante,
                        onTocarFuera: () {
                          // Con un diálogo o una hoja encima, el toque es de
                          // ellos, no un clic fuera del panel.
                          if (ModalRoute.isCurrentOf(context) != true) return;
                          if (_flota != _PorQueFlota.mouse) _cerrarFlotante();
                        },
                        child: _PanelLateral(
                            voyage: voyage,
                            enOperacion: enOperacion,
                            conCelda: conPlano),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    return conAtras(Scaffold(
      body: PanelLateralDisponible(
        disponible: true,
        child: Row(
          children: [
            RielDelViaje(
              destinos: destinos,
              activo: destino,
              onDestino: irA,
              alertas: alertas,
              alertaCritica: critica,
              onAlertas: conPanel ? () => _openAlerts(voyage) : null,
              onVolverAlInicio: AtrasDelViaje.porOmision
                  ? null
                  : () => _clear(context, preview: preview),
              pie: [const SyncAppBarButton(), parametersButton],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: MideLosLados(child: columna)),
            if (panelFijo) ...[
              const VerticalDivider(width: 1),
              SizedBox(
                width: medidas.anchoPanelLateral,
                child: _PanelLateral(
                    voyage: voyage,
                    enOperacion: enOperacion,
                    conCelda: conPlano),
              ),
            ] else if (conBorde)
              _BordeDelPanel(
                onEntrar: _entraElMouseAlBorde,
                onSalir: _saleElMouse,
                onTocar: () => _abrirFlotante(_PorQueFlota.boton),
              ),
          ],
        ),
      ),
    ));
  }

  /// «Más» (`DESIGN.md` 8): la hoja con las alertas primero y, después, lo
  /// que antes eran las acciones de la barra. Nube y Parámetros solo aquí
  /// cuando no hay riel que los lleve al pie.
  Future<void> _abrirMas(VesselVoyage voyage,
      {required bool preview,
      required bool conRiel,
      required int alertas}) async {
    final loadedAtCall = voyage.portOfCall == null
        ? 0
        : voyage.cargoCountsFor(voyage.portOfCall).loaded +
            voyage.reservedCountsFor(voyage.portOfCall).loaded;
    final entradas = <_EntradaDeMas>[
      _EntradaDeMas(
        clave: 'mas-alertas',
        icono: Icons.fact_check,
        titulo: 'Alertas de estiba',
        cuenta: alertas,
        onTap: () => _openAlerts(voyage),
      ),
      if (voyage.portOfCall != null)
        _EntradaDeMas(
          clave: 'mas-tapas',
          icono: BsIconos.tapaEscotilla,
          titulo: 'Tapas en la operación',
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => HatchOperationPage(voyage: voyage))),
        ),
      if (voyage.geometry != null &&
          DischargeSequence.dischargePorts(voyage).isNotEmpty)
        _EntradaDeMas(
          clave: 'mas-orden',
          icono: Icons.low_priority,
          titulo: 'Orden de descarga',
          onTap: () => _openDischargeSequence(voyage),
        ),
      if (loadedAtCall > 0)
        _EntradaDeMas(
          clave: 'mas-listado',
          icono: BsIconos.listadoAgencia,
          titulo: 'Listado de la agencia',
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const ExportListImportPage())),
        ),
      _EntradaDeMas(
        clave: 'mas-comparar',
        icono: BsIconos.compararBaplie,
        titulo: 'Comparar con otro BAPLIE…',
        onTap: () => compareWithAnotherBaplie(context, ref, voyage),
      ),
      // Único punto de exportación para PDF, CSV y JSON. En previo, exportar
      // cuenta como operar: la entrada dice que falta confirmar (10.4).
      if (preview)
        _EntradaDeMas(
          clave: 'export-preview',
          icono: Icons.download,
          titulo: 'Exportar viaje',
          subtitulo: 'Primero confirma el perfil y la escala',
          onTap: () => _avisar(context, exportarSinConfirmar),
        )
      else
        for (final format in VoyageExportFormat.values)
          _EntradaDeMas(
            clave: 'export-${format.name}',
            icono: switch (format) {
              VoyageExportFormat.pdf => Icons.picture_as_pdf,
              VoyageExportFormat.csv => Icons.table_view,
              VoyageExportFormat.json => Icons.data_object,
            },
            titulo: 'Exportar ${format.label}',
            onTap: () => _exportVoyage(context, voyage, format),
          ),
      if (!conRiel) ...[
        _EntradaDeMas(
          clave: 'mas-nube',
          icono: Icons.cloud,
          titulo: 'Nube y cuenta',
          onTap: () => openCloudPage(context),
        ),
        _EntradaDeMas(
          clave: 'edit-geometry',
          icono: Icons.straighten,
          titulo: 'Parámetros',
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ParametersPage(
                  onVesselParameters: () => _askForGeometry(context)))),
        ),
      ],
      _EntradaDeMas(
        clave: 'mas-cargar',
        icono: BsIconos.baplie,
        titulo: 'Cargar archivo BAPLIE',
        onTap: () => _loadBaplieFile(context),
      ),
      _EntradaDeMas(
        clave: 'recent-voyages',
        icono: Icons.history,
        titulo: 'Viajes recientes',
        onTap: () => _openRecentVoyages(context),
      ),
      _EntradaDeMas(
        clave: 'saved-profiles',
        icono: BsIconos.buque,
        titulo: 'Perfiles guardados',
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const VesselProfilesPage())),
      ),
      _EntradaDeMas(
        clave: 'mas-cerrar',
        icono: Icons.close,
        titulo: 'Volver al inicio',
        subtitulo: preview
            ? 'Descarta el previo sin guardar nada'
            : 'Sigue en Recientes; no se borra nada.',
        onTap: () => _clear(context, preview: preview),
      ),
    ];
    final elegida = await showModalBottomSheet<_EntradaDeMas>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _HojaMas(entradas: entradas),
    );
    if (!mounted || elegida == null) return;
    elegida.onTap();
  }

  /// Desde «Avance», una celda en conflicto lleva al plano, con su modo y su
  /// bahía (T-78).
  void _irACelda(OperationCellLink cell) {
    final bay = IsoCoordinateParser.parse(cell.position).bay;
    ref.read(bayPlanModeProvider.notifier).elegir(
        cell.role == PlanRole.discharge
            ? BayPlanMode.discharge
            : BayPlanMode.loading);
    ref.read(selectedBayProvider.notifier).select(bay);
    ref.read(highlightedContainerProvider.notifier).highlight(
        cell.role == PlanRole.discharge && cell.key.startsWith('C:')
            ? cell.key.substring(2)
            : cell.displayKey);
    ref.read(selectedTypeFilterProvider.notifier).clear();
    ref.read(destinoDelViajeProvider.notifier).ir(DestinoDelViaje.plano);
  }

  void _openDischargeSequence(VesselVoyage voyage) {
    final profile = ref.read(voyageNotifierProvider.notifier).currentProfile;
    final covers =
        profile?.key == (voyage.vesselProfileKey ?? voyage.vessel.profileKey)
            ? profile!.hatchCovers
            : const <int, HatchCoverDeclaration>{};
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            DischargeSequencePage(voyage: voyage, hatchCovers: covers)));
  }

  /// Un aviso corto, con el mismo texto en todas partes. El aire lo pone la
  /// página ([AvisosSobreElPie]): con plano, por encima de su pie y sin pasar
  /// del borde de arriba de la franja ([avisoDelViaje]).
  void _avisar(BuildContext context, String texto, {String? corto}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(avisoDelViaje(texto: texto, corto: corto));
  }

  /// Abre el buscador de contenedores
  void _openSearch(BuildContext context, VesselVoyage voyage) {
    // Limpiar resaltado anterior
    ref.read(highlightedContainerProvider.notifier).clear();

    showSearch<ContainerUnit?>(
      context: context,
      delegate: ContainerSearchDelegate(
        // T-122 (H6): también los vacíos asignados a una reserva.
        containers: ref.read(aboardContainersProvider),
        ref: ref,
        // T-120, corrección 1: con la letra grande en el teléfono, la ayuda
        // corta, para que nada se corte.
        ayuda: ContainerSearchDelegate.ayudaPara(context),
        onIrAlPlano: () => ref
            .read(destinoDelViajeProvider.notifier)
            .ir(DestinoDelViaje.plano),
      ),
    );
  }

  /// Selecciona una bahía desde el perfil y abre su rejilla en el Plano.
  void _openBayPlan(int bayNumber) {
    ref.read(highlightedContainerProvider.notifier).clear();
    ref.read(selectedBayProvider.notifier).select(bayNumber);
    ref.read(destinoDelViajeProvider.notifier).ir(DestinoDelViaje.plano);
  }

  Future<void> _openAlerts(VesselVoyage voyage) async {
    final position = await Navigator.of(context).push<IsoCoordinate>(
      MaterialPageRoute(builder: (_) => const StowageAlertsPage()),
    );
    if (!mounted || position == null) return;
    ref.read(selectedCarrierProvider.notifier).clear();
    ref.read(selectedDischargePortProvider.notifier).clear();
    ref.read(selectedSpecialCargoProvider.notifier).clear();
    ref.read(selectedTypeFilterProvider.notifier).clear();
    _openBayPlan(position.bay);
    final matches =
        voyage.containers.where((c) => c.stowagePosition == position);
    if (matches.isNotEmpty) {
      ref
          .read(highlightedContainerProvider.notifier)
          .highlight(matches.first.containerId);
    }
  }

  /// Exporta el viaje desde el punto de entrada compartido por todos los formatos.
  Future<void> _exportVoyage(
    BuildContext context,
    VesselVoyage voyage,
    VoyageExportFormat format,
  ) async {
    try {
      Uint8List? pdfBytes;
      if (format == VoyageExportFormat.pdf) {
        ScaffoldMessenger.of(context).showSnackBar(avisoDelViaje(
          texto: 'Generando reporte PDF...',
          duracion: const Duration(minutes: 2),
        ));
        // Deja que el aviso se dibuje antes de generar el PDF.
        await WidgetsBinding.instance.endOfFrame;
        pdfBytes = await ref.read(pdfReportServiceProvider).generate(
          voyage,
          geometry: voyage.geometry!,
        );
      }

      final path = await ref.read(exportServiceProvider).saveVoyage(
        voyage,
        format,
        pdfBytes: pdfBytes,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      if (path == null && !kIsWeb) return;

      _avisar(context, 'Exportación ${format.label} completada');
    } catch (error, stack) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(avisoDelViaje(
        texto: vesselErrorMessage(error, stack, 'exportar ${format.label}'),
        corto: 'No se pudo exportar ${format.label}.',
        fondo: Theme.of(context).colorScheme.error,
      ));
    }
  }

  /// Pregunta antes de perder un previo (DESIGN.md 7.2, punto 5). Devuelve
  /// `true` si se descartó o si no había previo.
  Future<bool> _discardPreviewIfAny(BuildContext context) async {
    final notifier = ref.read(voyageNotifierProvider.notifier);
    if (!notifier.isPreview) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Descartar el plano sin confirmar?'),
        content: const Text(
            'No se guardó nada. Podrás volver a abrir el archivo cuando quieras.'),
        actions: [
          TextButton(
              key: const ValueKey('preview-keep'),
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Seguir mirando')),
          FilledButton(
              key: const ValueKey('preview-discard'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Descartar')),
        ],
      ),
    );
    if (discard != true) return false;
    notifier.discardPreview();
    ref.read(highlightedContainerProvider.notifier).clear();
    ref.read(selectedBayProvider.notifier).clear();
    return true;
  }

  /// «Volver al inicio»: con un previo pregunta; publicado, limpia como siempre.
  Future<void> _clear(BuildContext context, {required bool preview}) async {
    if (preview) {
      await _discardPreviewIfAny(context);
      return;
    }
    ref.read(voyageNotifierProvider.notifier).clearVoyage();
    ref.read(highlightedContainerProvider.notifier).clear();
    ref.read(selectedBayProvider.notifier).clear();
  }

  /// «Viajes recientes» desde la barra; un previo se descarta antes.
  Future<void> _openRecentVoyages(BuildContext context) async {
    if (!await _discardPreviewIfAny(context)) return;
    if (!context.mounted) return;
    final loadFile = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const RecentVoyagesPage()));
    if (context.mounted && loadFile == true) {
      await _loadBaplieFile(context);
    }
  }

  /// Reabre un viaje guardado desde el inicio, sin parser ni archivo.
  Future<void> _openRecent(BuildContext context, VesselVoyage recent) async {
    final notifier = ref.read(voyageNotifierProvider.notifier);
    final error = await notifier.openRecentVoyage(recent.id);
    if (!context.mounted) return;
    if (error != null) {
      _avisar(context, error, corto: 'No se pudo abrir el viaje.');
      return;
    }
    final kept = notifier.reopenKeptParameters;
    if (kept.isNotEmpty) {
      // T-61: el perfil vigente no se aplica si oculta carga; se dice cuál.
      ScaffoldMessenger.of(context).showSnackBar(avisoDelParametroConservado(
          kept.map((p) => p.label)));
    }
  }

  /// Carga un archivo BAPLIE usando el VoyageNotifier
  ///
  /// El plano abre en previo con el perfil propuesto o el guardado; la banda
  /// guía la confirmación. Solo con perfil guardado que cubre la carga y la
  /// escala de siempre abre publicado (DESIGN.md 7.2).
  Future<void> _loadBaplieFile(BuildContext context) async {
    if (!await _discardPreviewIfAny(context)) return;
    if (!context.mounted) return;
    final notifier = ref.read(voyageNotifierProvider.notifier);
    final result = await notifier.loadVesselFromFile();

    if (!context.mounted) return;

    // No mostrar nada si el usuario canceló el selector de archivos
    if (result.isCancelled) return;

    // En previo (también con homónimos) la banda dice qué falta.
    if (result.preview || result.needsIdentity) return;

    // T-147, entrega 3 (O-147-12; 10.176, D3): rechazo por operación cerrada
    // en diálogo legible diferenciado por rol, sin límite de tiempo.
    if (!result.success && result.closedOperation) {
      await _mostrarDialogoOperacionCerrada(context);
      return;
    }

    // Mostrar SnackBar según el resultado
    ScaffoldMessenger.of(context).showSnackBar(result.success
        ? avisoDelViaje(
            texto: 'Archivo "${result.fileName}" cargado correctamente',
            corto: 'Archivo cargado.')
        : avisoDelViaje(
            texto: result.errorMessage ??
                unexpectedErrorMessage('cargar el archivo'),
            corto: 'No se pudo cargar el archivo.',
            fondo: Theme.of(context).colorScheme.error,
          ));
  }

  Future<void> _mostrarDialogoOperacionCerrada(BuildContext context) async {
    final role = ref.read(operatorProvider).value?.role;
    await mostrarDialogoOperacionCerrada(
      context,
      enElMuelle: role == OperatorRole.dock,
      onIrANube: () => openCloudPage(context),
    );
  }

  /// «Confirmar» en la banda del previo: identidad si hay homónimos, plantilla
  /// si el buque es nuevo y los parámetros del buque. Cancelar en cualquier
  /// paso deja el previo como estaba: se sigue mirando, sin operar.
  Future<void> _confirmPreview(BuildContext context) async {
    final notifier = ref.read(voyageNotifierProvider.notifier);
    final fileName = notifier.loadedFileName;
    if (notifier.identityCandidates.isNotEmpty) {
      final candidates = notifier.identityCandidates;
      final selection = await showDialog<int>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirma la identidad del buque'),
          content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                      'Hay perfiles con el mismo nombre. El nombre por sí solo '
                      'no identifica al buque. Selecciona uno solo si corresponde.'),
                  for (var i = 0; i < candidates.length; i++)
                    ListTile(
                      title: Text(candidates[i].vesselName),
                      subtitle: Text(candidates[i].key),
                      onTap: () => Navigator.pop(context, i),
                    ),
                ],
              ))),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            TextButton(
                onPressed: () => Navigator.pop(context, -1),
                child: const Text('Es otro buque')),
          ],
        ),
      );
      if (!context.mounted || selection == null) return;
      final result = await notifier
          .resolveIdentity(selection < 0 ? null : candidates[selection]);
      if (!context.mounted) return;
      // T-150 (T147-E3-03): igual que al abrir el archivo. Una escala cerrada
      // se dice con el diálogo legible por rol, no con un aviso de 10 s.
      if (!result.success && result.closedOperation) {
        await _mostrarDialogoOperacionCerrada(context);
        return;
      }
      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(avisoDelViaje(
          texto: result.errorMessage ??
              unexpectedErrorMessage('aplicar el perfil del buque'),
          corto: 'No se aplicó el perfil del buque.',
          fondo: Theme.of(context).colorScheme.error,
        ));
        return;
      }
      if (!result.needsGeometry) {
        // El homónimo elegido cubre la carga y la escala es la de siempre.
        _avisar(context, 'Archivo "$fileName" cargado correctamente',
            corto: 'Archivo cargado.');
        return;
      }
    }
    if (notifier.canChooseTemplate && !await _chooseTemplate(context)) return;
    if (!context.mounted) return;
    await _askForGeometry(context, fileName: fileName);
  }

  Future<bool> _chooseTemplate(BuildContext context) async {
    final notifier = ref.read(voyageNotifierProvider.notifier);
    try {
      final profiles = await ref.read(savedVesselProfilesProvider.future);
      if (!context.mounted) return false;
      if (profiles.isEmpty) return true;
      final selection = await showDialog<int>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Perfil del buque nuevo'),
          content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                      'Elige un punto de partida. Revisarás sus parámetros antes de guardar.'),
                  ListTile(
                      key: const ValueKey('profile-from-file'),
                      title: const Text('Proponer desde el archivo'),
                      onTap: () => Navigator.pop(context, -1)),
                  for (var i = 0; i < profiles.length; i++)
                    ListTile(
                        key: ValueKey('profile-template-${profiles[i].key}'),
                        title: Text('Plantilla: ${profiles[i].vesselName}'),
                        subtitle: Text(profiles[i].key),
                        onTap: () => Navigator.pop(context, i)),
                ],
              ))),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'))
          ],
        ),
      );
      if (!context.mounted) return false;
      // Cancelar deja el previo como estaba.
      if (selection == null) return false;
      if (selection >= 0) notifier.useTemplate(profiles[selection]);
      return true;
    } catch (error, stack) {
      if (context.mounted) {
        _avisar(context,
            vesselErrorMessage(error, stack, 'aplicar la plantilla del buque'),
            corto: 'No se aplicó la plantilla del buque.');
      }
      return false;
    }
  }

  /// Abre la pantalla de parámetros del buque con la propuesta deducida.
  ///
  /// Cancelar deja el previo como estaba: nada publicado, el plano a la
  /// vista. Confirmar publica y se queda en el Plano (10.2 a).
  Future<void> _askForGeometry(
    BuildContext context, {
    String? fileName,
  }) async {
    final notifier = ref.read(voyageNotifierProvider.notifier);
    final target = notifier.pendingVoyage ?? notifier.publishedVoyage;
    if (target == null) return;

    final isEditing = notifier.pendingVoyage == null;
    // T-135: «Parámetros» llega sin el nombre; con un previo, es el del
    // archivo que se está mirando.
    final archivo = isEditing ? fileName : fileName ?? notifier.loadedFileName;
    var profile = notifier.currentProfile ?? VesselProfile.proposeFrom(target);
    final proposal =
        VesselProfile.proposeFrom(target, parameters: profile.geometry)
            .geometry;
    var initial =
        isEditing || profile.origin != VesselProfileOrigin.proposedFromFile
            ? profile.geometry
            : null;
    final outside = notifier.outsideProfilePositions;
    if (outside.isNotEmpty) {
      final expand = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('La carga excede el perfil guardado'),
          content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                  child: Text(
                '${outside.length} posiciones fuera del perfil:\n${outside.join(', ')}\n\n'
                'Puedes revisar una ampliación. Solo se guardará al confirmar.',
              ))),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Revisar ampliación')),
          ],
        ),
      );
      if (!context.mounted) return;
      if (expand != true) return;
      // Solo un borrador después de aceptar revisar; no se modifica el perfil.
      final saved = profile.geometry;
      initial = saved.copyWith(
        portRows: saved.portRows > proposal.portRows
            ? saved.portRows
            : proposal.portRows,
        starboardRows: saved.starboardRows > proposal.starboardRows
            ? saved.starboardRows
            : proposal.starboardRows,
        holdTiers: {...saved.holdTiers, ...proposal.holdTiers}.toList()..sort(),
        deckTiers: {...saved.deckTiers, ...proposal.deckTiers}.toList()..sort(),
      );
    }
    while (context.mounted) {
      final result = await Navigator.of(context).push<VesselCallParameters>(
        MaterialPageRoute(
          builder: (_) => VesselGeometryPage(
            proposal: proposal,
            positions: target.stowagePositions.toList(),
            loadingPorts: target.loadingPortCounts,
            voyage: target,
            lastConfirmedPortOfCall: notifier.lastConfirmedPortOfCall,
            declaredPort: target.portOfOrigin,
            initialPortOfCall: target.portOfCall,
            initial: initial,
            profile: profile,
            fileName: archivo,
            proposedReeferSocketCount: profile.reeferSlotsOrigin ==
                    VesselProfileOrigin.proposedFromFile
                ? profile.reeferSlots.length
                : null,
          ),
        ),
      );

      if (!context.mounted) return;

      // Cancelar deja el árbol como estaba: nada publicado, el previo a la vista.
      if (result == null) return;

      OperationSourceKind? sourceKind;
      if (!isEditing &&
          result.portOfCall != null &&
          OperationSources.baplieKind(target, result.portOfCall!) == null) {
        final counts = target.cargoCountsFor(result.portOfCall);
        final slots = target.reservedCountsFor(result.portOfCall);
        sourceKind = await showDialog<OperationSourceKind>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Tipo de BAPLIE'),
            content: Text('En ${result.portOfCall} hay '
                '${counts.loaded + slots.loaded} cargas y '
                '${counts.discharged + slots.discharged} descargas. '
                'Indica qué plano representa este archivo.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar')),
              TextButton(
                  onPressed: () =>
                      Navigator.pop(context, OperationSourceKind.arrivalBaplie),
                  child: const Text('Llegada')),
              FilledButton(
                  onPressed: () =>
                      Navigator.pop(context, OperationSourceKind.loadingBaplie),
                  child: const Text('Carga')),
            ],
          ),
        );
        if (!context.mounted) return;
        if (sourceKind == null) return;
      }
      // T-130 (10.90): si la escala ya tiene una operación publicada de este
      // buque, aquí o en la nube, la oficina confirma en un diálogo que el
      // plan se agrega; si está solo en la nube, ya la tiene con otro texto o
      // hay varias abiertas, se dice y el plano sigue en previo.
      Operation? attachTo;
      OperationSyncRepository? attachSync;
      final port = result.portOfCall;
      final kind = port == null
          ? null
          : OperationSources.baplieKind(target, port) ?? sourceKind;
      if (!isEditing &&
          port != null &&
          kind != null &&
          kind != OperationSourceKind.exportList) {
        final lookup = await notifier.lookupForPlan(port, kind);
        if (!context.mounted) return;
        switch (lookup) {
          case NoPublishedOperation():
            break;
          case PlanAlreadyThere(sameContent: true):
            break;
          case final AttachablePlan attachable:
            final confirmed = await confirmarAgregarPlan(context,
                plan: target,
                port: port,
                kind: kind,
                lookup: attachable,
                fileName: fileName ?? notifier.loadedFileName);
            if (!context.mounted || !confirmed) return;
            attachTo = attachable.operation;
            attachSync = await ref.read(operationSyncProvider.future);
            if (!context.mounted) return;
          default:
            ScaffoldMessenger.of(context).showSnackBar(avisoDelViaje(
              texto: textoDeLaBusqueda(lookup,
                      vesselName: target.vessel.name, port: port, kind: kind) ??
                  '',
              corto: 'No se publicó el plano.',
              fondo: Theme.of(context).colorScheme.error,
            ));
            return;
        }
      }
      final error = await notifier.confirmGeometry(result.geometry,
          sourceKind: sourceKind,
          portOfCall: result.portOfCall,
          hatchCovers: result.hatchCovers,
          observedHoldBayNumbers: result.observedHoldBayNumbers,
          reeferSlots: result.reeferSlots,
          reeferSlotsOrigin: result.reeferSlotsOrigin,
          attachTo: attachTo,
          sync: attachSync);
      if (!context.mounted) return;
      if (error != null) {
        if (notifier.lastErrorWasClosedOperation) {
          await _mostrarDialogoOperacionCerrada(context);
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(avisoDelViaje(
          texto: error,
          corto: 'No se guardaron los parámetros.',
          fondo: Theme.of(context).colorScheme.error,
        ));
        initial = result.geometry;
        profile = profile.copyWith(
            hatchCovers: result.hatchCovers,
            observedHoldBayNumbers: result.observedHoldBayNumbers,
            reeferSlots: result.reeferSlots,
            reeferSlotsOrigin: result.reeferSlotsOrigin);
        continue;
      }

      if (!isEditing) {
        ref.read(destinoDelViajeProvider.notifier).ir(DestinoDelViaje.plano);
      }
      _avisar(
          context,
          isEditing
              ? 'Parámetros del buque actualizados'
              : attachTo != null && kind != null && port != null
                  ? textoDelPlanAgregado(
                      kind: kind, port: port, plan: target, enElMuelle: false)
                  : 'Archivo "$archivo" cargado correctamente',
          corto: isEditing
              ? null
              : attachTo != null
                  ? 'Plan agregado.'
                  : 'Archivo cargado.');
      return;
    }
  }

  /// La pestaña Lista (`DESIGN.md` 18): lo de arriba (el resumen, los
  /// botones, las reservas, los filtros y el título) y las tarjetas en una
  /// lista perezosa (T-120, P10): solo se construyen las que se ven.
  Widget _buildContainersListTab(BuildContext context, VesselVoyage voyage) {
    final filteredContainers = ref.watch(filteredContainersProvider);
    final filtros = ref.watch(filtrosDeLaListaProvider);

    final arriba = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tarjeta resumen del viaje
        VoyageSummaryCard(voyage: voyage),
        Wrap(
          children: [
            if (voyage.portOfCall != null)
              DepartureBaplieButton(voyage: voyage),
            TextButton.icon(
              icon: const Icon(Icons.fact_check),
              label: const Text('Alertas de estiba'),
              onPressed: () => _openAlerts(voyage),
            ),
            // T-96: el segundo archivo se lee sin el flujo de carga.
            TextButton.icon(
              key: const ValueKey('compare-baplie'),
              icon: const Icon(BsIconos.compararBaplie),
              label: const Text('Comparar con otro BAPLIE…'),
              onPressed: () => compareWithAnotherBaplie(context, ref, voyage),
            ),
            // T-95: el orden sugerido, con las tapas del perfil vigente.
            if (voyage.geometry != null &&
                DischargeSequence.dischargePorts(voyage).isNotEmpty)
              TextButton.icon(
                key: const ValueKey('open-discharge-sequence'),
                icon: const Icon(Icons.low_priority),
                label: const Text('Orden de descarga'),
                onPressed: () => _openDischargeSequence(voyage),
              ),
            // T-73: el listado de la agencia se cruza con lo que se carga aquí.
            if (voyage.portOfCall != null &&
                voyage.cargoCountsFor(voyage.portOfCall).loaded +
                        voyage.reservedCountsFor(voyage.portOfCall).loaded >
                    0)
              TextButton.icon(
                key: const ValueKey('open-export-list'),
                icon: const Icon(BsIconos.listadoAgencia),
                label: const Text('Listado de la agencia'),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const ExportListImportPage())),
              ),
          ],
        ),
        const SizedBox(height: 24),

        // Las reservas se consultan aparte: no se filtran ni se cuentan.
        if (voyage.reservedSlots.isNotEmpty) ...[
          ReservedSlotsListView(reservedSlots: voyage.reservedSlots),
          const SizedBox(height: 16),
        ],
        // T-120: la naviera, el destino y la carga especial, con sus cuentas
        // cruzadas.
        const FilasDeFiltros(),
        const SizedBox(height: 8),

        // El título dice qué filtra, con «Quitar filtros».
        TituloDeLaLista(key: _tituloDeLaLista),
        const SizedBox(height: 16),
      ],
    );

    final lista = CustomScrollView(
      key: const ValueKey<String>('lista-scroll'),
      controller: _scrollDeLaLista,
      semanticChildCount: filteredContainers.length,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverToBoxAdapter(child: arriba),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: ContainersSliverList(
            containers: filteredContainers,
            sinResultados: filtros.activos
                ? Padding(
                    key: const ValueKey<String>('lista-sin-resultados'),
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const Text(
                          'Ningún contenedor coincide con estos filtros',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => TituloDeLaLista.quitarFiltros(ref),
                          child: const Text('Quitar filtros'),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
    // O-120-4: dispuesta pero sin pintar hasta que salta a su título.
    return Opacity(opacity: _listaSinSaltar ? 0 : 1, child: lista);
  }
}

/// T-120 · El desplazamiento de la Lista: al volver a la pestaña empieza
/// donde se dejó ([recordado]), y no por `PageStorage`, para que al llegar
/// desde Estadísticas empiece arriba sin un cuadro en el lugar viejo.
class _DesplazamientoQueRecuerda extends ScrollController {
  _DesplazamientoQueRecuerda() : super(keepScrollOffset: false) {
    addListener(() {
      if (positions.length == 1) recordado = offset;
    });
  }

  /// Dónde se dejó la Lista.
  double recordado = 0;

  @override
  double get initialScrollOffset => recordado;
}

/// El nombre del buque y, debajo, el viaje y la escala. Con una cuenta
/// autorizada, a la derecha, el distintivo de rol (T-131, `DESIGN.md` 13.12):
/// en la barra superior del teléfono y en la cabecera de la oficina.
class _TituloDelViaje extends ConsumerWidget {
  const _TituloDelViaje({
    required this.voyage,
    this.compacto,
    this.sinDistintivo = false,
    this.cede = false,
  });

  final VesselVoyage voyage;

  /// La forma del distintivo. Sin valor, la que quepa: primero completo, si
  /// no compacto, y solo después el nombre se encoge, como antes (la barra
  /// superior del teléfono).
  final bool? compacto;

  /// Sin distintivo aunque haya cuenta: la cabecera de la oficina, cuando no
  /// cabe sin cambiarla (13.12).
  final bool sinDistintivo;

  /// En la línea del título de la cabecera de dos líneas: completo, compacto
  /// o nada, y solo si no hace más alta la línea (13.12).
  final bool cede;

  /// El distintivo de la cuenta en [rol], que abre «Nube y cuenta».
  static Widget distintivo(
          BuildContext context, OperatorRole rol, bool compacto) =>
      BsDistintivoDeRol(
        key: const ValueKey('distintivo-de-rol'),
        equipo:
            rol == OperatorRole.office ? BsEquipo.oficina : BsEquipo.muelle,
        compacto: compacto,
        onTap: () => openCloudPage(context),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;
    final viaje = <String>[
      'Viaje ${voyageNumberLabel(voyage.voyageNumber)}',
      if (voyage.portOfCall != null) 'Escala ${voyage.portOfCall}',
    ].join(' · ');
    // Sin elipsis: con la letra grande se encoge, como el título de antes.
    final bloque = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(voyage.vessel.name, maxLines: 1, style: textos.titleMedium),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(viaje,
              maxLines: 1,
              style: textos.bodySmall?.copyWith(color: esquema.onSurfaceVariant)),
        ),
      ],
    );
    final rol = ref.watch(rolDelDistintivoProvider);
    if (rol == null || sinDistintivo) return bloque;
    // A la derecha del bloque y centrado en su alto (Carlos, 2-nov): en la
    // línea del nombre, la zona táctil de 48 dp no cabía en la barra de 56.
    // Con la forma pedida va en una fila de la cabecera, que no le pone tope
    // de ancho: ahí el bloque no se encoge.
    final medidas = BsMedidas.de(context);
    Widget conDistintivo(bool compacto, {bool encoge = true}) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (encoge) Flexible(child: bloque) else bloque,
            SizedBox(width: medidas.espacioS),
            distintivo(context, rol, compacto),
          ],
        );
    final forma = compacto;
    if (forma != null) return conDistintivo(forma, encoge: false);
    if (!cede) {
      return BsPrimeraQueCabe(
          variantes: [conDistintivo(false), conDistintivo(true)]);
    }
    // En la cabecera de dos líneas el título va solo en la suya: la zona de
    // 48 dp la haría más alta mientras el bloque mida menos (con la letra a
    // 1.0, 38 dp), y entonces no va. Si va, completo o compacto al tamaño
    // natural; si ni así cabe, sin él, y el nombre se encoge como antes
    // (Carlos, 3-nov: el alto manda).
    final escala = MediaQuery.textScalerOf(context);
    double alto(TextStyle? estilo) =>
        escala.scale(estilo!.fontSize!) * (estilo.height ?? 1);
    if (alto(textos.titleMedium) + alto(textos.bodySmall) <
        medidas.objetivoTactil) {
      return bloque;
    }
    return BsPrimeraQueCabe(variantes: [
      conDistintivo(false, encoge: false),
      conDistintivo(true, encoge: false),
      bloque,
    ]);
  }
}

/// La cabecera de la oficina (`DESIGN.md` 13.8 y 14.8): el buque y el viaje,
/// con el distintivo de rol si hay cuenta (13.12), el estado, el selector de
/// modo con el Plano a la vista, y siempre en el borde derecho buscar, la
/// nube y el botón del panel lateral.
class _CabeceraDeOficina extends ConsumerWidget {
  const _CabeceraDeOficina({
    required this.voyage,
    required this.publicado,
    required this.selector,
    required this.buscar,
    required this.botonDelPanel,
  });

  final VesselVoyage voyage;
  final bool publicado;

  /// El selector de modo en la forma que se le pide; sin él, no va (fuera
  /// del Plano el modo no cambia nada de lo que se ve).
  final Widget Function(BsFormaDelSelector forma)? selector;
  final Widget buscar;
  final Widget botonDelPanel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medidas = BsMedidas.de(context);
    final esquema = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final conCuenta = ref.watch(rolDelDistintivoProvider) != null;
    // T-143 (O-139-7): la píldora dice el estado de la operación, no solo
    // que el perfil se confirmó aquí (operation_text.dart).
    final situacion = estadoDeLaOperacion(
      confirmado: publicado,
      operation: publicado ? ref.watch(activeOperationProvider).value : null,
      status: publicado ? ref.watch(syncStatusProvider).value : null,
    );
    final frase = fraseDelEstado(situacion);
    Widget estado() => Tooltip(
          message: frase,
          excludeFromSemantics: true,
          child: Semantics(
            key: const ValueKey('cabecera-estado'),
            label: frase,
            excludeSemantics: true,
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: medidas.espacioS, vertical: medidas.espacioXs),
              decoration: BoxDecoration(
                color: esquema.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(medidas.radioControl),
              ),
              child: Text(textoDelEstado(situacion), style: textos.labelMedium),
            ),
          ),
        );
    // El estado y el selector. En una línea van en una fila: el ancho
    // intrínseco de un `Wrap` no cuenta su `spacing`, y la medida se quedaba
    // corta. En dos líneas, en un `Wrap`, que reparte si la letra no deja
    // sitio para los dos.
    Widget controlesEnFila(BsFormaDelSelector forma) => Row(
          key: const ValueKey('cabecera-controles'),
          mainAxisSize: MainAxisSize.min,
          children: [
            estado(),
            if (selector != null) ...[
              SizedBox(width: medidas.espacioM),
              selector!(forma),
            ],
          ],
        );
    // En una línea el distintivo va en la forma que se pide, o no va; en dos,
    // el título tiene la línea entera y lo decide él (13.12).
    Widget enUnaLinea(BsFormaDelSelector forma, {bool? compacto}) => Row(
          children: [
            _TituloDelViaje(
                voyage: voyage,
                compacto: compacto,
                sinDistintivo: compacto == null),
            const Spacer(),
            SizedBox(width: medidas.espacioM),
            controlesEnFila(forma),
          ],
        );
    return Container(
      key: const ValueKey('cabecera-de-oficina'),
      constraints: BoxConstraints(minHeight: medidas.alturaBarraSuperior),
      padding: EdgeInsets.symmetric(
          horizontal: medidas.espacioL, vertical: medidas.espacioS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // La cabecera se reparte o se pliega según el ancho y la letra,
          // medidos (10.21, H1; 14.8): en una línea con los segmentos; si no
          // caben, con el menú; si tampoco, el título arriba y los controles
          // en una segunda línea, y nada se desborda. A 600 dp con la letra a
          // 2.0, la fila única dejaba Buscar fuera de la pantalla. El
          // distintivo de rol (13.12) cede primero: en cada forma, completo,
          // compacto o sin él, y la cabecera es la misma que sin cuenta (el
          // mismo selector, las mismas líneas y el mismo alto; Carlos, 3-nov).
          Expanded(
            child: BsPrimeraQueCabe(variantes: [
              for (final forma in [
                if (selector != null) BsFormaDelSelector.segmentos,
                BsFormaDelSelector.menu,
              ]) ...[
                if (conCuenta) ...[
                  enUnaLinea(forma, compacto: false),
                  enUnaLinea(forma, compacto: true),
                ],
                enUnaLinea(forma),
              ],
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: medidas.espacioM,
                runSpacing: medidas.espacioXs,
                children: [
                  _TituloDelViaje(voyage: voyage, cede: true),
                  Wrap(
                    key: const ValueKey('cabecera-controles'),
                    spacing: medidas.espacioM,
                    runSpacing: medidas.espacioXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      estado(),
                      if (selector != null) selector!(BsFormaDelSelector.menu),
                    ],
                  ),
                ],
              ),
            ]),
          ),
          SizedBox(width: medidas.espacioS),
          // Buscar, la nube y el panel quedan siempre en el borde derecho,
          // al alcance.
          buscar,
          const SyncAppBarButton(),
          botonDelPanel,
        ],
      ),
    );
  }
}

/// La banda de la marca arriba del muelle (`DESIGN.md` 13.6 y 13.8): el
/// buque, el viaje y la escala, el chip de la nube y Descarga / Carga, con el
/// distintivo de rol a su izquierda si hay cuenta (13.12).
class _BandaDelMuelle extends ConsumerWidget {
  const _BandaDelMuelle({
    required this.voyage,
    required this.modo,
    required this.modos,
    required this.onModo,
    required this.acciones,
  });

  final VesselVoyage voyage;
  final BsModoDeOperacion? modo;
  final Set<BsModoDeOperacion> modos;
  final ValueChanged<BsModoDeOperacion> onModo;
  final List<Widget> acciones;

  /// El estado de la nube en una o dos palabras, para el chip de la banda.
  static String nubeCorta(SyncStatus status) => switch (status.state) {
        SyncState.localOnly => 'Solo aquí',
        SyncState.connecting => 'Conectando',
        SyncState.upToDate => status.rejected > 0 ? 'Revisar' : 'Al día',
        SyncState.sending => 'Enviando',
        SyncState.offline => 'Sin conexión',
        SyncState.sessionExpired ||
        SyncState.notAuthorized ||
        SyncState.unconfirmed =>
          'Revisar',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = visibleSyncStatus(ref.watch(syncStatusProvider));
    final rol = ref.watch(rolDelDistintivoProvider);
    return BsBandaMuelle(
      key: const ValueKey('banda-del-muelle'),
      buque: voyage.vessel.name,
      viaje: 'Viaje ${voyageNumberLabel(voyage.voyageNumber)} · ${voyage.portOfCall}',
      nube: BsChipDeNube(
        texto: nubeCorta(status),
        alDia: status.state == SyncState.upToDate && status.rejected == 0,
        onTap: () => openCloudPage(context),
      ),
      modo: modo,
      modos: modos,
      mostrarModos: true,
      onModo: onModo,
      acciones: acciones,
      distintivo: rol == null
          ? null
          : (bool compacto) =>
              _TituloDelViaje.distintivo(context, rol, compacto),
    );
  }
}

/// T-147, entrega 3 (O-147-12; 10.176, D3) · Diálogo legible y sin límite de
/// tiempo al rechazar otro BAPLIE de una escala ya cerrada, diferenciado por
/// rol (oficina vs muelle) y con acceso directo a «Nube y cuenta».
Future<void> mostrarDialogoOperacionCerrada(
  BuildContext context, {
  required bool enElMuelle,
  VoidCallback? onIrANube,
}) {
  final cuerpo = enElMuelle
      ? 'La operación de esta escala ya está cerrada y este archivo no se '
          'guardó. En el muelle no se empieza otra: únete a la que publique la '
          'oficina en «Operaciones abiertas en la nube».'
      : 'La operación de esta escala ya está cerrada y sus BAPLIE no cambian: '
          'este archivo no se guardó. Para trabajar la escala otra vez, '
          'empieza una operación nueva en «Nube y cuenta» y ábrelo de nuevo.';
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('dialogo-operacion-cerrada'),
      title: const Text('Operación ya cerrada'),
      content: SingleChildScrollView(child: Text(cuerpo)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cerrar'),
        ),
        FilledButton(
          key: const ValueKey('dialogo-operacion-cerrada-ir-nube'),
          onPressed: () {
            Navigator.of(dialogContext).pop();
            onIrANube?.call();
          },
          child: const Text('Ir a Nube y cuenta'),
        ),
      ],
    ),
  );
}

/// El panel lateral de la oficina (`DESIGN.md` 8, 13.8 y 14.3): el detalle de
/// la celda elegida y, con una escala, «En vivo», que nunca se corta: con una
/// celda se queda con hasta la mitad del alto y se desplaza por dentro. Fuera
/// del Plano ([conCelda] falso) lleva solo «En vivo».
class _PanelLateral extends ConsumerWidget {
  const _PanelLateral({
    required this.voyage,
    required this.enOperacion,
    this.conCelda = true,
  });

  final VesselVoyage voyage;
  final bool enOperacion;
  final bool conCelda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medidas = BsMedidas.de(context);
    final textos = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;
    final celda = conCelda ? ref.watch(celdaSeleccionadaProvider) : null;
    Widget enVivo() => SingleChildScrollView(
          key: const ValueKey('en-vivo-del-panel'),
          padding: EdgeInsets.all(medidas.espacioM),
          child: EnVivoDelViaje(voyage: voyage),
        );
    final frase = Padding(
      padding: EdgeInsets.all(medidas.espacioXl),
      child: Text(
        'Toca una celda del plano para ver su detalle aquí.',
        style: textos.bodyMedium?.copyWith(color: esquema.onSurfaceVariant),
      ),
    );
    return LayoutBuilder(
      builder: (context, restricciones) => Column(
        key: const ValueKey('panel-lateral'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (celda != null) ...[
            Expanded(
              child: DetalleContenedor(
                voyage: voyage,
                container: celda,
                onCerrar: () =>
                    ref.read(celdaSeleccionadaProvider.notifier).limpiar(),
              ),
            ),
            if (enOperacion)
              ConstrainedBox(
                constraints:
                    BoxConstraints(maxHeight: restricciones.maxHeight / 2),
                child: enVivo(),
              ),
          ] else
            // Sin celda, la frase y «En vivo» se desplazan juntos: en una
            // ventana baja con la letra grande, la frase sola no cabe.
            Flexible(
              child: SingleChildScrollView(
                key: const ValueKey('en-vivo-del-panel'),
                padding: EdgeInsets.only(bottom: medidas.espacioM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (conCelda || !enOperacion) frase,
                    if (enOperacion)
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: medidas.espacioM),
                        child: EnVivoDelViaje(voyage: voyage),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// El panel lateral flotante de la oficina (`DESIGN.md` 14.3): por encima de
/// la rejilla, sin moverla, con «Fijar» (desde 1200 dp) y «Cerrar». Un clic
/// fuera o Esc lo cierran; el botón de la cabecera y la franja del borde son
/// parte de su grupo, para que su toque no cuente como «fuera».
class _PanelFlotante extends StatelessWidget {
  const _PanelFlotante({
    required this.conFoco,
    required this.puedeFijarse,
    required this.onFijar,
    required this.onCerrar,
    required this.onTocarFuera,
    required this.child,
  });

  /// El grupo de toques del panel flotante, su botón y su borde.
  static const Object grupo = _PanelFlotante;

  /// Si toma el foco al abrirse, para que Esc lo cierre.
  final bool conFoco;
  final bool puedeFijarse;
  final VoidCallback onFijar;
  final VoidCallback onCerrar;
  final VoidCallback onTocarFuera;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final medidas = BsMedidas.de(context);
    final paleta = BsPaleta.de(tema.brightness);
    final esquema = tema.colorScheme;
    final radio = Radius.circular(medidas.radioPanel);
    return TapRegion(
      groupId: grupo,
      onTapOutside: (_) => onTocarFuera(),
      child: Focus(
        autofocus: conFoco,
        onKeyEvent: (FocusNode _, KeyEvent evento) {
          if (evento is KeyDownEvent &&
              evento.logicalKey == LogicalKeyboardKey.escape) {
            onCerrar();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Material(
          key: const ValueKey('panel-flotante'),
          color: paleta.hojaAlta,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(left: radio),
            side: BorderSide(color: esquema.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                    medidas.espacioL, medidas.espacioXs, medidas.espacioXs, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Panel lateral',
                          style: tema.textTheme.titleSmall
                              ?.copyWith(color: esquema.onSurfaceVariant)),
                    ),
                    if (puedeFijarse)
                      TextButton(
                        key: const ValueKey('fijar-panel'),
                        onPressed: onFijar,
                        child: const Text('Fijar'),
                      ),
                    IconButton(
                      key: const ValueKey('cerrar-panel'),
                      tooltip: 'Cerrar el panel lateral',
                      onPressed: onCerrar,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// El borde del panel guardado (`DESIGN.md` 14.3): 12 dp en el borde derecho
/// de la ventana, fuera de la columna para no tapar su barra de
/// desplazamiento. El mouse que se queda ahí 250 ms saca el panel flotante;
/// un clic o un toque, también. Para el teclado y el lector de pantalla está
/// el botón de la cabecera.
class _BordeDelPanel extends StatelessWidget {
  const _BordeDelPanel({
    required this.onEntrar,
    required this.onSalir,
    required this.onTocar,
  });

  final void Function(PointerEnterEvent evento) onEntrar;
  final void Function(PointerExitEvent evento) onSalir;
  final VoidCallback onTocar;

  /// Lo que mide a lo ancho.
  static const double ancho = 12;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final paleta = BsPaleta.de(Theme.of(context).brightness);
    return TapRegion(
      groupId: _PanelFlotante.grupo,
      child: MouseRegion(
        key: const ValueKey('borde-del-panel'),
        onEnter: onEntrar,
        onExit: onSalir,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onTocar,
          child: SizedBox(
            width: ancho,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: esquema.outlineVariant)),
              ),
              child: Center(
                child: Container(
                  width: 4,
                  height: 32,
                  decoration: BoxDecoration(
                    color: paleta.lineaFuerte,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Una entrada de la hoja «Más».
class _EntradaDeMas {
  const _EntradaDeMas({
    required this.clave,
    required this.icono,
    required this.titulo,
    required this.onTap,
    this.subtitulo,
    this.cuenta,
  });

  final String clave;
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final int? cuenta;
  final VoidCallback onTap;
}

/// La hoja «Más» (`DESIGN.md` 8). Devuelve la entrada elegida; la página la
/// ejecuta con la hoja ya cerrada.
class _HojaMas extends StatelessWidget {
  const _HojaMas({required this.entradas});

  final List<_EntradaDeMas> entradas;

  @override
  Widget build(BuildContext context) {
    final medidas = BsMedidas.de(context);
    final semanticos = BsColoresSemanticos.de(context);
    return SingleChildScrollView(
      key: const ValueKey('hoja-mas'),
      padding: EdgeInsets.symmetric(vertical: medidas.espacioS),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entrada in entradas)
            ListTile(
              key: ValueKey<String>(entrada.clave),
              leading: Icon(entrada.icono),
              title: Text(entrada.titulo),
              subtitle:
                  entrada.subtitulo == null ? null : Text(entrada.subtitulo!),
              trailing: entrada.cuenta == null || entrada.cuenta == 0
                  ? null
                  : Badge(
                      backgroundColor: semanticos.revisar.contorno,
                      textColor: semanticos.revisar.relleno,
                      label: Text('${entrada.cuenta}'),
                    ),
              onTap: () => Navigator.of(context).pop(entrada),
            ),
        ],
      ),
    );
  }
}

/// Leyendo el archivo: un indicador con su nombre.
class _Leyendo extends StatelessWidget {
  const _Leyendo({required this.fileName});

  final String fileName;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Leyendo $fileName…'),
          ],
        ),
      );
}

/// El error con su causa y «Intentar de nuevo».
class _Fallo extends StatelessWidget {
  const _Fallo({required this.mensaje, required this.onRetry});

  final String mensaje;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline,
                  size: 64, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'Error al procesar archivo',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                mensaje,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Intentar de nuevo'),
              ),
            ],
          ),
        ),
      );
}

/// Lo que el previo no evalúa, con su icono, en todas las pestañas: nunca un
/// hueco ni «sin alertas» (DESIGN.md 7.2, punto 4).
class _SinEvaluar extends StatelessWidget {
  const _SinEvaluar();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final medidas = BsMedidas.de(context);
    return Material(
      key: const ValueKey('preview-sin-evaluar'),
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: medidas.espacioL, vertical: medidas.espacioS),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                size: 20, color: colorScheme.onSurfaceVariant),
            SizedBox(width: medidas.espacioS),
            Expanded(
              child: Text(
                sinEvaluarHastaConfirmar,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
