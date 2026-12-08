import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/design.dart';
import '../../domain/entities/movement.dart';
import '../../domain/entities/port_color_assignments.dart';
import '../formatters/vessel_error_message.dart';
import '../providers/port_colors_providers.dart';
import '../providers/sync_providers.dart';
import 'avisos_del_viaje.dart';

/// Nombre visible del tono de una ranura libre (`15..23`, todas intensas).
String nombreDeRanuraDePuerto(int slot) {
  final base = nombresDeTono[tonoDeRanura(slot)];
  final capitalizado = base.isEmpty
      ? base
      : '${base[0].toUpperCase()}${base.substring(1)}';
  return '$capitalizado intensa';
}

/// T-115 · Sección «Colores de puertos» en Parámetros (`DESIGN.md` 5.3;
/// decisiones `10.6` y `10.181`).
///
/// - Oficina autorizada (incluido el administrador): asigna, cambia o libera
///   las 9 ranuras libres (`15..23`) con validación estricta UN/LOCODE.
/// - Muelle autorizado: solo lectura de las 9 ranuras sincronizadas.
/// - Sin cuenta, sin nube o cuenta sin autorizar: aviso informativo y consulta
///   de los 15 puertos fijos.
class PortColorsSection extends ConsumerStatefulWidget {
  const PortColorsSection({super.key});

  @override
  ConsumerState<PortColorsSection> createState() => _PortColorsSectionState();
}

class _PortColorsSectionState extends ConsumerState<PortColorsSection> {
  int? _busySlot;

  Future<void> _openAssignDialog(
    BuildContext context, {
    required int slot,
    required PortColorAssignments current,
  }) async {
    final codigo = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _PortAssignDialog(
        slot: slot,
        current: current,
        initialCode: current.portAt(slot),
      ),
    );
    if (codigo == null || !mounted) return;
    await _runMutation(
      slot: slot,
      operation: 'asignar el color del puerto',
      action: () async {
        final repo = await ref.read(portColorsRepositoryProvider.future);
        return repo.assignSlot(slot, codigo);
      },
      successText: 'Ranura $slot asignada a $codigo.',
      successShort: '$codigo asignado.',
    );
  }

  Future<void> _clearSlot(int slot, String currentPort) async {
    await _runMutation(
      slot: slot,
      operation: 'liberar la ranura de color',
      action: () async {
        final repo = await ref.read(portColorsRepositoryProvider.future);
        return repo.clearSlot(slot);
      },
      successText: 'Ranura $slot liberada ($currentPort volverá al color automático).',
      successShort: 'Ranura $slot liberada.',
    );
  }

  Future<void> _runMutation({
    required int slot,
    required String operation,
    required Future<dynamic> Function() action,
    required String successText,
    required String successShort,
  }) async {
    setState(() => _busySlot = slot);
    String? error;
    try {
      final result = await action();
      result.fold((failure) => error = failure.message, (_) {});
    } catch (failure, stack) {
      error = vesselErrorMessage(failure, stack, operation);
    }
    if (!mounted) return;
    setState(() => _busySlot = null);
    ScaffoldMessenger.of(context).showSnackBar(
      error == null
          ? avisoDelViaje(texto: successText, corto: successShort)
          : avisoDelViaje(
              texto: error!,
              corto: 'No se guardó el color.',
              fondo: Theme.of(context).colorScheme.error,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final textos = tema.textTheme;
    final medidas = BsMedidas.de(context);
    final semanticos = BsColoresSemanticos.de(context);

    final session = ref.watch(sessionRepositoryProvider).value;
    final operator = ref.watch(operatorProvider).value;
    final asignacionesAsync = ref.watch(portColorAssignmentsProvider);
    final asignaciones = asignacionesAsync.maybeWhen(
      data: (v) => v,
      orElse: () => PortColorAssignments.empty,
    );

    final nubeLista = session != null && session.supportsAccounts;
    final autorizado = nubeLista && operator != null && operator.authorized;
    final esOficina = autorizado && operator.role == OperatorRole.office;

    return Column(
      key: const ValueKey<String>('port-colors-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Colores de puertos', style: textos.titleMedium),
        SizedBox(height: medidas.espacioS),
        if (!autorizado) ...<Widget>[
          Text(
            !nubeLista
                ? 'Esta compilación no tiene la nube configurada: los puertos '
                    'fuera de los 15 fijos usan un color automático.'
                : operator == null
                    ? 'Sin cuenta, los puertos fuera de los 15 fijos usan un '
                        'color automático. Inicia sesión con una cuenta de '
                        'oficina para asignar las 9 ranuras compartidas.'
                    : 'Cuenta sin autorizar: los puertos fuera de los 15 fijos '
                        'usan un color automático hasta que el responsable la '
                        'active.',
            key: const ValueKey<String>('port-colors-signed-out-note'),
            style: textos.bodyMedium?.copyWith(color: esquema.onSurfaceVariant),
          ),
        ] else ...<Widget>[
          Text(
            esOficina
                ? 'Asigna hasta 9 puertos frecuentes a las ranuras libres '
                    '(15 a 23). Los colores se sincronizan con la oficina y '
                    'el muelle. Los 15 puertos fijos no se reasignan.'
                : 'Colores compartidos por la oficina para las 9 ranuras '
                    'libres (15 a 23). Solo la oficina puede editarlos.',
            key: ValueKey<String>(
              esOficina ? 'port-colors-office-note' : 'port-colors-dock-note',
            ),
            style: textos.bodyMedium?.copyWith(color: esquema.onSurfaceVariant),
          ),
          if (asignacionesAsync.hasError) ...<Widget>[
            SizedBox(height: medidas.espacioS),
            Text(
              'No se pudieron leer los colores compartidos: se usa la tabla '
              'local. Si tienes red, revisa que tu cuenta sea de oficina '
              'autorizada e inténtalo de nuevo.',
              style: textos.bodySmall?.copyWith(color: esquema.error),
            ),
          ],
          SizedBox(height: medidas.espacioM),
          for (var slot = PortColorAssignments.firstFreeSlot;
              slot <= PortColorAssignments.lastFreeSlot;
              slot++)
            Padding(
              padding: EdgeInsets.only(bottom: medidas.espacioS),
              child: _PortSlotTile(
                slot: slot,
                tono: nombreDeRanuraDePuerto(slot),
                rol: semanticos.categoricos[slot],
                puerto: asignaciones.portAt(slot),
                editable: esOficina,
                ocupado: _busySlot != null,
                guardandoEsta: _busySlot == slot,
                onAssign: () => _openAssignDialog(
                  context,
                  slot: slot,
                  current: asignaciones,
                ),
                onClear: asignaciones.portAt(slot) == null
                    ? null
                    : () => _clearSlot(slot, asignaciones.portAt(slot)!),
              ),
            ),
        ],
        SizedBox(height: medidas.espacioS),
        Card(
          child: ExpansionTile(
            key: const ValueKey<String>('fixed-ports-tile'),
            title: const Text('Puertos con color fijo (15)'),
            subtitle: const Text(
              'Ranuras 0 a 14 confirmadas; no se reasignan.',
            ),
            childrenPadding: EdgeInsets.fromLTRB(
              medidas.espacioL,
              0,
              medidas.espacioL,
              medidas.espacioL,
            ),
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: medidas.espacioS,
                  runSpacing: medidas.espacioS,
                  children: <Widget>[
                    for (final puerto in PortColorAssignments.fixedPorts)
                      BsCajaDeCodigo(
                        codigo: puerto,
                        rol: semanticos.categorico(puerto),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PortSlotTile extends StatelessWidget {
  const _PortSlotTile({
    required this.slot,
    required this.tono,
    required this.rol,
    required this.puerto,
    required this.editable,
    required this.ocupado,
    required this.guardandoEsta,
    required this.onAssign,
    required this.onClear,
  });

  final int slot;
  final String tono;
  final BsRol rol;
  final String? puerto;
  final bool editable;
  final bool ocupado;
  final bool guardandoEsta;
  final VoidCallback onAssign;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final medidas = BsMedidas.de(context);
    final textos = tema.textTheme;
    final esquema = tema.colorScheme;
    final codigo = puerto;

    final cabecera = Wrap(
      spacing: medidas.espacioM,
      runSpacing: medidas.espacioS,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (codigo != null)
          BsCajaDeCodigo(codigo: codigo, rol: rol)
        else
          _MuestraLibre(rol: rol),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Ranura $slot', style: textos.titleSmall),
            Text(
              tono,
              style: textos.bodySmall
                  ?.copyWith(color: esquema.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );

    final acciones = editable
        ? Wrap(
            spacing: medidas.espacioS,
            runSpacing: medidas.espacioS,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              OutlinedButton(
                key: ValueKey<String>('port-slot-assign-$slot'),
                onPressed: ocupado ? null : onAssign,
                child: Text(codigo == null ? 'Asignar' : 'Cambiar'),
              ),
              if (codigo != null)
                TextButton(
                  key: ValueKey<String>('port-slot-clear-$slot'),
                  onPressed: ocupado ? null : onClear,
                  child: const Text('Liberar'),
                ),
              if (guardandoEsta)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          )
        : null;

    return Card(
      key: ValueKey<String>('port-slot-$slot'),
      child: Padding(
        padding: EdgeInsets.all(medidas.espacioM),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final enLinea =
                acciones != null && constraints.maxWidth >= 480;
            if (enLinea) {
              return Row(
                children: <Widget>[
                  Expanded(child: cabecera),
                  SizedBox(width: medidas.espacioM),
                  acciones,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                cabecera,
                if (acciones != null) ...<Widget>[
                  SizedBox(height: medidas.espacioS),
                  acciones,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Muestra con el relleno, borde y texto del [BsRol] categórico (AA en claro y
/// oscuro) cuando la ranura aún no tiene un puerto asignado.
class _MuestraLibre extends StatelessWidget {
  const _MuestraLibre({required this.rol});

  final BsRol rol;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final medidas = BsMedidas.de(context);
    final mono = tema.extension<BsTextos>()?.datoMono ?? tema.textTheme.bodyMedium;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: medidas.espacioS - 2,
        vertical: medidas.espacioXs - 2,
      ),
      decoration: BoxDecoration(
        color: rol.relleno,
        borderRadius: BorderRadius.circular(medidas.radioControl),
        border: Border.all(color: rol.contorno),
      ),
      child: Text(
        'Libre',
        maxLines: 1,
        style: mono?.copyWith(
          fontSize: BsEscala.rotulo,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: rol.texto,
        ),
      ),
    );
  }
}

class _PortAssignDialog extends StatefulWidget {
  const _PortAssignDialog({
    required this.slot,
    required this.current,
    required this.initialCode,
  });

  final int slot;
  final PortColorAssignments current;
  final String? initialCode;

  @override
  State<_PortAssignDialog> createState() => _PortAssignDialogState();
}

class _PortAssignDialogState extends State<_PortAssignDialog> {
  late final TextEditingController _controller;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialCode ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _normalized => _controller.text.trim().toUpperCase();

  String? get _error =>
      widget.current.validateAssignment(widget.slot, _controller.text);

  void _submit() {
    setState(() => _touched = true);
    if (_error != null) return;
    Navigator.of(context).pop(_normalized);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final medidas = BsMedidas.de(context);
    final semanticos = BsColoresSemanticos.de(context);
    final rol = semanticos.categoricos[widget.slot];
    final tono = nombreDeRanuraDePuerto(widget.slot);
    final error = _error;
    final showError = _touched || _controller.text.trim().isNotEmpty;
    final preview = _normalized.isEmpty ? 'MXVER' : _normalized;

    return AlertDialog(
      key: const ValueKey<String>('port-assign-dialog'),
      title: Text('Ranura ${widget.slot} · $tono'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: medidas.espacioS,
              runSpacing: medidas.espacioS,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  'Vista previa:',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                BsCajaDeCodigo(
                  key: const ValueKey<String>('port-assign-preview'),
                  codigo: preview,
                  rol: rol,
                ),
              ],
            ),
            SizedBox(height: medidas.espacioM),
            TextField(
              key: const ValueKey<String>('port-assign-input'),
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Código UN/LOCODE',
                hintText: 'Ej. MXVER',
                helperText: '2 letras de país ISO y 3 caracteres de lugar.',
                errorText: showError ? error : null,
                errorMaxLines: 4,
              ),
              onChanged: (_) => setState(() => _touched = true),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('port-assign-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey<String>('port-assign-save'),
          onPressed: error == null ? _submit : null,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
