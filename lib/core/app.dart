import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/vessel/domain/entities/app_theme_preference.dart';
import '../features/vessel/domain/entities/port_color_assignments.dart';
import '../features/vessel/presentation/providers/port_colors_providers.dart';
import '../features/vessel/presentation/providers/theme_preference_provider.dart';
import '../features/vessel/presentation/pages/vessel_overview_page.dart';
import 'design/bs_categorico.dart';
import 'design/bs_tema.dart';

/// La densidad del tema (`DESIGN.md` 4.3): la del muelle en el teléfono
/// (Android e iOS) y la de la oficina en Windows y en la Web.
bool get bayStreamEsMuelle =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// El tema por omisión según el equipo (`DESIGN.md` 13.5, decisión 10.14):
/// claro en el muelle (Android e iOS, al sol) y oscuro en la oficina (Windows
/// y la Web). Es lo que toca cuando el usuario **nunca eligió** un tema.
///
/// Todavía no gobierna [bayStreamThemeMode]: el almacén devuelve `system`
/// tanto cuando nadie eligió como cuando el usuario eligió «Seguir al
/// sistema» (`hive_vessel_data_source.dart:117`), y la presentación no puede
/// distinguirlos sin tocar `data/`; T-90 exige que «Seguir al sistema» siga al
/// sistema. Queda propuesto en `DESIGN.md` 13.5 y en el informe de la Fase 2
/// bis; cuando el almacén distinga «no elegido», ese caso resuelve aquí.
ThemeMode get bayStreamTemaPorOmision =>
    bayStreamEsMuelle ? ThemeMode.light : ThemeMode.dark;

/// El [ThemeMode] que corresponde a la preferencia de T-90: «Claro» y
/// «Oscuro» mandan, y «Seguir al sistema» sigue al sistema, como en T-90.
ThemeMode bayStreamThemeMode(AppThemePreference preference) =>
    switch (preference) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };

/// Los temas ya construidos, por densidad. [BayStreamApp] pide el tema en
/// cada `build`, y un `ThemeData` nuevo cada vez hacía correr el
/// `AnimatedTheme` de `MaterialApp` durante 200 ms aunque nada hubiera
/// cambiado (10.17): el mismo tema se construye una sola vez y se devuelve la
/// misma instancia, así `AnimatedTheme` no tiene nada que animar.
///
/// Con T-115 (10.181), cuando la oficina asigna colores a las ranuras 15..23 se
/// mantiene una entrada activa por densidad indexada por la firma canónica de
/// las asignaciones; sin asignaciones se devuelve la instancia base exacta
/// (`t114_tema_cache_test.dart` intacta).
final Map<bool, ThemeData> _temasClaros = <bool, ThemeData>{};
final Map<bool, ThemeData> _temasOscuros = <bool, ThemeData>{};
final Map<bool, ({String firma, ThemeData tema})> _temasClarosConTabla =
    <bool, ({String firma, ThemeData tema})>{};
final Map<bool, ({String firma, ThemeData tema})> _temasOscurosConTabla =
    <bool, ({String firma, ThemeData tema})>{};

String _firmaDeAsignaciones(Map<String, int> asignaciones) {
  final entradas = asignaciones.entries.toList()
    ..sort((a, b) {
      final porRanura = a.value.compareTo(b.value);
      return porRanura != 0 ? porRanura : a.key.compareTo(b.key);
    });
  return <String>[
    for (final e in entradas) '${e.value}=${e.key.trim().toUpperCase()}',
  ].join(';');
}

/// T-150 (P3-1 de la entrega 1 del Bloque 2; 10.183) · Las llaves con la forma
/// canónica que ya usaba [_firmaDeAsignaciones]. La firma y la tabla que recibe
/// el tema dicen lo mismo aunque un invocador directo pase `' mxver '`; en la
/// app siempre llegan en mayúsculas desde `PortColorAssignments.toPortSlotMap`.
Map<String, int> _llavesCanonicas(Map<String, int> asignaciones) =>
    <String, int>{
      for (final e in asignaciones.entries) e.key.trim().toUpperCase(): e.value,
    };

/// El tema del día de la app, construido una sola vez por densidad y tabla.
ThemeData bayStreamTemaClaro({
  bool muelle = false,
  Map<String, int>? asignacionesDePuertos,
}) {
  final extra = asignacionesDePuertos;
  if (extra == null || extra.isEmpty) {
    return _temasClaros.putIfAbsent(
        muelle, () => BayStreamTema.claro(muelle: muelle));
  }
  final tabla = _llavesCanonicas(extra);
  final firma = _firmaDeAsignaciones(tabla);
  final guardado = _temasClarosConTabla[muelle];
  if (guardado != null && guardado.firma == firma) return guardado.tema;
  final tema = BayStreamTema.claro(
    muelle: muelle,
    tablaFija: <String, int>{...tablaFijaConfirmada, ...tabla},
  );
  _temasClarosConTabla[muelle] = (firma: firma, tema: tema);
  return tema;
}

/// El tema de la noche de la app, construido una sola vez por densidad y tabla.
ThemeData bayStreamTemaOscuro({
  bool muelle = false,
  Map<String, int>? asignacionesDePuertos,
}) {
  final extra = asignacionesDePuertos;
  if (extra == null || extra.isEmpty) {
    return _temasOscuros.putIfAbsent(
        muelle, () => BayStreamTema.oscuro(muelle: muelle));
  }
  final tabla = _llavesCanonicas(extra);
  final firma = _firmaDeAsignaciones(tabla);
  final guardado = _temasOscurosConTabla[muelle];
  if (guardado != null && guardado.firma == firma) return guardado.tema;
  final tema = BayStreamTema.oscuro(
    muelle: muelle,
    tablaFija: <String, int>{...tablaFijaConfirmada, ...tabla},
  );
  _temasOscurosConTabla[muelle] = (firma: firma, tema: tema);
  return tema;
}

class BayStreamApp extends ConsumerWidget {
  final Widget home;
  final TransitionBuilder? builder;
  const BayStreamApp({super.key, this.home = const VesselOverviewPage(), this.builder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference = ref.watch(themePreferenceProvider).value ?? AppThemePreference.system;
    // T-115 (10.181, guardia b): respaldo síncrono seguro a tabla vacía si el
    // flujo aún carga, falla o corre en pruebas sin Hive/Firebase.
    final asignaciones = ref.watch(portColorAssignmentsProvider).maybeWhen(
          data: (valor) => valor,
          orElse: () => PortColorAssignments.empty,
        );
    final tablaExtra =
        asignaciones.isEmpty ? null : asignaciones.toPortSlotMap();
    final muelle = bayStreamEsMuelle;
    return MaterialApp(
      title: 'BayStream',
      debugShowCheckedModeBanner: false,
      // T-112: los textos que pone Flutter (botón de volver, diálogos, selector
      // de fecha, copiar y pegar) también en español.
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // T-114 (Fase 3): el tema de la dirección C «Puente de mando», el día y
      // la noche, con la preferencia de tema que ya existía (T-90). El tema
      // por omisión según el equipo (10.14) espera a que el almacén distinga
      // «no elegido» (Fase 2 bis, 2b.6 del informe).
      theme: bayStreamTemaClaro(
        muelle: muelle,
        asignacionesDePuertos: tablaExtra,
      ),
      darkTheme: bayStreamTemaOscuro(
        muelle: muelle,
        asignacionesDePuertos: tablaExtra,
      ),
      themeMode: bayStreamThemeMode(preference),
      builder: builder,
      home: home,
    );
  }
}
