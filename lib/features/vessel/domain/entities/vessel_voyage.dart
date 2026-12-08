import 'package:equatable/equatable.dart';
import '../../../../core/utils/iso_coordinate_parser.dart';
import 'vessel.dart';
import 'container_unit.dart';
import 'reserved_slot.dart';
import 'bay.dart';
import 'vessel_geometry.dart';

/// Entidad que representa un viaje completo de un buque
/// 
/// Combina la información del buque (TDT) con todos los contenedores
/// parseados del archivo BAPLIE.
class VesselVoyage extends Equatable {
  /// Identificador único del viaje
  final String id;
  
  /// Información del buque
  final Vessel vessel;
  
  /// Número de viaje (desde TDT e8028)
  final String voyageNumber;
  
  /// Dirección del viaje (Import/Export)
  final VoyageDirection direction;
  
  /// Puerto de salida declarado en la cabecera del archivo (`LOC+5`).
  ///
  /// El mismo plano puede utilizarse en la salida o en la llegada siguiente.
  final String? portOfOrigin;

  /// Próximo puerto declarado en la cabecera (`LOC+61`), si es un UN/LOCODE.
  /// Es opcional para conservar la lectura de los viajes guardados anteriores.
  final String? portOfNextCall;
  
  /// Puerto de destino
  final String? portOfDestination;
  
  /// Fecha de creación del archivo BAPLIE
  final DateTime? messageDate;
  
  /// Lista de todos los contenedores en el buque
  final List<ContainerUnit> containers;

  /// Posiciones previstas sin número de contenedor; no son carga a bordo.
  final List<ReservedSlot> reservedSlots;
  
  /// Bahías con evidencia del archivo, ordenadas por número: carga propia,
  /// reservas (incluida su proyección de dibujo) y sombra física de vecinas.
  /// [withFileBays] aplica la misma regla al leer y reabrir, sin inferir un
  /// inventario del casco desde el perfil o la geometría.
  /// `bays.length` incluye reservas; no es la cuenta de bahías ocupadas.
  final Map<int, Bay> bays;
  
  /// Metadatos adicionales del mensaje BAPLIE
  final BaplieMetadata? metadata;

  /// Incidencias de la fuente, conservadas también al reabrir desde Recientes.
  final List<BaplieReadNotice> readNotices;

  /// Geometría del buque declarada por el usuario.
  ///
  /// Fuente única: se guarda una sola vez aquí y `Bay` la recibe inyectada.
  /// Es `null` mientras el viaje está pendiente de confirmación, y en los
  /// documentos escritos antes de C-3. En ambos casos la ocupación se rotula
  /// como no calculable en vez de mostrar un número de respaldo.
  final VesselGeometry? geometry;

  /// Puerto de esta escala, confirmado por el usuario.
  ///
  /// Separa la carga que se opera aquí de la que ya venía a bordo. Se propone
  /// desde [portOfOrigin] —el `LOC+5` de la cabecera— y se sigue confirmando:
  /// el archivo declara para qué salida se emitió el plano, no dónde está el
  /// buque el día que alguien lo abre.
  final String? portOfCall;

  /// Perfil elegido al confirmar identidad, incluso si se resolvió un homónimo.
  /// Opcional para leer los registros anteriores a viajes recientes.
  final String? vesselProfileKey;

  const VesselVoyage({
    required this.id,
    required this.vessel,
    required this.voyageNumber,
    this.direction = VoyageDirection.unknown,
    this.portOfOrigin,
    this.portOfNextCall,
    this.portOfDestination,
    this.messageDate,
    this.containers = const [],
    this.reservedSlots = const [],
    this.bays = const {},
    this.metadata,
    this.readNotices = const [],
    this.geometry,
    this.portOfCall,
    this.vesselProfileKey,
  });

  /// Total de contenedores en el buque
  int get totalContainers => containers.length;

  int get totalReservedSlots => reservedSlots.length;

  /// Devuelve los slots reservados cuya bahía es [bayNumber], en el orden en
  /// que están en el viaje; vacío si no hay ninguno.
  List<ReservedSlot> getReservedSlotsInBay(int bayNumber) => reservedSlots
      .where((slot) => slot.stowagePosition.bay == bayNumber).toList();
  
  /// Contenedores llenos
  int get fullContainers => 
      containers.where((c) => c.status == ContainerStatus.full).length;
  
  /// Contenedores vacíos
  int get emptyContainers => 
      containers.where((c) => c.status == ContainerStatus.empty).length;
  
  /// Peso total del viaje (en kg): suma del peso efectivo de cada contenedor,
  /// el VGM si viene y, si no, el bruto (T-66). Es el que se muestra.
  double get totalWeight =>
      containers.fold(0.0, (sum, c) => sum + (c.effectiveWeight ?? 0));

  /// Suma cruda de `MEA+WT` de todos los contenedores (en kg).
  /// No es el peso del viaje: un contenedor que solo trae VGM suma 0 aquí.
  double get totalGrossWeight =>
      containers.fold(0.0, (sum, c) => sum + (c.grossWeight ?? 0));
  
  /// Suma cruda de `MEA+VGM` de todos los contenedores (en kg)
  double get totalVgmWeight =>
      containers.fold(0.0, (sum, c) => sum + (c.vgmWeight ?? 0));

  /// Obtiene contenedores en una bahía específica
  List<ContainerUnit> getContainersInBay(int bayNumber) =>
      containers.where((c) => c.stowagePosition?.bay == bayNumber).toList();

  /// Lista única derivada de carga y reservas; no requiere perfil ni geometría.
  /// Conserva los atributos de las bahías históricas que tengan evidencia.
  VesselVoyage withFileBays() {
    final own = _baysFromContainers(containers, geometry);
    final shadows = neighborOccupiedSlots();
    final numbers = {
      ...own.keys,
      ...reservedSlots.map((slot) => slot.stowagePosition.bay),
      // T-69: una reserva larga también se dibuja en sus impares vecinas.
      ...neighborReservedSlots().keys,
      ...shadows.keys,
    }.toList()..sort();
    return copyWith(bays: {
      for (final number in numbers)
        number: (bays[number] ?? own[number] ??
                Bay(bayNumber: number, is40FtBay: number.isEven))
            .copyWith(geometry: geometry,
                slotsOccupiedByNeighbors: shadows[number] ?? const {}),
    });
  }

  /// Inyecta la geometría confirmada sin cambiar la regla de selección.
  VesselVoyage withGeometry(VesselGeometry geometry, {String? portOfCall}) =>
      copyWith(geometry: geometry, portOfCall: portOfCall).withFileBays();

  /// Slots que los contenedores de 40 y 45 pies de las bahías pares ocupan en
  /// las impares vecinas, por número de bahía. Clave `"RRTT"`.
  ///
  /// Un contenedor de 40 pies estibado en la bahía par `B` ocupa físicamente
  /// los slots de `B-1` y `B+1`. El resultado incluye bahías impares que no
  /// existen en [bays]: quien lo consuma decide qué hacer con ellas.
  ///
  /// No se da por hecho que la vecina exista, ni en un sentido ni en el otro:
  /// en `CORPUS_A01` la bahía 41 tiene carga y ninguna par vecina cargada.
  Map<int, Set<String>> neighborOccupiedSlots() {
    final shadows = <int, Set<String>>{};
    for (final container in containers) {
      final position = container.stowagePosition;
      if (position == null) continue;
      if (position.bay.isOdd) continue;
      final size = container.sizeInFeet;
      if (size == null || size < 40) continue;

      final key = '${position.rowPadded}${position.tierPadded}';
      for (final neighbor in [position.bay - 1, position.bay + 1]) {
        if (neighbor < 1) continue;
        shadows.putIfAbsent(neighbor, () => <String>{}).add(key);
      }
    }
    return shadows;
  }

  /// Proyección de reservas largas en las impares vecinas, solo para dibujar.
  /// Se mantiene separada de [neighborOccupiedSlots]: no ocupa físicamente.
  Map<int, Map<String, ReservedSlot>> neighborReservedSlots() {
    final shadows = <int, Map<String, ReservedSlot>>{};
    for (final slot in reservedSlots) {
      final position = slot.stowagePosition;
      if (position.bay.isOdd || (slot.sizeInFeet ?? 0) < 40) continue;
      final key = '${position.rowPadded}${position.tierPadded}';
      for (final number in [position.bay - 1, position.bay + 1]) {
        if (number < 1) continue;
        shadows.putIfAbsent(number, () => {})[key] = slot;
      }
    }
    return shadows;
  }

  /// Evidencia de posiciones del plan para geometría; no es la ocupación.
  Iterable<IsoCoordinate> get stowagePositions sync* {
    yield* containers.map((c) => c.stowagePosition).whereType<IsoCoordinate>();
    yield* reservedSlots.map((slot) => slot.stowagePosition);
  }

  /// Puertos de carga del archivo (`LOC+9`) con su conteo, del más frecuente
  /// al menos frecuente.
  ///
  /// Sobre `CORPUS_A01`: HNPCR 457, GTPBR 325, PAMIT 195.
  Map<String, int> get loadingPortCounts {
    final counts = <String, int>{};
    for (final container in containers) {
      final port = container.portOfLoading;
      if (port == null || port.isEmpty) continue;
      counts[port] = (counts[port] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  /// Puerto de escala propuesto: el `LOC+5` de la cabecera, y si falta, el
  /// `LOC+9` más frecuente.
  ///
  /// El orden importa y no es un detalle. El `LOC+5` es una **declaración del
  /// archivo**: el puerto de salida para el que se emitió el plano, presente
  /// una vez por mensaje en los siete archivos del corpus. El `LOC+9` más
  /// frecuente es una **apuesta**: el archivo dice dónde se cargó cada caja,
  /// no en qué escala está el buque, y las dos cosas no coinciden. En
  /// `CORPUS_A01` el `LOC+5` dice GTPBR mientras que el `LOC+9` más repetido
  /// es HNPCR con 457 de 977 — contar habría propuesto el puerto equivocado.
  ///
  /// El respaldo se queda porque el estándar no obliga al `LOC+5`, y porque un
  /// archivo sin él sigue teniendo que poder abrirse. Con o sin declaración,
  /// el usuario confirma.
  String? get proposedPortOfCall {
    final declared = portOfOrigin;
    if (declared != null && declared.isNotEmpty) return declared;
    return loadingPortCounts.keys.isEmpty ? null : loadingPortCounts.keys.first;
  }

  /// Puertos de descarga del archivo (`LOC+11`) con su conteo, del más
  /// frecuente al menos frecuente. Es la contraparte de [loadingPortCounts].
  Map<String, int> get dischargePortCounts {
    final counts = <String, int>{};
    for (final container in containers) {
      final port = container.portOfDischarge;
      if (port == null || port.isEmpty) continue;
      counts[port] = (counts[port] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  /// El historial del dispositivo solo propone una escala que el mensaje
  /// conoce: la salida, la llegada siguiente o un puerto donde baja carga
  /// (T-122, H1: el plano del piloto salía de un puerto rumbo a otro, con la
  /// carga que se descargaba en el puerto donde se opera, y ese no se podía
  /// elegir). Un puerto ajeno o un archivo sin LOC+61 conserva la propuesta.
  String? suggestPortOfCall(String? lastConfirmedPort) {
    if (portOfNextCall != null && lastConfirmedPort != null &&
        (lastConfirmedPort == portOfOrigin ||
            lastConfirmedPort == portOfNextCall ||
            dischargePortCounts.containsKey(lastConfirmedPort))) {
      return lastConfirmedPort;
    }
    return proposedPortOfCall;
  }

  /// Conteos independientes: carga y descarga se reconocen por sus LOC+9/11.
  ({int loaded, int discharged, int transit}) cargoCountsFor(String? port) => (
    loaded: port == null ? 0 : containers.where((c) => c.portOfLoading == port).length,
    discharged: port == null ? 0 : containers.where((c) => c.portOfDischarge == port).length,
    transit: port == null ? 0 : containers.where((c) =>
        c.portOfLoading != null && c.portOfLoading != port &&
        c.portOfDischarge != port).length,
  );

  /// T-56: lo que [cargoCountsFor] y [reservedCountsFor] no cuentan en ninguna
  /// parte porque el archivo no trae su puerto de carga (`LOC+9`), como A06.
  /// Los que se descargan en la escala ya están contados ahí y no se repiten.
  ({int containers, int reserved}) withoutLoadingPortAt(String? port) => (
    containers: port == null ? 0 : containers.where((c) =>
        c.portOfLoading == null && c.portOfDischarge != port).length,
    reserved: port == null ? 0 : reservedSlots.where((s) =>
        s.portOfLoading == null && s.portOfDischarge != port).length,
  );

  /// Operaciones previstas de las reservas, aparte de los contenedores.
  ({int loaded, int discharged, int transit}) reservedCountsFor(String? port) => (
    loaded: port == null ? 0 : reservedSlots.where((s) => s.portOfLoading == port).length,
    discharged: port == null ? 0 : reservedSlots.where((s) => s.portOfDischarge == port).length,
    transit: port == null ? 0 : reservedSlots.where((s) =>
        s.portOfLoading != null && s.portOfLoading != port &&
        s.portOfDischarge != port).length,
  );

  /// Indica si el contenedor ya venía a bordo y no se opera en esta escala.
  ///
  /// Es lo que el planificador tacha a mano en el plano impreso. Sin puerto de
  /// escala declarado no hay nada que distinguir, y un contenedor sin puerto de
  /// carga no se marca: no saber no es lo mismo que ir de paso.
  bool isInTransit(ContainerUnit container) =>
      portOfCall != null &&
      container.portOfLoading != null &&
      container.portOfLoading != portOfCall &&
      container.portOfDischarge != portOfCall;

  /// Contenedores que se operan en esta escala.
  int get containersAtCall =>
      portOfCall == null ? 0 : containers.where((c) => !isInTransit(c)).length;

  /// Contenedores que van de paso.
  int get containersInTransit => containers.where(isInTransit).length;

  /// T-147, entrega 2, parte 2b (P6; 10.160, D12) · La huella del viaje,
  /// calculada una vez por objeto.
  ///
  /// El viaje es la llave de los proveedores de la operación
  /// (`loadingOperationProvider` y los de descarga y plan), y cada búsqueda
  /// pide su `hashCode`. El de `Equatable` recorre todos los contenedores,
  /// las reservas y las bahías cada vez: con el caso A09, casi la mitad de lo
  /// que tardaba la pantalla en dibujarse al abrir el teclado (O-147-1).
  ///
  /// Se puede guardar porque un viaje no cambia después de construirse: sus
  /// campos son `final` y lo que cambia nace con [copyWith]. Va fuera del
  /// objeto, en un `Expando`, porque el constructor es `const`. La igualdad
  /// sigue siendo la de siempre, campo por campo.
  static final _hashes = Expando<int>('huella del viaje');

  @override
  int get hashCode => _hashes[this] ??= super.hashCode;

  @override
  bool operator ==(Object other) => identical(this, other) || super == other;

  @override
  List<Object?> get props => [
        id,
        vessel,
        voyageNumber,
        direction,
        portOfOrigin,
        portOfNextCall,
        portOfDestination,
        messageDate,
        containers,
        reservedSlots,
        bays,
        metadata,
        readNotices,
        geometry,
        portOfCall,
        vesselProfileKey,
      ];

  /// Devuelve una copia del viaje con los campos indicados; un argumento en
  /// `null` conserva el valor actual, así que no sirve para vaciar uno.
  ///
  /// La excepción es el puerto de escala: para dejarlo sin valor se usa
  /// `clearPortOfCall`, que manda sobre [portOfCall].
  VesselVoyage copyWith({
    String? id,
    Vessel? vessel,
    String? voyageNumber,
    VoyageDirection? direction,
    String? portOfOrigin,
    String? portOfNextCall,
    String? portOfDestination,
    DateTime? messageDate,
    List<ContainerUnit>? containers,
    List<ReservedSlot>? reservedSlots,
    Map<int, Bay>? bays,
    BaplieMetadata? metadata,
    List<BaplieReadNotice>? readNotices,
    VesselGeometry? geometry,
    String? portOfCall,
    bool clearPortOfCall = false,
    String? vesselProfileKey,
  }) {
    return VesselVoyage(
      id: id ?? this.id,
      vessel: vessel ?? this.vessel,
      voyageNumber: voyageNumber ?? this.voyageNumber,
      direction: direction ?? this.direction,
      portOfOrigin: portOfOrigin ?? this.portOfOrigin,
      portOfNextCall: portOfNextCall ?? this.portOfNextCall,
      portOfDestination: portOfDestination ?? this.portOfDestination,
      messageDate: messageDate ?? this.messageDate,
      containers: containers ?? this.containers,
      reservedSlots: reservedSlots ?? this.reservedSlots,
      bays: bays ?? this.bays,
      metadata: metadata ?? this.metadata,
      readNotices: readNotices ?? this.readNotices,
      geometry: geometry ?? this.geometry,
      portOfCall: clearPortOfCall ? null : portOfCall ?? this.portOfCall,
      vesselProfileKey: vesselProfileKey ?? this.vesselProfileKey,
    );
  }

  /// Por defecto conserva el documento histórico de exportación y Firestore.
  /// El almacén local omite las bahías, reconstruibles desde [containers]
  /// y [reservedSlots].
  Map<String, dynamic> toJson({bool includeBays = true}) => {
        'id': id,
        'vessel': vessel.toJson(),
        'voyageNumber': voyageNumber,
        'direction': direction.name,
        if (portOfOrigin != null) 'portOfOrigin': portOfOrigin,
        if (portOfNextCall != null) 'portOfNextCall': portOfNextCall,
        if (portOfDestination != null) 'portOfDestination': portOfDestination,
        if (messageDate != null) 'messageDate': messageDate!.toIso8601String(),
        'containers': containers.map((c) => c.toJson()).toList(),
        'reservedSlots': reservedSlots.map((slot) => slot.toJson()).toList(),
        if (includeBays)
          'bays': bays.map((k, v) => MapEntry(k.toString(), v.toJson())),
        if (metadata != null) 'metadata': metadata!.toJson(),
        // T-144 (10.123): `readNotices` guarda solo los cuatro tipos que lee la
        // 1.0.0, cuyo `fromJson` lanza con un tipo desconocido; los nuevos van
        // en otra clave, que la 1.0.0 no lee. Así una vuelta a la versión
        // anterior (la Web de la 10.116) sigue abriendo «Recientes».
        if (readNotices.any((notice) => notice.kind.readByV100))
          'readNotices': [
            for (final notice in readNotices)
              if (notice.kind.readByV100) notice.toJson(containers),
          ],
        if (readNotices.any((notice) => !notice.kind.readByV100))
          'extraReadNotices': [
            for (final notice in readNotices)
              if (!notice.kind.readByV100) notice.toJson(containers),
          ],
        // Una sola vez para todo el buque: las bahias no la serializan.
        if (geometry != null) 'geometry': geometry!.toJson(),
        if (portOfCall != null) 'portOfCall': portOfCall,
        if (vesselProfileKey != null) 'vesselProfileKey': vesselProfileKey,
      };

  factory VesselVoyage.fromJson(Map<String, dynamic> json) {
    // Se lee antes que las bahias porque cada una la recibe inyectada.
    final geometry = json['geometry'] != null
        ? VesselGeometry.fromJson(json['geometry'] as Map<String, dynamic>)
        : null;

    final containers = (json['containers'] as List<dynamic>?)
            ?.map((e) => ContainerUnit.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    // El esquema local no guarda bahías ni celdas duplicadas. Los documentos
    // históricos sí: se conservan sus atributos y solo se restauran vecinos.
    final storedBays = json['bays'] as Map<String, dynamic>?;
    final bays = storedBays?.map(
          (k, v) => MapEntry(
            int.parse(k),
            Bay.fromJson(v as Map<String, dynamic>, geometry: geometry),
          ),
        ) ??
        <int, Bay>{};
    final voyage = VesselVoyage(
        geometry: geometry,
        portOfCall: json['portOfCall'] as String?,
        vesselProfileKey: json['vesselProfileKey'] as String?,
        id: json['id'] as String,
        vessel: Vessel.fromJson(json['vessel'] as Map<String, dynamic>),
        voyageNumber: json['voyageNumber'] as String,
        direction: VoyageDirection.values.firstWhere(
          (e) => e.name == json['direction'],
          orElse: () => VoyageDirection.unknown,
        ),
        portOfOrigin: json['portOfOrigin'] as String?,
        portOfNextCall: json['portOfNextCall'] as String?,
        portOfDestination: json['portOfDestination'] as String?,
        messageDate: json['messageDate'] != null
            ? DateTime.parse(json['messageDate'] as String)
            : null,
        containers: containers,
        reservedSlots: (json['reservedSlots'] as List<dynamic>?)
            ?.map((s) => ReservedSlot.fromJson(s as Map<String, dynamic>)).toList()
            ?? const [],
        bays: bays,
        // T-144: un tipo que esta versión no conoce se salta, sin romper la
        // lectura del viaje.
        readNotices: [
          for (final key in const ['readNotices', 'extraReadNotices'])
            for (final value in (json[key] as List<dynamic>?) ?? const [])
              if (BaplieReadNotice.tryFromJson(
                      Map<String, dynamic>.from(value as Map), containers)
                  case final notice?)
                notice,
        ],
        metadata: json['metadata'] != null
            ? BaplieMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
            : null,
    );
    return voyage.withFileBays();
  }

  static Map<int, Bay> _baysFromContainers(
    List<ContainerUnit> containers,
    VesselGeometry? geometry,
  ) {
    final bays = <int, Bay>{};
    for (final container in containers) {
      final position = container.stowagePosition;
      if (position == null) continue;
      final bay = bays.putIfAbsent(position.bay, () => Bay(
        bayNumber: position.bay,
        is40FtBay: position.bay.isEven,
        geometry: geometry,
      ));
      bays[position.bay] = bay.addContainer(container);
    }
    return bays;
  }

  @override
  String toString() =>
      'VesselVoyage(vessel: ${vessel.name}, voyage: $voyageNumber, containers: $totalContainers)';
}

/// Dirección del viaje
enum VoyageDirection {
  import_,  // Descarga
  export_,  // Carga
  unknown,
}

/// T-103 · S009 de la 1.5, la única 1.x que admite el lector (10.35).
const smdg15MessageIdentifier = 'BAPLIE:1:911:UN:SMDG15';

/// Si el texto de [baplie] declara la 1.5 en su UNH. La salida de T-82 no se
/// genera desde una fuente leída con las reglas de 2.x.
bool declaresSmdg15(String baplie) =>
    baplie
        .split("'")
        .map((segment) => segment.trim())
        .firstWhere((segment) => segment.startsWith('UNH+'), orElse: () => '')
        .split('+')
        .elementAtOrNull(2) ==
    smdg15MessageIdentifier;

/// Metadatos del mensaje BAPLIE
class BaplieMetadata extends Equatable {
  final String? messageReference;
  final String? messageType;
  final String? messageVersion;
  final String? senderIdentification;
  final String? recipientIdentification;
  final DateTime? preparationDateTime;

  const BaplieMetadata({
    this.messageReference,
    this.messageType,
    this.messageVersion,
    this.senderIdentification,
    this.recipientIdentification,
    this.preparationDateTime,
  });

  /// T-103 · Leído con las reglas de 2.x. El lector solo admite versión 1 en
  /// la 1.5, así que la versión guardada basta, también al reabrir el viaje.
  bool get readWithV2Rules => messageVersion == '1';

  @override
  List<Object?> get props => [
        messageReference,
        messageType,
        messageVersion,
        senderIdentification,
        recipientIdentification,
        preparationDateTime,
      ];

  /// Lo que se guarda de la cabecera del BAPLIE, dentro del viaje: cada campo
  /// solo si el archivo lo trae, y la fecha de preparación en ISO 8601. Lo
  /// lee [BaplieMetadata.fromJson].
  Map<String, dynamic> toJson() => {
        if (messageReference != null) 'messageReference': messageReference,
        if (messageType != null) 'messageType': messageType,
        if (messageVersion != null) 'messageVersion': messageVersion,
        if (senderIdentification != null) 'senderIdentification': senderIdentification,
        if (recipientIdentification != null) 'recipientIdentification': recipientIdentification,
        if (preparationDateTime != null)
          'preparationDateTime': preparationDateTime!.toIso8601String(),
      };

  factory BaplieMetadata.fromJson(Map<String, dynamic> json) => BaplieMetadata(
        messageReference: json['messageReference'] as String?,
        messageType: json['messageType'] as String?,
        messageVersion: json['messageVersion'] as String?,
        senderIdentification: json['senderIdentification'] as String?,
        recipientIdentification: json['recipientIdentification'] as String?,
        preparationDateTime: json['preparationDateTime'] != null
            ? DateTime.parse(json['preparationDateTime'] as String)
            : null,
      );
}


/// Una entrada por tipo; los detalles identifican los contenedores afectados.
///
/// T-144 suma [locode] (un código de puerto que no es UN/LOCODE) y
/// [dimension] (un DIM que no se pudo leer entero). Esos dos no los conoce la
/// 1.0.0: se guardan aparte (ver [readByV100]) y como texto.
///
/// T-147 (10.151, hallazgo 2) suma [noNumber] (celdas cuyo EQD trae un texto
/// donde va la matrícula, como «NO»: se leen como celdas reservadas) y
/// [duplicate] (la misma matrícula en más de una celda). Van al final y
/// también aparte: la 1.0.0 no los lee y la 1.0.1 los salta sin fallar.
enum BaplieReadNoticeKind {
  weight,
  position,
  checkDigit,
  incomplete,
  locode,
  dimension,
  noNumber,
  duplicate;

  /// Los cuatro tipos que la 1.0.0 sabe leer de `readNotices`.
  bool get readByV100 => index <= incomplete.index;

  /// Se guarda el texto del detalle y no el índice del contenedor: el de
  /// [incomplete] nombra segmentos, y uno de [locode] puede ser de la cabecera.
  bool get storedAsText =>
      this == incomplete ||
      this == locode ||
      this == dimension ||
      this == noNumber ||
      this == duplicate;
}

/// Un aviso de lectura del BAPLIE: los contenedores o segmentos con un
/// problema del mismo tipo ([kind]), descritos en [details].
///
/// Es inmutable y se compara por tipo y detalles. Viaja con el viaje en el
/// almacén local y en la nube: al guardar, unos tipos llevan el detalle como
/// texto y otros la posición del contenedor, para no repetir matrículas.
class BaplieReadNotice extends Equatable {
  final BaplieReadNoticeKind kind;
  final List<String> details;

  BaplieReadNotice(this.kind, Iterable<String> details)
      : details = List.unmodifiable(details);

  @override
  List<Object?> get props => [kind, details];

  /// El número ya está en containers: se guarda su índice, no otra copia.
  Map<String, dynamic> toJson(List<ContainerUnit> containers) => {
        'kind': kind.name,
        'details': [
          for (final detail in details)
            if (kind.storedAsText)
              detail
            else
              _reference(detail, containers),
        ],
      };

  static Map<String, dynamic> _reference(
      String detail, List<ContainerUnit> containers) {
    final separator = detail.indexOf(': ');
    final number = separator < 0 ? detail : detail.substring(0, separator);
    final index = containers.indexWhere((unit) => unit.containerId == number);
    if (index < 0) throw StateError('Aviso sin contenedor de origen.');
    return {
      'containerIndex': index,
      'text': separator < 0 ? '' : detail.substring(separator + 2),
    };
  }

  factory BaplieReadNotice.fromJson(
          Map<String, dynamic> json, List<ContainerUnit> containers) =>
      tryFromJson(json, containers) ??
      (throw ArgumentError.value(json['kind'], 'kind', 'Tipo de aviso desconocido'));

  /// T-144 · `null` si el tipo lo escribió una versión posterior: se salta.
  static BaplieReadNotice? tryFromJson(
      Map<String, dynamic> json, List<ContainerUnit> containers) {
    final kind = BaplieReadNoticeKind.values.asNameMap()[json['kind']];
    if (kind == null) return null;
    return BaplieReadNotice(kind, (json['details'] as List<dynamic>).map((value) {
      if (kind.storedAsText) return value as String;
      final reference = Map<String, dynamic>.from(value as Map);
      final number = containers[reference['containerIndex'] as int].containerId;
      final text = reference['text'] as String;
      return text.isEmpty ? number : '$number: $text';
    }));
  }
}
