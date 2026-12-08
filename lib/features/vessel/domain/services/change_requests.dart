import '../../../../core/utils/iso_coordinate_parser.dart';
import '../entities/entities.dart';
import '../repositories/session_repository.dart';
import 'loading_operation.dart';
import 'load_check.dart';

/// T-80 · Permisos y revisión antes de anexar una solicitud o decisión.
class ChangeRequests {
  const ChangeRequests();

  /// T-112: textos que también usa el arrastre del plano.
  static const operationNotOpen = 'La operación debe estar publicada y abierta: '
      'la oficina la publica desde «Nube y cuenta»; si ya se cerró, no admite cambios.';
  static const signInToMove = 'Mover exige una cuenta autorizada: inicia sesión '
      'o pide al responsable que autorice la tuya.';

  /// Devuelve si el objeto del plan de carga con esa clave sigue pendiente:
  /// es de carga y aún no se movió ni se canceló.
  bool pending(LoadingOperation data, String key) =>
      data.plan.loading[key]?.role == PlanRole.load &&
      data.state[key]?.state == ItemState.planned;

  /// T-105: una sola revisión pura para el gesto y ambos caminos de guardado.
  ChangePreview preview(
      LoadingOperation data, Operator? actor, List<PositionChange> changes) {
    if (actor == null || !actor.authorized) {
      return const ChangePreview.invalid(signInToMove);
    }
    if (PositionChange.readAll(changes.map((c) => c.toJson()).toList()) ==
        null) {
      return const ChangePreview.invalid(
          'Los cambios de la solicitud no son válidos: indica de uno a cuatro, '
          'sin repetir objetos ni destinos.');
    }
    final error = review(data, changes);
    if (error != null) return ChangePreview.invalid(error);
    final batch =
        PositionChange.readAll(changes.map((c) => c.toJson()).toList())!;
    for (final change in batch) {
      if (!pending(data, change.target)) {
        return const ChangePreview.invalid(
            'Solo se mueve un objeto pendiente del plan de carga: este ya se '
            'cargó o se canceló. Elige uno pendiente.');
      }
      final source = data.plan.loading[change.target]!.reservedSlot;
      final destination = data.plan.loadingItemAt(change.to)?.reservedSlot;
      if (source != null &&
          destination != null &&
          (source.isoSizeType != destination.isoSizeType ||
              source.portOfDischarge != destination.portOfDischarge ||
              source.operatorCode != destination.operatorCode)) {
        return const ChangePreview.invalid(
            'Las reservas del intercambio deben ser del mismo grupo (tipo, POD '
            'y línea): elige reservas iguales.');
      }
    }
    return ChangePreview.valid(batch.any((c) =>
        batch.any((other) => other.target != c.target && other.from == c.to)));
  }

  /// T-81: solo objetos pendientes de carga; se revisa de nuevo al guardar.
  MovementDraft move(Operation operation, Operator? actor,
      LoadingOperation data, List<PositionChange> changes, String reason) {
    _access(operation, actor, OperatorRole.office);
    final draft = MovementDraft.changePosition(operation.id, changes, reason);
    final error = draft.validate() ?? preview(data, actor, changes).error;
    if (error != null) throw StateError(error);
    return draft;
  }

  /// Prepara el movimiento que cancela un objeto pendiente del plan de
  /// carga; no lo registra, solo devuelve el borrador.
  ///
  /// Exige una cuenta de oficina autorizada y una operación publicada y
  /// abierta. Lanza `StateError` con el mensaje para el operador si el
  /// objeto no está pendiente o si el borrador no es válido.
  MovementDraft cancel(Operation operation, Operator? actor,
      LoadingOperation data, String key, String reason) {
    _access(operation, actor, OperatorRole.office);
    if (!pending(data, key)) {
      throw StateError(
          'Solo se cancela un objeto pendiente del plan de carga: este ya se '
          'cargó o ya está cancelado. Si se cargó, deshaz antes la carga.');
    }
    final draft = MovementDraft.cancelItem(operation.id, key, reason);
    final error = draft.validate();
    if (error != null) throw StateError(error);
    return draft;
  }

  /// Devuelve los cambios de oficina sobre ese objeto que se pueden
  /// deshacer: su cancelación, o un cambio de posición que no sea una
  /// solicitud. Van del más reciente al más antiguo; los anulados no entran.
  List<Movement> undoable(LoadingOperation data, String key) => data.movements
      .where((m) =>
          !data.state.voided.contains(m.id) &&
          (m.type == MovementType.cancelItem && m.target == key ||
              m.type == MovementType.changePosition &&
                  !m.payload.containsKey('request') &&
                  (PositionChange.readAll(m.payload['changes']) ?? const [])
                      .any((c) => c.target == key)))
      .toList()
    ..sort((a, b) => Movement.compareOrder(b, a));

  /// Prepara el movimiento que anula uno de los cambios que se pueden
  /// deshacer sobre ese objeto; no lo registra, solo devuelve el borrador.
  ///
  /// Exige una cuenta de oficina autorizada y una operación publicada y
  /// abierta, que el objeto siga siendo de carga, que el movimiento siga
  /// vigente y un motivo de hasta 300 caracteres. Si no, lanza `StateError`
  /// con el mensaje para el operador.
  MovementDraft undo(Operation operation, Operator? actor,
      LoadingOperation data, String key, String movementId, String reason) {
    _access(operation, actor, OperatorRole.office);
    if (data.plan.loading[key]?.role != PlanRole.load ||
        !undoable(data, key).any((m) => m.id == movementId)) {
      throw StateError('El cambio de oficina ya no está vigente: vuelve a abrir '
          'el detalle para ver el estado actual.');
    }
    if (reason.trim().isEmpty || reason.trim().length > 300) {
      throw StateError(
          'Deshacer exige un motivo de hasta 300 caracteres: escríbelo.');
    }
    return MovementDraft.annul(operation.id, movementId, reason.trim(),
        target: key);
  }

  void _access(Operation operation, Operator? actor, OperatorRole role) {
    if (actor == null || !actor.authorized || actor.role != role) {
      throw StateError(role == OperatorRole.dock
          ? 'Solo una cuenta de muelle autorizada puede pedir cambios: inicia '
              'sesión con una.'
          : 'Solo una cuenta de oficina autorizada puede decidir: inicia sesión '
              'con una.');
    }
    if (!operation.published || operation.closed) {
      throw StateError(operationNotOpen);
    }
  }

  /// Revisa si un lote de cambios de posición se puede aplicar al plan de
  /// carga tal como está, y devuelve el mensaje para el operador si no, o
  /// `null` si se puede.
  ///
  /// Comprueba, para cada cambio: que el objeto esté en el plan de carga,
  /// que su origen no haya cambiado, que la celda destino exista en la
  /// geometría del buque, que el tamaño quepa en esa bahía (un 20 en impar,
  /// un 40 en par), y que la celda no choque con lo que hay a bordo, con lo
  /// previsto para otros objetos ni con los destinos del propio lote. Los
  /// orígenes de los objetos del lote no cuentan como ocupación, para que
  /// un intercambio sea posible.
  String? review(LoadingOperation data, List<PositionChange> changes) {
    final batch = PositionChange.readAll(
      changes.map((c) => c.toJson()).toList(),
    );
    if (batch == null) {
      return 'Los cambios no son válidos: indica de uno a cuatro.';
    }
    final targets = batch.map((c) => c.target).toSet();
    for (final c in batch) {
      final item = data.plan.loading[c.target];
      if (item == null) {
        return '${_capital(_label(data, c.target))} no está en el plan de carga: '
            'revisa el OR o el número.';
      }
      if (item.plannedPosition != c.from) {
        return 'El origen de ${_label(data, c.target)} cambió; revisa la solicitud.';
      }
      final coordinate = IsoCoordinateParser.parse(c.to);
      if (coordinate.bay == 0 ||
          data.loading.geometry?.covers(coordinate) == false ||
          !data.loading.bays.keys.any((b) => (b - coordinate.bay).abs() <= 1)) {
        return 'La celda ${c.to} no existe en la geometría del buque: elige una '
            'celda del plano.';
      }
      final size = nominalLength(
        item.container?.isoSizeType ?? item.reservedSlot?.isoSizeType,
      );
      if (size != null && size != (coordinate.bay.isEven ? 40 : 20)) {
        return '${_capital(_label(data, c.target))} no cabe en la bahía '
            '${coordinate.bay}: un 20 va en bahía impar y un 40 en par. Elige una '
            'bahía de su tamaño.';
      }
      // T-105, 10.63: la par ocupa sus dos impares vecinas. Las posiciones
      // actuales y previstas se revisan aquí, también al aprobar solicitudes.
      // Los orígenes del propio lote no bloquean un intercambio atómico.
      for (final occupant in data.state.items.values) {
        final at = occupant.position;
        if (at == null ||
            targets.contains(occupant.key) ||
            occupant.kind == PlanItemKind.reservedSlot &&
                occupant.assignedContainer == null) {
          continue;
        }
        final other = IsoCoordinateParser.parse(at);
        if (_overlaps(coordinate, other)) {
          // T-106: la segunda frase solo si aplica; las reglas no cambian.
          final then = switch (occupant.role) {
            PlanRole.transit =>
              'Es carga de paso: no se descarga aquí. Elige otra celda.',
            PlanRole.discharge =>
              'La celda está ocupada a bordo; marca primero su descarga.',
            PlanRole.load => _sizes(coordinate, other),
          };
          return _collision(
            coordinate,
            other,
            occupant.assignedContainer == null
                ? _label(data, occupant.key)
                : _container(data, occupant.assignedContainer!, occupant.order),
            then,
          );
        }
      }
      for (final otherItem in data.plan.loading.values) {
        if (targets.contains(otherItem.key) ||
            otherItem.role == PlanRole.discharge ||
            data.state[otherItem.key]?.role == PlanRole.discharge) {
          continue;
        }
        final other = IsoCoordinateParser.parse(otherItem.plannedPosition);
        if (_overlaps(coordinate, other)) {
          return _collision(
            coordinate,
            other,
            _label(data, otherItem.key),
            _sizes(coordinate, other) ??
                (pending(data, otherItem.key)
                    ? 'La celda está prevista para otro objeto; inclúyelo en el intercambio.'
                    : null),
          );
        }
      }
      // Excluir los orígenes no permite superponer los destinos del lote.
      for (final otherChange in batch.where((o) => o.target != c.target)) {
        final otherItem = data.plan.loading[otherChange.target];
        if (otherItem == null) continue;
        final other = IsoCoordinateParser.parse(otherChange.to);
        if (_overlaps(coordinate, other)) {
          return _collision(coordinate, other, _label(data, otherItem.key),
              _sizes(coordinate, other));
        }
      }
    }
    return null;
  }

  /// Huellas físicas, sin deducir la par de una impar (ALFA: 041 sola,
  /// 044 sobre 043 y 045). Fila y nivel deben coincidir exactamente.
  Set<int> _footprint(int bay) => bay.isOdd ? {bay} : {bay - 1, bay + 1};

  bool _overlaps(IsoCoordinate a, IsoCoordinate b) =>
      a.row == b.row &&
      a.tier == b.tier &&
      _footprint(a.bay).intersection(_footprint(b.bay)).isNotEmpty;

  String _shown(IsoCoordinate p) =>
      '${p.bayPadded} ${p.rowPadded} ${p.tierPadded}';

  /// T-106: el objeto como lo ve el planner, nunca con su clave interna:
  /// «OR 7 · TSTU0000017», el número solo si no tiene orden, o «la reserva
  /// 005 02 82».
  String _label(LoadingOperation data, String key) => key.startsWith('R:')
      ? 'la reserva ${_shown(IsoCoordinateParser.parse(key.substring(2)))}'
      : _container(data, key.startsWith('C:') ? key.substring(2) : key,
          data.state[key]?.order);

  String _container(LoadingOperation data, String id, int? order) {
    final listed = data.list?.byContainer(id)?.order ?? order;
    return listed == null ? id : 'OR $listed · $id';
  }

  static String _capital(String text) =>
      text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

  /// Un 40 vive en una bahía par y un 20 en una impar: chocar entre bahías de
  /// distinta paridad es chocar con otro tamaño, y eso no se intercambia.
  String? _sizes(IsoCoordinate destination, IsoCoordinate other) =>
      destination.bay.isEven != other.bay.isEven
          ? 'Un 20 y un 40 no se intercambian: elige otra celda del mismo tamaño.'
          : null;

  String _collision(IsoCoordinate destination, IsoCoordinate other,
          String name, String? then) =>
      '${destination.toIsoCode()} choca con $name en ${other.toIsoCode()}'
      '${destination.bay != other.bay ? ': un 40 ocupa las dos mitades de la celda.' : '.'}'
      // T-112: sin segunda frase, la acción por defecto.
      ' ${then ?? 'Elige otra celda.'}';

  /// Prepara la solicitud de cambio de posición que envía el muelle; no la
  /// registra, solo devuelve el borrador.
  ///
  /// Exige una cuenta de muelle autorizada y una operación publicada y
  /// abierta. Antes valida el borrador y pasa [preview]: solo objetos de
  /// carga pendientes y reservas del mismo grupo en un intercambio. Si algo
  /// no vale, lanza `StateError` con el mensaje para el operador.
  MovementDraft request(Operation operation, Operator? actor,
      LoadingOperation data, List<PositionChange> changes, String reason) {
    _access(operation, actor, OperatorRole.dock);
    final draft = MovementDraft.requestChange(operation.id, changes, reason);
    final error = draft.validate() ?? preview(data, actor, changes).error;
    if (error != null) throw StateError(error);
    return draft;
  }

  /// Prepara la decisión de la oficina sobre una solicitud: la aprueba con
  /// el movimiento que aplica sus cambios, o la rechaza. No registra nada,
  /// solo devuelve el borrador.
  ///
  /// Exige una cuenta de oficina autorizada y una operación publicada y
  /// abierta, y que la solicitud siga pendiente. Para aprobar, vuelve a
  /// pasar [review]: si el plan cambió y ya no se puede aplicar, lanza
  /// `StateError` con el motivo en vez de aprobarla.
  MovementDraft decide(Operation operation, Operator? actor,
      LoadingOperation data, String requestId, String reason,
      {required bool approve}) {
    _access(operation, actor, OperatorRole.office);
    final request = data.state.requests
        .where((r) => r.movement.id == requestId)
        .firstOrNull;
    if (request == null || request.status != ChangeRequestStatus.pending) {
      throw StateError('La solicitud ya no está pendiente: ya se decidió o se '
          'anuló. Vuelve a la bandeja para ver su estado.');
    }
    if (approve) {
      final error = review(data, request.changes);
      if (error != null) throw StateError(error);
    }
    final draft = approve
        ? MovementDraft.approveChange(operation.id, request.movement, reason)
        : MovementDraft.rejectChange(operation.id, requestId, reason);
    final error = draft.validate();
    if (error != null) throw StateError(error);
    return draft;
  }
}

/// Resultado de la revisión; no registra ni modifica el plan.
class ChangePreview {
  final String? error;
  final bool isSwap;
  const ChangePreview.invalid(this.error) : isSwap = false;
  const ChangePreview.valid(this.isSwap) : error = null;
  bool get valid => error == null;
}
