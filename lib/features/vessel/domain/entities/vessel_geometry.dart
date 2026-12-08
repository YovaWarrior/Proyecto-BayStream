import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import '../../../../core/utils/iso_coordinate_parser.dart';

/// Geometría declarada del buque: la rejilla contra la que se dibuja el plano
/// y se calcula la ocupación.
///
/// El archivo BAPLIE **no transmite las dimensiones del buque**; solo revela
/// los slots que este viaje trae ocupados. Por eso `proposeFrom` devuelve
/// siempre una **cota inferior**: la geometría real es mayor o igual, nunca
/// menor. La confirma o la corrige el usuario.
///
/// Los parámetros de zona pertenecen al perfil del buque. Los valores por
/// omisión de construcción y lectura histórica conservan la numeración ISO.
class VesselGeometry extends Equatable {
  /// Columna central del dibujo; su existencia física se declara por zona.
  static const int centerRow = 0;

  /// `null` significa que la existencia física de la fila 00 no se declaró.
  final bool? centerRowOnDeck;
  final bool? centerRowInHold;

  static const Object _unchanged = Object();

  /// Primer nivel de bodega según la numeración ISO.
  final int firstHoldTier;

  /// Ancla de la corrida de cubierta que se dibuja.
  ///
  /// **No es la frontera entre bodega y cubierta**; esa es [deckTierFloor].
  /// Este número responde otra pregunta: dónde arranca la corrida propuesta.
  ///
  /// La primera fila de contenedores sobre cubierta va en el **82**, no en el
  /// 80. Evidencia en el corpus: de 4 584 slots ocupados en los seis archivos,
  /// el nivel 80 no aparece **ni una sola vez**, y el nivel más bajo con carga
  /// es el 82 en 45 bahías. El contraste con la bodega lo confirma: allí el
  /// nivel ancla 02 sí es el piso más común, con 66 bahías. Anclar la cubierta
  /// en el 80 dibujaba una fila vacía fantasma bajo toda la carga.
  final int firstDeckTier;

  /// Frontera de zona de la numeración ISO: la banda de los 80 es estiba
  /// **sobre cubierta**.
  ///
  /// El número de nivel es lo único que distingue bodega de cubierta en una
  /// posición ISO, y el estándar reserva los 80 para lo que va sobre la tapa
  /// de escotilla. Por eso un nivel 80 es cubierta, aunque ningún buque del
  /// corpus lo use.
  ///
  /// Separarlo de [firstDeckTier] no es cosmético. Clasificar con el ancla
  /// metía un nivel 80 en **bodega**, y entonces la corrida de bodega se
  /// estiraba de 02 a 80: **cuarenta niveles inventados**, el mismo defecto
  /// que corrigió C‑4 entrando por otra puerta. Si aparece carga por debajo
  /// del ancla, [_anchoredRun] desciende para cubrirla sin cambiar de zona.
  final int deckTierFloor;

  /// Indica si un nivel pertenece a la cubierta según la numeración ISO.
  ///
  /// Definición única en todo el proyecto: antes convivía con un `tier >= 80`
  /// suelto en `ContainerSlot` que contradecía la clasificación real.
  bool isDeckTier(int tier) => tier >= deckTierFloor;

  /// Paso entre niveles consecutivos (los impares son de contenedores altos).
  static const int tierStep = 2;

  /// Filas a babor: las pares 02, 04, ... sin contar la fila central.
  final int portRows;

  /// Filas a estribor: las impares 01, 03, ...
  final int starboardRows;

  /// Niveles de bodega declarados, por su número: 02, 04, 06...
  ///
  /// Se guardan los números y no una cuenta porque un buque puede no tener un
  /// nivel intermedio. La **propuesta** que calcula `proposeFrom` es siempre la
  /// corrida contigua anclada; solo la corrección manual admite huecos. Si la
  /// propuesta pasara a ser «los niveles distintos que trae el archivo»,
  /// volveríamos a inventar geometrías con agujeros que el buque no tiene.
  final List<int> holdTiers;

  /// Niveles de cubierta declarados, por su número: 82, 84, 86...
  /// Ver [holdTiers].
  final List<int> deckTiers;

  /// Límite de apilamiento en kilogramos.
  ///
  /// Es el único parámetro que **no se deduce del archivo**: viene del manual
  /// de estabilidad del buque. `null` significa que el usuario declaró no
  /// tenerlo, y entonces no se muestra ninguna alerta de peso — antes que
  /// inventar un umbral.
  final double? stackWeightLimitKg;

  const VesselGeometry({
    required this.portRows,
    required this.starboardRows,
    required this.holdTiers,
    required this.deckTiers,
    this.centerRowOnDeck,
    this.centerRowInHold,
    this.stackWeightLimitKg,
    this.deckTierFloor = 80,
    this.firstHoldTier = 2,
    this.firstDeckTier = 82,
  });

  /// Números de fila a babor, de fuera hacia el centro: 12, 10, ... 02.
  List<int> get portRowNumbers =>
      [for (var i = portRows; i >= 1; i--) i * 2];

  /// Números de fila a estribor, del centro hacia fuera: 01, 03, ... 11.
  List<int> get starboardRowNumbers =>
      [for (var i = 1; i <= starboardRows; i++) i * 2 - 1];

  /// Orden fijo de columnas del plano: pares descendentes, la fila central,
  /// e impares ascendentes. Es el orden de la hoja impresa.
  ///
  /// La fila central se dibuja siempre, venga ocupada o no.
  List<int> get orderedRows =>
      [...portRowNumbers, centerRow, ...starboardRowNumbers];

  /// Niveles de cubierta de arriba hacia abajo: 90, 88, ... 82.
  List<int> get deckTierNumbers =>
      [...deckTiers]..sort((a, b) => b.compareTo(a));

  /// Niveles de bodega de arriba hacia abajo: 14, 12, ... 02.
  List<int> get holdTierNumbers =>
      [...holdTiers]..sort((a, b) => b.compareTo(a));

  /// Total de niveles declarados, cubierta más bodega.
  int get totalTiers => deckTiers.length + holdTiers.length;

  /// Huecos por bahía: columnas por niveles. Es el denominador de la ocupación.
  int get slotsPerBay => orderedRows.length * totalTiers;

  /// Indica si la geometría declarada contiene esta posición de estiba.
  bool covers(IsoCoordinate position) {
    final row = position.row;
    final tier = position.tier;

    final rowFits = row == centerRow
        ? (isDeckTier(tier) ? centerRowOnDeck : centerRowInHold) != false
        : row.isEven
            ? row <= portRows * 2
            : row <= starboardRows * 2 - 1;
    if (!rowFits) return false;

    return isDeckTier(tier)
        ? deckTiers.contains(tier)
        : holdTiers.contains(tier);
  }

  /// Indica si la geometría declarada contiene toda la carga del archivo.
  ///
  /// Es el invariante que sostiene la edición manual: el usuario puede quitar
  /// un nivel que el buque no tenga, pero no uno donde este viaje trae carga.
  bool coversAll(Iterable<IsoCoordinate> positions) => positions.every(covers);

  /// T-147, entrega 3 (Piloto 5; 10.176, D1) · Amplía de forma monotónica las
  /// dimensiones de esta geometría para cubrir todas las [positions], sin
  /// alterar los parámetros declarados ([stackWeightLimitKg], anclas ni
  /// frontera de zona). Si ya las cubre todas, devuelve `this`.
  VesselGeometry expandToCover(Iterable<IsoCoordinate> positions) {
    final list = positions is List<IsoCoordinate> ? positions : positions.toList();
    if (coversAll(list)) return this;
    final proposal = VesselGeometry.proposeFrom(list, parameters: this);
    return copyWith(
      portRows: math.max(portRows, proposal.portRows),
      starboardRows: math.max(starboardRows, proposal.starboardRows),
      holdTiers: {...holdTiers, ...proposal.holdTiers}.toList()..sort(),
      deckTiers: {...deckTiers, ...proposal.deckTiers}.toList()..sort(),
      centerRowOnDeck:
          centerRowOnDeck == false && proposal.centerRowOnDeck == true
              ? true
              : centerRowOnDeck,
      centerRowInHold:
          centerRowInHold == false && proposal.centerRowInHold == true
              ? true
              : centerRowInHold,
    );
  }

  /// Deduce del archivo la geometría **mínima** compatible con la carga.
  ///
  /// Se ancla en la numeración ISO y toma el **máximo observado**, no la
  /// cantidad de valores distintos. Esa diferencia es la que rescata los
  /// niveles vacíos **intermedios**: una bahía cargada en 82 y 86 pero no en
  /// 84 propone igual los tres niveles, porque el 84 existe aunque hoy esté
  /// vacío. Lo que la deducción no hace es inventar niveles por debajo del
  /// ancla.
  ///
  /// El límite de apilamiento nunca se propone.
  factory VesselGeometry.proposeFrom(Iterable<IsoCoordinate> positions, {
    VesselGeometry? parameters,
  }) {
    final basis = parameters ?? const VesselGeometry(
      portRows: 0, starboardRows: 0, holdTiers: [], deckTiers: [],
    );
    var maxPortRow = 0;
    var maxStarboardRow = 0;
    int? maxHoldTier;
    int? maxDeckTier;
    int? minHoldTier;
    int? minDeckTier;
    var observedCenterOnDeck = false;
    var observedCenterInHold = false;

    for (final position in positions) {
      final row = position.row;
      if (row != centerRow) {
        if (row.isEven) {
          maxPortRow = math.max(maxPortRow, row);
        } else {
          maxStarboardRow = math.max(maxStarboardRow, row);
        }
      }

      final tier = position.tier;
      if (basis.isDeckTier(tier)) {
        if (row == centerRow) observedCenterOnDeck = true;
        maxDeckTier = math.max(maxDeckTier ?? tier, tier);
        minDeckTier = math.min(minDeckTier ?? tier, tier);
      } else {
        if (row == centerRow) observedCenterInHold = true;
        maxHoldTier = math.max(maxHoldTier ?? tier, tier);
        minHoldTier = math.min(minHoldTier ?? tier, tier);
      }
    }

    return VesselGeometry(
      deckTierFloor: basis.deckTierFloor,
      firstHoldTier: basis.firstHoldTier,
      firstDeckTier: basis.firstDeckTier,
      portRows: maxPortRow ~/ 2,
      starboardRows: (maxStarboardRow + 1) ~/ 2,
      centerRowOnDeck: observedCenterOnDeck ? true : null,
      centerRowInHold: observedCenterInHold ? true : null,
      holdTiers: _anchoredRun(basis.firstHoldTier, minHoldTier, maxHoldTier),
      deckTiers: _anchoredRun(basis.firstDeckTier, minDeckTier, maxDeckTier),
    );
  }

  /// Corrida contigua hasta [maxObserved], de dos en dos, anclada en [anchor]
  /// **o en la carga, si el archivo la trae más abajo**.
  ///
  /// Vacía si el archivo no trae carga en esa zona.
  ///
  /// Bajar el ancla no es inventar un nivel: es cubrir uno **observado**. La
  /// versión anterior dejaba fuera la carga que estuviera por debajo del ancla
  /// —un contenedor en el nivel 80, con la cubierta anclada en 82— y eso
  /// rompía el invariante que sostiene la pantalla de parámetros: `coversAll`
  /// devolvía `false`, el botón Confirmar no se habilitaba nunca y el menú
  /// «Agregar» tampoco ofrecía el nivel que faltaba. La aplicación proponía
  /// una geometría que después ella misma rechazaba, y el archivo no se podía
  /// abrir. Verificado con `PRUEBA_NIVEL_80.edi` el 5 de septiembre.
  ///
  /// El descenso va en pasos completos de [tierStep] para no romper la paridad
  /// par de la numeración ISO.
  static List<int> _anchoredRun(int anchor, int? minObserved, int? maxObserved) {
    if (maxObserved == null || minObserved == null) return const [];
    var inicio = anchor;
    if (minObserved < anchor) {
      final pasos = ((anchor - minObserved) / tierStep).ceil();
      inicio = anchor - pasos * tierStep;
    }
    if (maxObserved < inicio) return const [];
    return [for (var t = inicio; t <= maxObserved; t += tierStep) t];
  }

  @override
  List<Object?> get props =>
      [portRows, starboardRows, holdTiers, deckTiers, stackWeightLimitKg,
       deckTierFloor, firstHoldTier, firstDeckTier,
       centerRowOnDeck, centerRowInHold];

  /// Devuelve una copia con los campos indicados; un argumento en `null`
  /// conserva el valor actual, salvo en las dos filas centrales, que sí
  /// aceptan `null` porque su valor puede ser «sin fila central».
  VesselGeometry copyWith({
    int? portRows,
    int? starboardRows,
    List<int>? holdTiers,
    List<int>? deckTiers,
    double? stackWeightLimitKg,
    int? deckTierFloor,
    int? firstHoldTier,
    int? firstDeckTier,
    Object? centerRowOnDeck = _unchanged,
    Object? centerRowInHold = _unchanged,
  }) {
    return VesselGeometry(
      deckTierFloor: deckTierFloor ?? this.deckTierFloor,
      firstHoldTier: firstHoldTier ?? this.firstHoldTier,
      firstDeckTier: firstDeckTier ?? this.firstDeckTier,
      portRows: portRows ?? this.portRows,
      starboardRows: starboardRows ?? this.starboardRows,
      centerRowOnDeck: identical(centerRowOnDeck, _unchanged)
          ? this.centerRowOnDeck : centerRowOnDeck as bool?,
      centerRowInHold: identical(centerRowInHold, _unchanged)
          ? this.centerRowInHold : centerRowInHold as bool?,
      holdTiers: holdTiers ?? this.holdTiers,
      deckTiers: deckTiers ?? this.deckTiers,
      stackWeightLimitKg: stackWeightLimitKg ?? this.stackWeightLimitKg,
    );
  }

  /// Devuelve una copia sin límite de apilamiento declarado.
  VesselGeometry withoutStackWeightLimit() => VesselGeometry(
        deckTierFloor: deckTierFloor,
        firstHoldTier: firstHoldTier,
        firstDeckTier: firstDeckTier,
        portRows: portRows,
        starboardRows: starboardRows,
        centerRowOnDeck: centerRowOnDeck,
        centerRowInHold: centerRowInHold,
        holdTiers: holdTiers,
        deckTiers: deckTiers,
      );

  /// Lo que se guarda de la geometría, dentro del perfil: niveles y filas
  /// siempre, y el límite de apilamiento solo si está declarado. Lo lee
  /// [VesselGeometry.fromJson], que pone `80`, `2` y `82` donde falta la
  /// base de cubierta o los primeros niveles.
  Map<String, dynamic> toJson() => {
        'deckTierFloor': deckTierFloor,
        'firstHoldTier': firstHoldTier,
        'firstDeckTier': firstDeckTier,
        'portRows': portRows,
        'starboardRows': starboardRows,
        'centerRowOnDeck': centerRowOnDeck,
        'centerRowInHold': centerRowInHold,
        'holdTiers': holdTiers,
        'deckTiers': deckTiers,
        if (stackWeightLimitKg != null)
          'stackWeightLimitKg': stackWeightLimitKg,
      };

  factory VesselGeometry.fromJson(Map<String, dynamic> json) => VesselGeometry(
        deckTierFloor: json['deckTierFloor'] as int? ?? 80,
        firstHoldTier: json['firstHoldTier'] as int? ?? 2,
        firstDeckTier: json['firstDeckTier'] as int? ?? 82,
        portRows: json['portRows'] as int,
        starboardRows: json['starboardRows'] as int,
        centerRowOnDeck: json['centerRowOnDeck'] as bool?,
        centerRowInHold: json['centerRowInHold'] as bool?,
        holdTiers: (json['holdTiers'] as List<dynamic>).cast<int>(),
        deckTiers: (json['deckTiers'] as List<dynamic>).cast<int>(),
        stackWeightLimitKg: (json['stackWeightLimitKg'] as num?)?.toDouble(),
      );

  @override
  String toString() => 'VesselGeometry(${orderedRows.length} filas, '
      '$deckTiers cubierta + $holdTiers bodega = $slotsPerBay huecos)';
}
