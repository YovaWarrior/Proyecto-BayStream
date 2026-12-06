import 'package:flutter/material.dart';
import '../../../../core/design/design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/entities.dart';
import '../../domain/repositories/operation_sync_repository.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/services/operation_sources.dart';
import '../formatters/vessel_error_message.dart';
import '../formatters/operation_text.dart';
import '../providers/movement_log_provider.dart';
import '../providers/sync_providers.dart';
import '../providers/vessel_providers.dart';
import '../widgets/sync_status_chip.dart';
import 'account_admin_page.dart';
import 'privacy_policy_page.dart';
import '../../../../core/utils/fecha_corta.dart';
import '../../../../core/utils/voyage_number.dart';

/// T-79 · Cuenta, operación de la escala y operaciones abiertas en la nube.
///
/// - Sin cuenta, la app sigue en el modo de un solo dispositivo.
/// - No hay registro: las cuentas las crea el responsable en la consola y las
///   autoriza por su identificador, con su rol (10.3).
/// - La oficina publica y cierra; el muelle se une a una operación abierta.
class CloudPage extends ConsumerStatefulWidget {
  const CloudPage({super.key});

  @override
  ConsumerState<CloudPage> createState() => _CloudPageState();
}

class _CloudPageState extends ConsumerState<CloudPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action,
      {String? done, required String operation}) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    String? error;
    try {
      error = await action();
    } catch (failure, stack) {
      error = vesselErrorMessage(failure, stack, operation);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = error == null ? done : rejectionText(error);
    });
  }

  void _changed() => ref.read(operationSourcesRevisionProvider.notifier).changed();

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionRepositoryProvider).value;
    final operator = ref.watch(operatorProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Nube y cuenta')),
      body: ListView(
        key: const ValueKey('cloud-page-list'),
        padding: const EdgeInsets.all(16),
        children: [
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_message!, key: const ValueKey('cloud-message')),
            ),
          _section(context, 'Cuenta'),
          // 13.11: trabajando solo en este equipo, con su ilustración.
          if (session != null &&
              (!session.supportsAccounts || operator == null))
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: BsIlustracion(
                  key: ValueKey('nube-solo-aqui'),
                  datos: BsIlustraciones.sinConexion,
                  ancho: 320,
                ),
              ),
            ),
          if (session == null)
            const Text('Leyendo la sesión…')
          else if (!session.supportsAccounts)
            // T-112: el mismo texto que M056, con su acción.
            const Text('Esta compilación no tiene la nube configurada: la app '
                'trabaja en un solo dispositivo. Para sincronizar, pide al '
                'responsable una compilación con la nube.')
          else if (operator == null)
            _signInForm(context)
          else
            _account(context, operator),
          const SizedBox(height: 24),
          _section(context, 'Operación de la escala abierta'),
          _activeOperation(context, operator),
          if (operator != null && operator.authorized) ...[
            const SizedBox(height: 24),
            _section(context, 'Operaciones abiertas en la nube'),
            _openOperations(context),
          ],
          ..._closedOperations(context, operator),
        ],
      ),
    );
  }

  /// T-147, entrega 2, parte 2b, corrección (10.164) · Al final de la página,
  /// las operaciones cerradas de este equipo desde las que se puede empezar
  /// otra, la más reciente primero. Así «Empezar una operación nueva» está a
  /// mano aunque no haya ningún plano abierto: es adonde manda el rechazo de
  /// otro BAPLIE en una escala cerrada. El muelle no la ve, porque no empieza
  /// operaciones, y la cerrada que ya se ve arriba no sale dos veces.
  List<Widget> _closedOperations(BuildContext context, Operator? operator) {
    if (operator?.role == OperatorRole.dock) return const [];
    final active = ref.watch(activeOperationProvider).value;
    final closed = [
      for (final operation in OperationSources.closedToRestart(
          ref.watch(localOperationsProvider).value ?? const <Operation>[]))
        if (operation.id != active?.id) operation
    ];
    if (closed.isEmpty) return const [];
    final office = operator != null &&
        operator.authorized &&
        operator.role == OperatorRole.office;
    return [
      const SizedBox(height: 24),
      _section(context, 'Operaciones cerradas en este dispositivo'),
      const Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: Text('Para trabajar otra vez una escala que ya se cerró, '
            'empieza una operación nueva con sus planos.'),
      ),
      for (final operation in closed)
        Card(
          key: ValueKey('closed-operation-${operation.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  '${operation.vesselName} · '
                  '${voyageNumberLabel(operation.voyageNumber)} · '
                  '${operation.portOfCall}',
                  style: Theme.of(context).textTheme.titleSmall),
              Text('Cerrada el ${fechaCorta(operation.closedAt!)}'),
              const SizedBox(height: 8),
              FilledButton(
                key: ValueKey('new-operation-${operation.id}'),
                onPressed: _busy
                    ? null
                    : () => _startNew(operation, office, fromList: true),
                child: const Text('Empezar una operación nueva'),
              ),
            ]),
          ),
        ),
    ];
  }

  Widget _section(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _signInForm(BuildContext context) {
    return AutofillGroup(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Sin cuenta, lo que registres se queda en este dispositivo. '
            'Las cuentas las crea el responsable: la app no tiene registro.'),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('sign-in-email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(
              labelText: 'Correo', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('sign-in-password'),
          controller: _password,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          decoration: const InputDecoration(
              labelText: 'Contraseña', border: OutlineInputBorder()),
          onSubmitted: (_) => _signIn(),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton(
              key: const ValueKey('sign-in-button'),
              onPressed: _busy ? null : _signIn,
              child: const Text('Iniciar sesión')),
          TextButton(
              key: const ValueKey('password-reset-button'),
              onPressed: _busy
                  ? null
                  : () => _run(operation: 'enviar el correo de recuperación', () async {
                        if (_email.text.trim().isEmpty) {
                          return 'Falta el correo: escríbelo para recuperar la contraseña.';
                        }
                        final session =
                            await ref.read(sessionRepositoryProvider.future);
                        return (await session.sendPasswordReset(_email.text))
                            .fold((f) => f.message, (_) => null);
                      },
                          done: 'Si el correo tiene cuenta, llegará un enlace '
                              'para cambiar la contraseña.'),
              child: const Text('Olvidé mi contraseña')),
          // T-88: la política se lee antes de iniciar sesión.
          TextButton(
              key: const ValueKey('sign-in-privacy-policy'),
              onPressed: () => PrivacyPolicyPage.open(context),
              child: const Text('Política de privacidad')),
        ]),
      ]),
    );
  }

  void _signIn() => _run(operation: 'iniciar sesión', () async {
        final session = await ref.read(sessionRepositoryProvider.future);
        final result = await session.signIn(_email.text, _password.text);
        _password.clear();
        return result.fold((failure) => failure.message, (_) => null);
      });

  Widget _account(BuildContext context, Operator operator) {
    // T-149 (D3): el administrador es una cuenta de oficina. En la cabecera
    // conserva el distintivo Oro «Oficina» (T-131); aquí se lee completo.
    final role = operator.role != OperatorRole.office
        ? 'Muelle'
        : operator.authorized && operator.isAdmin
            ? 'Oficina · Administrador'
            : 'Oficina';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${operator.name} · $role', key: const ValueKey('account-name')),
      Text(operator.authorized
          ? 'Cuenta autorizada'
          : 'Cuenta sin autorizar: lo que registres espera a que el '
              'responsable la active.'),
      if (operator.cached) const Text('Sin conexión: datos guardados de la cuenta.'),
      const SizedBox(height: 8),
      if (operator.authorized && operator.isAdmin) ...[
        // T-149 (D4, RF-035): la entrada a la administración de cuentas. La
        // zona táctil es la del tema (48 dp) en las dos densidades.
        FilledButton.tonalIcon(
          key: const ValueKey('admin-accounts-button'),
          onPressed: _busy
              ? null
              : () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const AccountAdminPage())),
          icon: const Icon(Icons.manage_accounts),
          label: const Text('Administrar cuentas'),
        ),
        const SizedBox(height: 8),
      ],
      OutlinedButton(
        key: const ValueKey('sign-out-button'),
        onPressed: _busy
            ? null
            : () => _run(operation: 'cerrar la sesión', () async {
                  final session = await ref.read(sessionRepositoryProvider.future);
                  return (await session.signOut()).fold((f) => f.message, (_) => null);
                },
                    done: 'Sesión cerrada. Lo pendiente de esta cuenta espera a '
                        'que vuelva a iniciar sesión.'),
        child: const Text('Cerrar sesión'),
      ),
    ]);
  }

  Widget _activeOperation(BuildContext context, Operator? operator) {
    final operation = ref.watch(activeOperationProvider).value;
    if (operation == null) {
      return const Text('Abre un plano con su escala confirmada para ver su operación.');
    }
    final status = visibleSyncStatus(ref.watch(syncStatusProvider));
    final office = operator != null &&
        operator.authorized &&
        operator.role == OperatorRole.office;
    final sync = ref.watch(operationSyncProvider).value;
    // T-143 (O-139-1): el cierre que el motor vio en la nube cuenta aunque la
    // operación local todavía no se haya vuelto a leer.
    final closed = operationIsClosed(operation, status);
    // T-147, entrega 2, parte 2b (P5): un plan con una matrícula en más de
    // una celda no se publica; el botón queda apagado, con el motivo debajo.
    final repetidas = office && !operation.published
        ? ref.watch(publishRefusalProvider).value
        : null;
    // T-147, entrega 2, parte 2b (P8 a): la operación cerrada se sigue
    // viendo, solo para mirar, y desde aquí se empieza otra con sus planos.
    // El muelle no la empieza: se une a la que publique la oficina.
    final puedeEmpezar =
        operation.closed && operator?.role != OperatorRole.dock;
    final anterior = operation.closed
        ? null
        : (ref.watch(localOperationsProvider).value ?? const <Operation>[])
            .where((o) =>
                o.id != operation.id &&
                o.closed &&
                o.vesselName == operation.vesselName &&
                o.portOfCall == operation.portOfCall &&
                o.matchesVoyage(operation.voyageNumber) &&
                operation.createdAt.isAfter(o.closedAt!))
            .firstOrNull;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${operation.vesselName} · ${voyageNumberLabel(operation.voyageNumber)} · ${operation.portOfCall}'),
      Text(textoDeLaOperacionEnLaNube(operation, status),
          key: const ValueKey('cloud-operation-state')),
      if (anterior != null)
        Text(
            'Es una operación nueva: la anterior de esta escala se cerró el '
            '${fechaCorta(anterior.closedAt!)} y lo registrado se quedó en '
            'ella.',
            key: const ValueKey('previous-closed')),
      if (operation.closed)
        Text(
            puedeEmpezar
                ? 'Se sigue viendo, solo para mirar. Para trabajar esta '
                    'escala otra vez, empieza una operación nueva con sus '
                    'planos.'
                : 'Se sigue viendo, solo para mirar. Si la oficina publica '
                    'otra operación de esta escala, únete a ella desde '
                    '«Operaciones abiertas en la nube».',
            key: const ValueKey('closed-hint')),
      // T-130: las fuentes, con el viaje que declara un plan agregado.
      Text(fuentesDeLaOperacion(operation),
          key: const ValueKey('cloud-sources')),
      const SizedBox(height: 8),
      Text(syncStatusText(status), key: const ValueKey('cloud-sync-status')),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        if (office && !operation.published)
          FilledButton(
            key: const ValueKey('publish-button'),
            onPressed: _busy || sync == null || repetidas != null
                ? null
                : () => _publish(operation),
            child: const Text('Publicar operación'),
          ),
        if (puedeEmpezar)
          FilledButton(
            key: const ValueKey('new-operation-button'),
            onPressed: _busy ? null : () => _startNew(operation, office),
            child: const Text('Empezar una operación nueva'),
          ),
        if (office && operation.published && !closed)
          OutlinedButton(
            key: const ValueKey('close-operation-button'),
            onPressed: _busy || sync == null ? null : () => _close(operation),
            child: const Text('Cerrar operación'),
          ),
        // T-143: con la operación cerrada, reintentar se rechaza otra vez.
        if (operation.published && !closed && syncStatusNeedsAction(status))
          OutlinedButton(
            key: const ValueKey('retry-button'),
            onPressed: _busy || sync == null
                ? null
                : () => _run(operation: 'volver a intentar el envío', () async {
                      await sync.retry(operation.id);
                      return null;
                    }, done: 'Se volvió a intentar el envío.'),
            child: const Text('Reintentar'),
          ),
      ]),
      if (repetidas != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(repetidas, key: const ValueKey('publish-refusal')),
        ),
    ]);
  }

  Future<void> _publish(Operation operation) async {
    var kept = 0;
    const done = 'Operación publicada.';
    await _run(operation: 'publicar la operación', () async {
      // T-147, entrega 2, parte 2b (P5): se detiene antes de subir nada.
      final repetidas = await ref.read(publishRefusalProvider.future);
      if (repetidas != null) return repetidas;
      final profile = ref.read(voyageNotifierProvider.notifier).publishedProfile;
      if (profile == null) {
        return 'No hay un plano abierto con perfil de buque: abre el plano de la '
            'escala para publicarla con su perfil.';
      }
      final log = await ref.read(movementLogRepositoryProvider.future);
      kept = (await log.records(operation.id)).getOrElse(() => const []).length;
      final sync = await ref.read(operationSyncProvider.future);
      return (await sync.publish(operation, profile)).fold((f) => f.message, (_) {
        _changed();
        return null;
      });
    }, done: done);
    // Lo registrado antes de publicar no se sube (10.14), y la pantalla lo dice.
    if (kept > 0 && mounted && _message == done) {
      setState(() => _message = '$done $kept movimientos registrados antes de '
          'publicar se quedan en este dispositivo.');
    }
  }

  Future<void> _close(Operation operation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar la operación'),
        content: const Text('Los movimientos registrados después del cierre '
            'se rechazarán. No se puede volver a abrir.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              key: const ValueKey('close-operation-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Cerrar operación')),
        ],
      ),
    );
    if (confirmed != true) return;
    // T-143: el aviso del cierre es para quien no cerró.
    ref.read(operacionesCerradasAquiProvider.notifier).anotar(operation.id);
    await _run(operation: 'cerrar la operación', () async {
      final sync = await ref.read(operationSyncProvider.future);
      return (await sync.close(operation.id)).fold((f) => f.message, (_) {
        _changed();
        return null;
      });
    }, done: 'Operación cerrada.');
  }

  /// T-147, entrega 2, parte 2b (P8 a) · «Empezar una operación nueva»: con
  /// los planos de la cerrada, en este equipo y sin publicar.
  ///
  /// Con [fromList] se empieza desde la lista del final de la página, sin el
  /// plano de la cerrada a la vista: el aviso dice además cómo seguir.
  Future<void> _startNew(Operation closed, bool office,
      {bool fromList = false}) async {
    final planos = [
      for (final kind in const [
        OperationSourceKind.arrivalBaplie,
        OperationSourceKind.loadingBaplie
      ])
        if (closed.source(kind) case final source?)
          'el ${OperationSources.sourceName(kind)} («${source.fileName}»)'
    ].join(' y ');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('new-operation-dialog'),
        title: const Text('Empezar una operación nueva'),
        content: SingleChildScrollView(
          child: Text(
              'Empieza de cero con los planos de la operación cerrada: '
              '$planos. El listado de la agencia se importa de nuevo.\n\n'
              'Lo registrado se queda en la operación cerrada, que deja de '
              'verse en este equipo.',
              key: const ValueKey('new-operation-text')),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              key: const ValueKey('new-operation-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Empezar')),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(operation: 'empezar la operación nueva', () async {
      final log = await ref.read(movementLogRepositoryProvider.future);
      await OperationSources.startNew(log, closed);
      _changed();
      return null;
    },
        done: fromList
            ? 'Operación nueva, en este dispositivo. Abre o confirma su plano '
                'para trabajar en ella.'
            : office
                ? 'Operación nueva, en este dispositivo. Publícala para que el '
                    'muelle la reciba.'
                : 'Operación nueva, en este dispositivo.');
  }

  Widget _openOperations(BuildContext context) {
    final remote = ref.watch(openOperationsProvider);
    final local = ref.watch(localOperationsProvider).value ?? const [];
    return remote.when(
      loading: () => const Text('Buscando operaciones abiertas…'),
      error: (error, _) => const Text(
          'No se pudieron leer las operaciones abiertas de la nube: puede faltar '
          'la conexión o el permiso de la cuenta. Revisa la conexión y la cuenta.'),
      data: (operations) {
        if (operations.isEmpty) return const Text('No hay operaciones abiertas.');
        return Column(children: [
          for (final operation in operations)
            _openOperationTile(context, operation,
                local.where((o) => o.id == operation.id && o.published).firstOrNull),
        ]);
      },
    );
  }

  Widget _openOperationTile(
      BuildContext context, PublishedOperation remote, Operation? joined) {
    String label(OperationSourceKind kind) => switch (kind) {
          OperationSourceKind.arrivalBaplie => 'Abrir plano de llegada',
          OperationSourceKind.loadingBaplie => 'Abrir plan de carga',
          OperationSourceKind.exportList => '',
        };
    return Card(
      key: ValueKey('open-operation-${remote.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${remote.vesselName} · ${voyageNumberLabel(remote.voyageNumber)} · ${remote.portOfCall}',
              style: Theme.of(context).textTheme.titleSmall),
          Text(remote.sources.isEmpty
              ? 'Sin fuentes'
              : 'Fuentes: ${remote.sources.map((k) => switch (k) {
                    OperationSourceKind.arrivalBaplie => 'llegada',
                    OperationSourceKind.loadingBaplie => 'carga',
                    OperationSourceKind.exportList => 'listado',
                  }).join(', ')}'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (joined == null)
              FilledButton(
                key: ValueKey('join-${remote.id}'),
                onPressed: _busy ? null : () => _join(remote.id),
                child: const Text('Unirse'),
              )
            else
              for (final kind in [
                OperationSourceKind.arrivalBaplie,
                OperationSourceKind.loadingBaplie
              ])
                if (joined.source(kind) != null)
                  OutlinedButton(
                    key: ValueKey('open-${kind.wire}-${remote.id}'),
                    onPressed: _busy ? null : () => _open(joined, kind),
                    child: Text(label(kind)),
                  ),
          ]),
        ]),
      ),
    );
  }

  Future<void> _join(String id) => _run(operation: 'unirte a la operación', () async {
        final sync = await ref.read(operationSyncProvider.future);
        return (await sync.join(id)).fold((f) => f.message, (operation) {
          _changed();
          return null;
        });
      }, done: 'Te uniste a la operación. Abre su plano para trabajar.');

  Future<void> _open(Operation operation, OperationSourceKind kind) =>
      _run(operation: 'abrir la fuente publicada', () async {
        final error = await openOperationSource(ref, operation, kind);
        if (error == null && mounted) Navigator.of(context).pop();
        return error;
      });
}

/// T-130 · «Fuentes: llegada · carga (viaje M100N) · listado r1», o «Sin
/// fuentes»: lo que la operación tiene, con el viaje que declara un plan
/// agregado con otro número y la revisión del listado.
String fuentesDeLaOperacion(Operation operation) {
  final partes = <String>[];
  for (final kind in OperationSourceKind.values) {
    final source = operation.source(kind);
    if (source == null) continue;
    final nombre = switch (kind) {
      OperationSourceKind.arrivalBaplie => 'llegada',
      OperationSourceKind.loadingBaplie => 'carga',
      OperationSourceKind.exportList => 'listado',
    };
    partes.add('$nombre'
        '${source.voyage == null ? '' : ' (viaje ${source.voyage})'}'
        '${source.revision == null ? '' : ' r${source.revision}'}');
  }
  return partes.isEmpty ? 'Sin fuentes' : 'Fuentes: ${partes.join(' · ')}';
}

/// T-112: lectura que terminó sin el viaje y sin un motivo.
const _sourceNotOpened = 'No se abrió la fuente publicada: la lectura terminó sin '
    'el viaje ni un motivo. Inténtalo de nuevo y, si se repite, avisa al responsable.';

/// T-79 · Abre una fuente publicada como si fuera el archivo: con el perfil
/// de buque que publicó la oficina y la escala de la operación, sin pedir la
/// geometría otra vez.
Future<String?> openOperationSource(
    WidgetRef ref, Operation operation, OperationSourceKind kind) async {
  final source = operation.source(kind);
  if (source == null) {
    return 'La operación no tiene esa fuente: la oficina no la publicó. Abre otra '
        'fuente o pide a la oficina que la publique.';
  }
  final profile = operation.profile;
  if (profile != null) {
    final local = await ref.read(localVesselRepositoryProvider.future);
    final saved = await local.saveProfile(profile, nameMatchConfirmed: true);
    final error = saved.fold<String?>(vesselFailureMessage, (_) => null);
    if (error != null) return error;
    ref.invalidate(savedVesselProfilesProvider);
  }
  final notifier = ref.read(voyageNotifierProvider.notifier);
  var result =
      await notifier.parseBaplieContent(source.content, fileName: source.fileName);
  if (!result.success) return result.errorMessage ?? _sourceNotOpened;
  if (result.needsIdentity) {
    final match =
        notifier.identityCandidates.where((p) => p.key == profile?.key).firstOrNull;
    result = await notifier.resolveIdentity(match);
    if (!result.success) return result.errorMessage ?? _sourceNotOpened;
  }
  if (result.needsGeometry) {
    final draft = notifier.currentProfile;
    final baseGeometry = (profile ?? draft!).geometry;
    final pendingPositions = notifier.pendingVoyage?.stowagePositions;
    final effectiveGeometry = pendingPositions == null
        ? baseGeometry
        : baseGeometry.expandToCover(pendingPositions);
    return notifier.confirmGeometry(
      effectiveGeometry,
      portOfCall: operation.portOfCall,
      sourceKind: kind,
      reeferSlots: profile?.reeferSlots,
      reeferSlotsOrigin: profile?.reeferSlotsOrigin,
    );
  }
  return null;
}
