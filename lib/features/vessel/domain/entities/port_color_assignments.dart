import 'package:equatable/equatable.dart';

import '../services/un_locode.dart';

/// T-115 · Asignaciones de colores de puerto configuradas por la oficina para
/// las 9 ranuras libres (`15..23`) de la paleta categórica (`10.6`, `10.181`).
///
/// El dominio se mantiene puro (sin Flutter, Hive ni Firebase). La paridad
/// exacta de [fixedPorts] con `tablaFijaDePuertos` (`bs_categorico.dart`) y
/// `fixedPorts()` en `docs/T149-firestore.rules.propuesta` se verifica en
/// `test/t115_port_colors_test.dart`.
class PortColorAssignments extends Equatable {
  /// Versión de esquema persistido en Firestore (`config/port_colors`) y Hive.
  static const int schema = 1;

  /// Primera ranura libre asignable por la oficina.
  static const int firstFreeSlot = 15;

  /// Última ranura libre asignable por la oficina.
  static const int lastFreeSlot = 23;

  /// Número total de ranuras libres asignables.
  static const int slotCount = lastFreeSlot - firstFreeSlot + 1;

  /// Los 15 puertos fijos confirmados por Carlos (decisión `10.6`), en orden de
  /// ranura `0..14`. Nunca se reasignan a las ranuras libres.
  static const List<String> fixedPorts = <String>[
    'JMKIN',
    'USHOU',
    'GTSTC',
    'JMKCT',
    'PAMIT',
    'COSPC',
    'JMKWL',
    'PACCT',
    'GTPBR',
    'USPEF',
    'PAONX',
    'VEPBL',
    'VELAG',
    'COCTG',
    'USMSY',
  ];

  static const Set<String> _fixedPortsSet = <String>{
    'JMKIN',
    'USHOU',
    'GTSTC',
    'JMKCT',
    'PAMIT',
    'COSPC',
    'JMKWL',
    'PACCT',
    'GTPBR',
    'USPEF',
    'PAONX',
    'VEPBL',
    'VELAG',
    'COCTG',
    'USMSY',
  };

  /// Instancia vacía: sin asignaciones personalizadas (solo tabla fija + FNV-1a).
  static const PortColorAssignments empty = PortColorAssignments._(
    slots: <int, String>{},
  );

  /// Ranura (`15..23`) → código UN/LOCODE normalizado en mayúsculas.
  final Map<int, String> slots;

  /// Cuándo se guardó la última modificación en la nube.
  final DateTime? updatedAt;

  /// UID de la cuenta de oficina que realizó la última modificación.
  final String? updatedBy;

  const PortColorAssignments._({
    required this.slots,
    this.updatedAt,
    this.updatedBy,
  });

  /// Construye un mapa sanitizado y ordenado por ranura (`15..23`).
  factory PortColorAssignments({
    Map<int, String> slots = const <int, String>{},
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    if (slots.isEmpty && updatedAt == null && updatedBy == null) {
      return empty;
    }
    final orderedKeys = slots.keys.toList()..sort();
    final seenPorts = <String>{};
    final clean = <int, String>{};
    for (final slot in orderedKeys) {
      if (slot < firstFreeSlot || slot > lastFreeSlot) {
        throw ArgumentError.value(
          slot,
          'slot',
          'La ranura debe estar entre $firstFreeSlot y $lastFreeSlot.',
        );
      }
      final code = slots[slot]!.trim().toUpperCase();
      final error = validarPuertoAsignable(code);
      if (error != null) throw ArgumentError.value(code, 'slots[$slot]', error);
      if (_fixedPortsSet.contains(code)) {
        throw ArgumentError.value(
          code,
          'slots[$slot]',
          '«$code» ya tiene color fijo y no se reasigna.',
        );
      }
      if (!seenPorts.add(code)) {
        throw ArgumentError.value(
          code,
          'slots[$slot]',
          '«$code» está repetido en más de una ranura.',
        );
      }
      clean[slot] = code;
    }
    return PortColorAssignments._(
      slots: Map<int, String>.unmodifiable(clean),
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    );
  }

  /// Indica si un código corresponde a uno de los 15 puertos fijos.
  static bool isFixedPort(String code) =>
      _fixedPortsSet.contains(code.trim().toUpperCase());

  bool get isEmpty => slots.isEmpty;
  bool get isNotEmpty => slots.isNotEmpty;

  /// Código asignado a [slot], o `null` si la ranura está libre.
  String? portAt(int slot) => slots[slot];

  /// Ranura (`15..23`) asignada a [portCode], o `null` si no está asignado.
  int? slotOf(String portCode) {
    final normalized = portCode.trim().toUpperCase();
    for (final entry in slots.entries) {
      if (entry.value == normalized) return entry.key;
    }
    return null;
  }

  /// Vista invertida (`código -> ranura`) para mezclar con `tablaFijaConfirmada`.
  Map<String, int> toPortSlotMap() => slots.isEmpty
      ? const <String, int>{}
      : Map<String, int>.unmodifiable(<String, int>{
          for (final entry in slots.entries) entry.value: entry.key,
        });

  /// Firma canónica determinista (`'15=MXVER;16=PABLB'`, o `''` si está vacío)
  /// usada por el caché de tema de la app.
  String get canonicalKey {
    if (slots.isEmpty) return '';
    final keys = slots.keys.toList()..sort();
    return <String>[for (final k in keys) '$k=${slots[k]}'].join(';');
  }

  /// Valida asignar [rawCode] en [slot] respecto al estado actual.
  /// Devuelve `null` si es válido o un mensaje con causa y acción.
  String? validateAssignment(int slot, String rawCode) {
    if (slot < firstFreeSlot || slot > lastFreeSlot) {
      return 'La ranura $slot no es asignable: elige una ranura libre entre '
          '$firstFreeSlot y $lastFreeSlot.';
    }
    final formatError = validarPuertoAsignable(rawCode);
    if (formatError != null) return formatError;
    final code = rawCode.trim().toUpperCase();
    if (_fixedPortsSet.contains(code)) {
      return '«$code» ya tiene color fijo en la paleta y no se reasigna. '
          'Elige otro puerto.';
    }
    final existingSlot = slotOf(code);
    if (existingSlot != null && existingSlot != slot) {
      return '«$code» ya está asignado a la ranura $existingSlot. '
          'Libérala primero o cámbiala ahí.';
    }
    return null;
  }

  /// Devuelve una copia con [rawCode] asignado a [slot].
  PortColorAssignments withSlot(
    int slot,
    String rawCode, {
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    final error = validateAssignment(slot, rawCode);
    if (error != null) throw ArgumentError(error);
    final next = <int, String>{
      ...slots,
      slot: rawCode.trim().toUpperCase(),
    };
    return PortColorAssignments(
      slots: next,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  /// Devuelve una copia sin la asignación de [slot].
  PortColorAssignments withoutSlot(
    int slot, {
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    final next = <int, String>{...slots}..remove(slot);
    return PortColorAssignments(
      slots: next,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  /// Lo que se guarda en la nube y en la copia local: la versión del esquema,
  /// las ranuras con el número como texto, y la fecha y el autor del último
  /// cambio solo si los hay. Lo lee [PortColorAssignments.fromJson], que
  /// omite lo que esté fuera de rango.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'schema': schema,
        'slots': <String, String>{
          for (final entry in slots.entries) '${entry.key}': entry.value,
        },
        if (updatedAt != null) 'updatedAt': updatedAt!.toUtc().toIso8601String(),
        if (updatedBy != null) 'updatedBy': updatedBy,
      };

  /// Decodifica JSON persistido tolerando metadatos opcionales; filtra entradas
  /// corruptas o fuera de rango para no bloquear el arranque offline.
  factory PortColorAssignments.fromJson(Map<String, dynamic> json) {
    final rawSlots = json['slots'];
    final parsed = <int, String>{};
    final seenPorts = <String>{};
    if (rawSlots is Map) {
      final entries = rawSlots.entries.toList()
        ..sort((a, b) => a.key.toString().compareTo(b.key.toString()));
      for (final entry in entries) {
        final slot = int.tryParse(entry.key.toString());
        if (slot == null || slot < firstFreeSlot || slot > lastFreeSlot) {
          continue;
        }
        final value = entry.value;
        if (value is! String) continue;
        final code = value.trim().toUpperCase();
        if (validarPuertoAsignable(code) != null) continue;
        if (_fixedPortsSet.contains(code)) continue;
        if (!seenPorts.add(code)) continue;
        parsed[slot] = code;
      }
    }
    DateTime? updatedAt;
    final rawUpdatedAt = json['updatedAt'];
    if (rawUpdatedAt is DateTime) {
      updatedAt = rawUpdatedAt;
    } else if (rawUpdatedAt is String) {
      updatedAt = DateTime.tryParse(rawUpdatedAt);
    }
    final rawUpdatedBy = json['updatedBy'];
    final updatedBy = rawUpdatedBy is String && rawUpdatedBy.trim().isNotEmpty
        ? rawUpdatedBy.trim()
        : null;
    if (parsed.isEmpty && updatedAt == null && updatedBy == null) {
      return empty;
    }
    return PortColorAssignments._(
      slots: Map<int, String>.unmodifiable(parsed),
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    );
  }

  /// Igual que [PortColorAssignments.fromJson], pero sin lanzar: con `null`
  /// o con un documento que no se puede leer, devuelve `empty`, para que un
  /// arranque sin red no se quede bloqueado por esta copia.
  static PortColorAssignments tryFromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    try {
      return PortColorAssignments.fromJson(json);
    } catch (_) {
      return empty;
    }
  }

  @override
  List<Object?> get props => <Object?>[slots, updatedAt, updatedBy];
}
