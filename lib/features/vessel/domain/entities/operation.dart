import 'package:equatable/equatable.dart';

import '../../../../core/utils/iso_coordinate_parser.dart';
import 'container_unit.dart';
import 'export_list.dart';
import 'hatch_covers.dart';
import 'movement.dart';
import 'reserved_slot.dart';
import 'vessel_geometry.dart';
import 'vessel_profile.dart';
import 'vessel_voyage.dart';

/// T-72 · Una operación es una escala: un buque, un viaje y un puerto (T-79a 2.1).
/// Lleva el texto de sus fuentes para abrirse sin red ni archivo.
///
/// T-79 · Una operación sin publicar es local: así trabaja el modo de un solo
/// dispositivo. La oficina la publica con su perfil de buque, para que el
/// muelle dibuje el plano sin declarar la geometría otra vez, y la cierra
/// una vez. Los tres campos nuevos se leen con su valor por omisión en las
/// operaciones guardadas antes.
class Operation extends Equatable {
  final String id;
  final String vesselName;
  final String voyageNumber;
  final String portOfCall;
  final DateTime createdAt;
  final List<OperationSource> sources;
  final bool published;

  /// Cuándo la cerró la oficina, con la hora del servidor; null si sigue abierta.
  final DateTime? closedAt;
  final VesselProfile? profile;

  Operation({
    required this.id,
    required this.vesselName,
    required this.voyageNumber,
    required this.portOfCall,
    required this.createdAt,
    Iterable<OperationSource> sources = const [],
    this.published = false,
    this.closedAt,
    this.profile,
  }) : sources = List.unmodifiable(sources);

  bool get closed => closedAt != null;

  /// T-127 · La revisión del listado de la agencia que tiene esta operación:
  /// 0 sin listado, o con el que se publicó junto con ella.
  int get exportListRevision =>
      source(OperationSourceKind.exportList)?.revision ?? 0;

  /// T-130 · Si esta operación es la del viaje [voyageNumber]: el suyo, o el
  /// que declara una de sus fuentes (un plan agregado después de publicar
  /// puede venir con otro número de viaje, 10.85). La operación conserva su
  /// viaje; aquí se relacionan los dos.
  bool matchesVoyage(String voyageNumber) =>
      this.voyageNumber == voyageNumber ||
      sources.any((s) => s.voyage == voyageNumber);

  /// T-130 (10.90, ajuste 5) · El viaje que lleva el BAPLIE de salida: el que
  /// declara el plan de carga (su `TDT`, que el escritor copia), que es el de
  /// la operación salvo que el plan se haya agregado con otro.
  String get departureVoyageNumber =>
      source(OperationSourceKind.loadingBaplie)?.voyage ?? voyageNumber;

  /// Devuelve la fuente de la operación de ese tipo (un BAPLIE o el
  /// listado), o `null` si la operación no la tiene.
  OperationSource? source(OperationSourceKind kind) {
    for (final s in sources) {
      if (s.kind == kind) return s;
    }
    return null;
  }

  /// Devuelve una copia con los campos indicados; un argumento en `null`
  /// conserva el valor actual, así que no sirve para vaciar uno.
  ///
  /// Id, buque, viaje, puerto de escala y fecha de creación nunca cambian:
  /// son la identidad de la operación.
  Operation copyWith({
    Iterable<OperationSource>? sources,
    bool? published,
    DateTime? closedAt,
    VesselProfile? profile,
  }) =>
      Operation(
        id: id,
        vesselName: vesselName,
        voyageNumber: voyageNumber,
        portOfCall: portOfCall,
        createdAt: createdAt,
        sources: sources ?? this.sources,
        published: published ?? this.published,
        closedAt: closedAt ?? this.closedAt,
        profile: profile ?? this.profile,
      );

  @override
  List<Object?> get props => [
        id,
        vesselName,
        voyageNumber,
        portOfCall,
        createdAt,
        sources,
        published,
        closedAt,
        profile
      ];

  /// [includeContent] en falso deja solo el nombre de cada fuente y quita el
  /// perfil: es lo que lleva la exportación de la bitácora.
  Map<String, dynamic> toJson({bool includeContent = true}) => {
        'id': id,
        'vessel': vesselName,
        'voyage': voyageNumber,
        'portOfCall': portOfCall,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'sources': sources.map((s) => s.toJson(includeContent: includeContent)).toList(),
        'published': published,
        if (closedAt != null) 'closedAt': closedAt!.toUtc().toIso8601String(),
        if (includeContent && profile != null) 'profile': profile!.toJson(),
      };

  factory Operation.fromJson(Map<String, dynamic> json) => Operation(
        id: json['id'] as String,
        vesselName: json['vessel'] as String,
        voyageNumber: json['voyage'] as String,
        portOfCall: json['portOfCall'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        sources: (json['sources'] as List<dynamic>? ?? const [])
            .map((s) => OperationSource.fromJson(Map<String, dynamic>.from(s as Map))),
        published: json['published'] as bool? ?? false,
        closedAt: json['closedAt'] == null
            ? null
            : DateTime.parse(json['closedAt'] as String),
        profile: json['profile'] == null
            ? null
            : VesselProfile.fromJson(Map<String, dynamic>.from(json['profile'] as Map)),
      );
}

/// Los tres archivos que puede llevar una operación: el BAPLIE de llegada, el
/// de carga y el listado de exportación de la agencia.
///
/// [wire] es el nombre con que viaja y con que se nombran sus trozos en la
/// nube: renombrarlo rompe lo ya publicado.
enum OperationSourceKind {
  arrivalBaplie('arrival_baplie'),
  loadingBaplie('loading_baplie'),
  exportList('export_list');

  const OperationSourceKind(this.wire);
  final String wire;
}

/// Uno de los archivos que lleva una operación: su tipo, su nombre y el
/// texto entero tal como se publicó.
///
/// El texto es la huella de la fuente: al bajarla de la nube se comprueba
/// contra el manifiesto antes de guardarla. El listado puede traer una
/// revisión, y un BAPLIE agregado después de publicar, otro viaje.
class OperationSource extends Equatable {
  final OperationSourceKind kind;
  final String fileName;

  /// Texto del archivo. Vacío en la exportación de la bitácora.
  final String content;

  /// T-127 · Revisión del listado en la nube (1, 2, 3…): la oficina lo agregó
  /// o lo reemplazó después de publicar la operación (10.78). Nula en los
  /// BAPLIE, que no cambian, y en un listado publicado junto con la
  /// operación. Las operaciones guardadas antes la leen como nula.
  final int? revision;

  /// T-130 · El viaje que declara el archivo de esta fuente, solo cuando es
  /// distinto del de la operación: un BAPLIE agregado después de publicar
  /// puede venir de otro viaje (la llegada 26043S y la salida 26043N, 10.85).
  /// El archivo no se toca y la operación conserva su viaje;
  /// [Operation.matchesVoyage] relaciona los dos. Nulo cuando coincide o cuando
  /// la fuente se publicó con la operación. Las operaciones guardadas antes
  /// lo leen como nulo.
  final String? voyage;

  const OperationSource(
      {required this.kind,
      required this.fileName,
      this.content = '',
      this.revision,
      this.voyage});

  /// La misma fuente con la revisión que la nube le dio.
  OperationSource withRevision(int revision) => OperationSource(
      kind: kind,
      fileName: fileName,
      content: content,
      revision: revision,
      voyage: voyage);

  /// T-130 · La misma fuente con el viaje que declara su archivo, o sin él.
  OperationSource withVoyage(String? voyage) => OperationSource(
      kind: kind,
      fileName: fileName,
      content: content,
      revision: revision,
      voyage: voyage);

  @override
  List<Object?> get props => [kind, fileName, content, revision, voyage];

  /// Lo que se guarda y publica de la fuente: tipo por su nombre de red y
  /// nombre del archivo siempre; el texto solo con [includeContent] (la
  /// exportación de la bitácora lo omite), y la revisión y el viaje solo si
  /// los hay. Lo lee [OperationSource.fromJson].
  Map<String, dynamic> toJson({bool includeContent = true}) => {
        'kind': kind.wire,
        'fileName': fileName,
        if (includeContent) 'content': content,
        if (revision != null) 'revision': revision,
        if (voyage != null) 'voyage': voyage,
      };

  factory OperationSource.fromJson(Map<String, dynamic> json) => OperationSource(
        kind: OperationSourceKind.values.firstWhere((k) => k.wire == json['kind']),
        fileName: json['fileName'] as String,
        content: json['content'] as String? ?? '',
        revision: (json['revision'] as num?)?.toInt(),
        voyage: json['voyage'] as String?,
      );
}

/// Papel de un objeto en la escala, según el puerto de escala.
enum PlanRole {
  /// Baja aquí (plano de llegada, descarga en la escala).
  discharge,

  /// Sube aquí (plan de carga, carga en la escala).
  load,

  /// Ya venía a bordo y sigue: no se opera.
  transit,
}

/// Qué clase de objeto es un elemento del plan: un contenedor, o una reserva
/// de celda que aún no tiene matrícula.
enum PlanItemKind { container, reservedSlot }

/// Un objeto del plan con su clave natural (T-79a 2.2). Nunca usa el `id`
/// de `ContainerUnit`, que es un UUID nuevo en cada lectura del archivo.
class PlanItem extends Equatable {
  final String key;
  final PlanItemKind kind;
  final PlanRole role;

  /// Posición del plan publicado, `BBBRRTT` de 7 cifras.
  final String plannedPosition;
  final ContainerUnit? container;
  final ReservedSlot? reservedSlot;

  const PlanItem({
    required this.key,
    required this.kind,
    required this.role,
    required this.plannedPosition,
    this.container,
    this.reservedSlot,
  });

  /// Devuelve este mismo elemento del plan situado en [position]: cambia la
  /// posición prevista y, con ella, la del contenedor o de la reserva.
  ///
  /// Clave, tipo y papel no cambian. La posición entra normalizada, con su
  /// código ISO de siete dígitos.
  PlanItem at(String position) {
    final coordinate = IsoCoordinateParser.parse(position);
    return PlanItem(key: key, kind: kind, role: role,
        plannedPosition: coordinate.toIsoCode(),
        container: container?.copyWith(stowagePosition: coordinate),
        reservedSlot: reservedSlot == null ? null : ReservedSlot.fromJson({
          ...reservedSlot!.toJson(), 'stowagePosition': coordinate.toJson(),
        }));
  }

  @override
  List<Object?> get props => [key, kind, role, plannedPosition];
}

/// T-72 · El plan combinado de la escala: lo que llega (A07), lo que sale
/// (A08) y sus reservas (T-69). Cada objeto se busca por su clave natural.
class OperationPlan {
  final String portOfCall;

  /// Contenedores del plano de llegada, por clave `C:`.
  final Map<String, PlanItem> arrival;

  /// Contenedores y reservas del plan de carga, por clave `C:` o `R:`.
  final Map<String, PlanItem> loading;

  /// Frontera cubierta/bodega de la geometría declarada; por defecto, la
  /// del ancla de cubierta (nivel 80) que usa `VesselGeometry`.
  final bool Function(int tier) isDeckTier;

  /// T-77 · Grupo de cada vacío del listado (tipo, puerto y línea, ya
  /// traducidos), por número de contenedor. El listado es una fuente de la
  /// operación, así que todos los dispositivos ven el mismo «vacío de otro
  /// grupo». Vacío si la operación todavía no tiene listado.
  final Map<String, ({String type, String pod, String line})> emptyGroups;

  final Map<int, HatchCoverDeclaration> hatchCovers;

  /// T-147, entrega 2 (P1) · Los contenedores que el listado cancela, con su
  /// nota. Como [emptyGroups], sale del listado, que es una fuente de la
  /// operación: todos los equipos ven la misma carga «cancelada en el
  /// listado». Vacío sin listado.
  final Map<String, String> listCancelled;

  /// T-147, entrega 2 (P4) · «También llena», del listado
  /// (`ExportList.typeFamilies`): cada código de más con el principal de su
  /// tipo.
  final Map<String, String> typeFamilies;

  OperationPlan._(this.portOfCall, this.arrival, this.loading, this.isDeckTier,
      this.emptyGroups, this.hatchCovers,
      {this.listCancelled = const {}, this.typeFamilies = const {}});

  /// El código del grupo de [planType]: el principal del tipo que lo llena,
  /// o él mismo si nadie lo declaró.
  String? groupType(String? planType) =>
      planType == null ? null : typeFamilies[planType] ?? planType;

  /// T-147, entrega 2 (10.160, cambio 3) · El código ISO con que una carga
  /// queda a bordo: el que el plan trae para esa pieza ([planType]: el de su
  /// grupo de segmentos, si es un lleno; el de su celda, si es un vacío
  /// asignado), cuando el tipo de su fila lo llena. Si no, el de la fila
  /// ([rowType], el principal de su tipo), como hasta la 1.0.2.
  String? shippedType(String? rowType, String? planType) {
    if (rowType == null || rowType.isEmpty) return planType;
    if (planType == null || planType.isEmpty) return rowType;
    return groupType(planType) == groupType(rowType) ? planType : rowType;
  }

  /// Si [slot] es del grupo de [row]: su tipo (o uno que su tipo también
  /// llena), su puerto y su línea.
  bool sameGroup(ReservedSlot slot, ExportListRow row) =>
      groupType(slot.isoSizeType) == groupType(row.type) &&
      slot.portOfDischarge == row.pod &&
      slot.operatorCode == row.line;

  factory OperationPlan.build({
    required String portOfCall,
    VesselVoyage? arrival,
    VesselVoyage? loading,
    VesselGeometry? geometry,
    ExportList? list,
    Map<int, HatchCoverDeclaration> hatchCovers = const {},
  }) {
    final arrivalItems = <String, PlanItem>{};
    for (final c in arrival?.containers ?? const <ContainerUnit>[]) {
      final position = c.stowagePosition;
      if (position == null) continue;
      arrivalItems['C:${c.containerId}'] = PlanItem(
        key: 'C:${c.containerId}',
        kind: PlanItemKind.container,
        role: c.portOfDischarge == portOfCall ? PlanRole.discharge : PlanRole.transit,
        plannedPosition: position.toIsoCode(),
        container: c,
      );
    }
    final loadingItems = <String, PlanItem>{};
    for (final c in loading?.containers ?? const <ContainerUnit>[]) {
      final position = c.stowagePosition;
      if (position == null) continue;
      loadingItems['C:${c.containerId}'] = PlanItem(
        key: 'C:${c.containerId}',
        kind: PlanItemKind.container,
        role: c.portOfLoading == portOfCall ? PlanRole.load : PlanRole.transit,
        plannedPosition: position.toIsoCode(),
        container: c,
      );
    }
    for (final r in loading?.reservedSlots ?? const <ReservedSlot>[]) {
      loadingItems[r.key] = PlanItem(
        key: r.key,
        kind: PlanItemKind.reservedSlot,
        role: r.portOfLoading == portOfCall ? PlanRole.load : PlanRole.transit,
        plannedPosition: r.stowagePosition.toIsoCode(),
        reservedSlot: r,
      );
    }
    final deck = geometry ?? loading?.geometry ?? arrival?.geometry;
    return OperationPlan._(
      portOfCall,
      Map.unmodifiable(arrivalItems),
      Map.unmodifiable(loadingItems),
      deck == null ? (tier) => tier >= 80 : deck.isDeckTier,
      Map.unmodifiable({
        for (final row in list?.empties ?? const <ExportListRow>[])
          row.containerId: row.group
      }),
      Map.unmodifiable(hatchCovers),
      listCancelled: Map.unmodifiable({
        for (final row in list?.rows ?? const <ExportListRow>[])
          if (row.cancelled) row.containerId: row.cancelNote!
      }),
      typeFamilies: list?.typeFamilies ?? const {},
    );
  }

  bool get hasArrival => arrival.isNotEmpty;
  bool get hasLoading => loading.isNotEmpty;

  /// Devuelve este plan con los objetos de carga reubicados según
  /// [positions], que va de la clave de cada objeto a su nueva posición.
  ///
  /// Solo cambia los objetos de carga cuya clave está en el mapa; los de
  /// llegada, las tapas y los grupos de vacíos quedan como están.
  OperationPlan withPositions(Map<String, String> positions) => OperationPlan._(
      portOfCall, arrival,
      Map.unmodifiable({for (final entry in loading.entries)
        entry.key: positions.containsKey(entry.key)
            ? entry.value.at(positions[entry.key]!) : entry.value}),
      isDeckTier, emptyGroups, hatchCovers,
      listCancelled: listCancelled, typeFamilies: typeFamilies);

  /// El objeto que el plan de carga tiene en esa posición, si lo hay.
  PlanItem? loadingItemAt(String position) {
    for (final item in loading.values) {
      if (item.plannedPosition == position) return item;
    }
    return null;
  }
}

/// Estado operativo de T-72: planificado, movido o cancelado.
enum ItemState { planned, moved, cancelled }

/// Por qué un movimiento no se pudo aplicar tal cual al plan de la escala.
///
/// [cancelledInList] no nace de un movimiento: cada equipo lo deriva del
/// listado de la agencia, como [otherGroup].
enum ConflictKind {
  /// Un movimiento sobre un objeto que no está en el plan de la escala.
  notInPlan,

  /// Registrado en una celda distinta de la que tiene en el plan.
  outOfPlan,

  /// La celda ya la ocupa otro objeto: vale el primero en el orden.
  cellTaken,

  /// El mismo objeto se movió dos veces a sitios distintos.
  movedTwice,

  /// El mismo vacío asignado a dos reservas.
  containerTwice,

  /// Se operó un objeto cancelado, o se canceló uno ya movido.
  cancelledItem,

  /// T-77 · Un vacío asignado a una reserva de otro grupo (tipo, puerto o
  /// línea distintos). Queda asignado, con el motivo escrito a la vista.
  otherGroup,

  /// Un cambio obsoleto, malformado o incompatible con otro cambio vigente.
  invalidChange,
  invalidHatchCover,

  /// T-147, entrega 2 (P1; 10.160, cambio 2) · Se cargó un contenedor que el
  /// listado de la agencia cancela. Queda cargado, con su motivo, y a la
  /// vista de la oficina. Cada equipo lo deriva del listado, como
  /// [otherGroup]: no es un movimiento ni se guarda.
  cancelledInList,
}

/// En qué situación está una solicitud de cambio de posición: `pending`
/// mientras la oficina no responde; `approved` o `rejected` según lo que
/// decidió; y `conflict` cuando ya no se puede aplicar porque el plan
/// cambió, ya sea al derivar el estado o al aprobarla.
enum ChangeRequestStatus { pending, approved, rejected, conflict }

/// Una solicitud de cambio de posición con la decisión que tenga: pendiente
/// mientras la oficina no responde, o con el movimiento que la aprobó o
/// rechazó.
///
/// La solicitud es el movimiento que la registró; [changes] son los cambios
/// que pide, leídos de su carga útil (vacío si no se pueden interpretar).
class ChangeRequest {
  final Movement movement;
  final ChangeRequestStatus status;
  final Movement? decision;
  const ChangeRequest(this.movement, this.status, {this.decision});
  List<PositionChange> get changes =>
      PositionChange.readAll(movement.payload['changes']) ?? const [];
}

/// Un conflicto no se resuelve en silencio: la oficina lo ve y anula el
/// movimiento que sobra (T-79a 2.7.2).
class OperationConflict extends Equatable {
  final ConflictKind kind;
  final String key;
  final String movementId;
  final String? otherMovementId;
  final String message;

  const OperationConflict({
    required this.kind,
    required this.key,
    required this.movementId,
    this.otherMovementId,
    required this.message,
  });

  @override
  List<Object?> get props => [kind, key, movementId, otherMovementId, message];
}

/// Estado derivado de un objeto de la escala.
class ItemStatus extends Equatable {
  final String key;
  final PlanItemKind kind;
  final PlanRole role;
  final ItemState state;

  /// Posición del plan; nula si el objeto no está en el plan.
  final String? plannedPosition;

  /// Dónde está ahora a bordo: la del plan para lo que ya venía, la que
  /// registró el muelle para lo cargado, o nula si todavía no sube o ya bajó.
  final String? position;

  /// Para una reserva asignada: el vacío y su tara real.
  final String? assignedContainer;
  final double? tareKg;
  final String? seal;
  final int? order;
  final bool restow;

  /// Movimiento vigente que lo dejó en este estado.
  final String? movementId;
  final List<ConflictKind> conflicts;

  ItemStatus({
    required this.key,
    required this.kind,
    required this.role,
    required this.state,
    this.plannedPosition,
    this.position,
    this.assignedContainer,
    this.tareKg,
    this.seal,
    this.order,
    this.restow = false,
    this.movementId,
    Iterable<ConflictKind> conflicts = const [],
  }) : conflicts = List.unmodifiable(conflicts);

  bool get inConflict => conflicts.isNotEmpty;

  /// Devuelve una copia con los campos indicados; un argumento en `null`
  /// conserva el valor actual, así que no sirve para vaciar uno.
  ///
  /// La excepción es la posición actual: para dejarla sin valor se usa
  /// `clearPosition`, que manda sobre [position]. Clave, tipo, papel y
  /// posición prevista nunca cambian.
  ItemStatus copyWith({
    ItemState? state,
    String? position,
    bool clearPosition = false,
    String? assignedContainer,
    double? tareKg,
    String? seal,
    int? order,
    bool? restow,
    String? movementId,
    Iterable<ConflictKind>? conflicts,
  }) =>
      ItemStatus(
        key: key,
        kind: kind,
        role: role,
        state: state ?? this.state,
        plannedPosition: plannedPosition,
        position: clearPosition ? null : (position ?? this.position),
        assignedContainer: assignedContainer ?? this.assignedContainer,
        tareKg: tareKg ?? this.tareKg,
        seal: seal ?? this.seal,
        order: order ?? this.order,
        restow: restow ?? this.restow,
        movementId: movementId ?? this.movementId,
        conflicts: conflicts ?? this.conflicts,
      );

  @override
  List<Object?> get props => [
        key,
        kind,
        role,
        state,
        plannedPosition,
        position,
        assignedContainer,
        tareKg,
        seal,
        order,
        restow,
        movementId,
        conflicts,
      ];
}

/// Conteo de una bahía y zona: lo previsto que sigue pendiente, lo movido y
/// lo cancelado. Es el «30 MOVS» al pie de la bahía del papel (T-78).
class ProgressCount extends Equatable {
  final int pending;
  final int moved;
  final int cancelled;

  const ProgressCount({this.pending = 0, this.moved = 0, this.cancelled = 0});

  /// Devuelve otro conteo con un objeto más en el estado dado: suma uno a
  /// previsto, movido o cancelado según [state]; este conteo no cambia.
  ProgressCount add(ItemState state) => ProgressCount(
        pending: pending + (state == ItemState.planned ? 1 : 0),
        moved: moved + (state == ItemState.moved ? 1 : 0),
        cancelled: cancelled + (state == ItemState.cancelled ? 1 : 0),
      );

  @override
  List<Object?> get props => [pending, moved, cancelled];
}

/// Resultado de `OperationStateDeriver.derive`.
class OperationState {
  final Map<String, HatchCoverStatus> hatchCovers;
  final OperationPlan? effectivePlan;
  final List<ChangeRequest> requests;
  final Map<String, ItemStatus> items;
  final List<OperationConflict> conflicts;

  /// Movimientos repetidos sobre el mismo objeto y la misma celda: no son
  /// conflicto, pero no se aplican dos veces.
  final List<String> duplicates;

  /// Movimientos que T-72 guarda pero todavía no deriva (T-80, T-84).
  final List<String> notDerived;

  /// Movimientos anulados o corregidos.
  final Set<String> voided;
  final bool Function(int tier) _isDeckTier;

  OperationState({
    Map<String, HatchCoverStatus> hatchCovers = const {},
    this.effectivePlan,
    Iterable<ChangeRequest> requests = const [],
    required Map<String, ItemStatus> items,
    required List<OperationConflict> conflicts,
    required List<String> duplicates,
    required List<String> notDerived,
    required Set<String> voided,
    required bool Function(int tier) isDeckTier,
  })  : hatchCovers = Map.unmodifiable(hatchCovers),
        requests = List.unmodifiable(requests),
        items = Map.unmodifiable(items),
        conflicts = List.unmodifiable(conflicts),
        duplicates = List.unmodifiable(duplicates),
        notDerived = List.unmodifiable(notDerived),
        voided = Set.unmodifiable(voided),
        _isDeckTier = isDeckTier;

  /// Devuelve el estado del objeto del plan con esa clave, o `null` si el
  /// objeto no está en el plan.
  ItemStatus? operator [](String key) => items[key];

  /// Una declaración PROVISIONAL solo avisa en la fila de bodega que cubre.
  HatchCoverStatus? closedCoverAt(String position) {
    final c = IsoCoordinateParser.parse(position);
    if (_isDeckTier(c.tier)) return null;
    for (final cover in hatchCovers.values) {
      if (cover.bay == c.bay && cover.rows.contains(c.row) && !cover.removed) {
        return cover;
      }
    }
    return null;
  }

  /// Qué hay en cada celda ahora: número de contenedor por posición. Una
  /// reserva cuenta solo si ya tiene su vacío; lo que bajó ya no está.
  ///
  /// T-147 (10.151, hallazgo 1) · Se calcula una vez por estado, que no
  /// cambia después de derivarse: antes cada lectura rehacía el mapa, y la
  /// hoja de los vacíos lo leía una vez por fila y por celda.
  late final Map<String, String> occupancy = Map.unmodifiable(_occupancy());

  Map<String, String> _occupancy() {
    final result = <String, String>{};
    for (final item in items.values) {
      final position = item.position;
      if (position == null) continue;
      if (item.kind == PlanItemKind.reservedSlot) {
        if (item.assignedContainer != null) result[position] = item.assignedContainer!;
      } else {
        result[position] = item.key.substring(2);
      }
    }
    return result;
  }

  /// Avance de lo que se opera en la escala, por bahía y zona. Lo previsto
  /// se cuenta en su celda del plan; lo movido, donde lo registró el muelle.
  Map<({int bay, bool deck}), ProgressCount> progress({PlanRole? role}) {
    final result = <({int bay, bool deck}), ProgressCount>{};
    for (final item in items.values) {
      if (item.role == PlanRole.transit && !item.restow) continue;
      if (role != null && item.role != role) continue;
      final at = item.state == ItemState.moved && item.position != null
          ? item.position!
          : item.plannedPosition;
      if (at == null) continue;
      final c = IsoCoordinateParser.parse(at);
      final slot = (bay: c.bay, deck: _isDeckTier(c.tier));
      result[slot] = (result[slot] ?? const ProgressCount()).add(item.state);
    }
    return result;
  }
}
