import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/design.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/fecha_corta.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/session_repository.dart';
import '../formatters/vessel_error_message.dart';
import '../providers/account_admin_providers.dart';
import '../providers/sync_providers.dart';
import '../widgets/avisos_del_viaje.dart';

/// T-149 (RF-035; 10.181, D3 y D4) · El rol como lo lee el administrador.
String etiquetaDeRol(AccountRole role) => switch (role) {
      AccountRole.dock => 'Muelle',
      AccountRole.office => 'Oficina',
      AccountRole.admin => 'Administrador',
    };

/// Qué puede hacer cada rol, para quien no es del rubro (10.114).
String descripcionDeRol(AccountRole role) => switch (role) {
      AccountRole.dock =>
        'El muelle registra movimientos y se une a las operaciones que publica '
            'la oficina.',
      AccountRole.office =>
        'La oficina publica y cierra operaciones, aprueba cambios y asigna '
            'colores de puerto.',
      AccountRole.admin =>
        'Hace lo mismo que la oficina y además administra cuentas.',
    };

/// Los filtros rápidos de la lista.
enum FiltroDeCuentas { todas, activas, desactivadas }

String _etiquetaDeFiltro(FiltroDeCuentas filtro) => switch (filtro) {
      FiltroDeCuentas.todas => 'Todas',
      FiltroDeCuentas.activas => 'Activas',
      FiltroDeCuentas.desactivadas => 'Desactivadas',
    };

String _cuenta(int n, String singular, String plural) =>
    '$n ${n == 1 ? singular : plural}';

/// El UID abreviado, para reconocerlo sin llenar la tarjeta. El botón copia
/// el entero.
String resumenDelUid(String uid) => uid.length <= 12
    ? uid
    : '${uid.substring(0, 8)}…${uid.substring(uid.length - 4)}';

/// «Siempre queda uno»: el recordatorio cuando el cambio deja uno o ningún
/// administrador activo además de quien lo hace.
String _avisoDePocosAdministradores(int restantes) => 'Atención: después de '
    'este cambio ${restantes == 1 ? 'queda 1 administrador activo' : 'quedan $restantes administradores activos'}. '
    'Siempre debe quedar al menos uno, porque solo un administrador puede '
    'activar cuentas y autorizar otras nuevas. Si no queda ninguno, la '
    'recuperación es desde Firebase Console.';

int _administradoresActivos(List<AuthorizedAccount> cuentas) =>
    cuentas.where((c) => c.active && c.isAdmin).length;

String _nombreDe(AuthorizedAccount cuenta) =>
    cuenta.name.trim().isEmpty ? 'Sin nombre' : cuenta.name.trim();

/// T-149 (RF-035; 10.181) · La administración de cuentas: quien entra en
/// BayStream con la nube, con qué rol y si está activa.
///
/// - Solo la abre una sesión de administrador autorizada. Si mientras se usa
///   la sesión pierde `authorized` o `isAdmin`, se cierra lo que estuviera
///   abierto y queda este estado bloqueado, con «Volver».
/// - En la propia cuenta solo se cambia el nombre: nadie se desactiva ni se
///   quita el rol de administrador, para que siempre quede uno.
/// - Nunca pide correos ni contraseñas: los usuarios se crean en Firebase
///   Console y aquí se autoriza su UID. Todos los avisos van por
///   [avisoDelViaje].
class AccountAdminPage extends ConsumerStatefulWidget {
  const AccountAdminPage({super.key});

  @override
  ConsumerState<AccountAdminPage> createState() => _AccountAdminPageState();
}

class _AccountAdminPageState extends ConsumerState<AccountAdminPage> {
  FiltroDeCuentas _filtro = FiltroDeCuentas.todas;
  bool _busy = false;
  bool _dialogoAbierto = false;

  static bool _administra(Operator? operator) =>
      operator != null && operator.authorized && operator.isAdmin;

  /// Abre un diálogo y anota que está abierto, para cerrarlo si la sesión
  /// pierde el acceso mientras tanto.
  Future<T?> _conDialogo<T>(Future<T?> Function() abrir) async {
    _dialogoAbierto = true;
    try {
      return await abrir();
    } finally {
      _dialogoAbierto = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Operator?>>(operatorProvider, (_, siguiente) {
      if (_administra(siguiente.value) || !_dialogoAbierto) return;
      // Perdió el acceso con un diálogo abierto: nada de lo que confirme ahí
      // se puede guardar. Se cierra en el cuadro siguiente y queda el estado
      // bloqueado, que dice por qué.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_dialogoAbierto) return;
        if (_administra(ref.read(operatorProvider).value)) return;
        Navigator.of(context, rootNavigator: true).maybePop();
      });
    });
    final operator = ref.watch(operatorProvider).value;
    return Scaffold(
      // Como la Política de privacidad: a letra 2.0 se reduce, no se corta.
      appBar: AppBar(
          title: const FittedBox(
              fit: BoxFit.scaleDown, child: Text('Administrar cuentas'))),
      body: operator != null && operator.authorized && operator.isAdmin
          ? _lista(context, operator)
          : _bloqueada(context, operator),
    );
  }

  Widget _lista(BuildContext context, Operator admin) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final textos = tema.textTheme;
    final medidas = BsMedidas.de(context);
    final suave = textos.bodyMedium?.copyWith(color: esquema.onSurfaceVariant);

    final cuentasAsync = ref.watch(accountsProvider);
    final cuentas = cuentasAsync.value ?? const <AuthorizedAccount>[];
    final activas = cuentas.where((c) => c.active).length;
    final desactivadas = cuentas.length - activas;
    final visibles = switch (_filtro) {
      FiltroDeCuentas.todas => cuentas,
      FiltroDeCuentas.activas =>
        cuentas.where((c) => c.active).toList(),
      FiltroDeCuentas.desactivadas =>
        cuentas.where((c) => !c.active).toList(),
    };

    final Widget contenido;
    // El fallo se mira antes que la carga: una lectura que falla a la primera
    // no trae valor, y si no se mirara aquí se quedaría en «Leyendo…» para
    // siempre, sin llegar al «Reintentar».
    if (cuentasAsync.hasError) {
      final error = cuentasAsync.error;
      contenido = Padding(
        key: const ValueKey('accounts-error'),
        padding: EdgeInsets.only(top: medidas.espacioM),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(error is Failure
              ? error.message
              : 'No se pudieron leer las cuentas. Revisa la conexión y vuelve '
                  'a intentar.'),
          SizedBox(height: medidas.espacioS),
          OutlinedButton(
            key: const ValueKey('accounts-retry'),
            onPressed: () => ref.invalidate(accountsProvider),
            child: const Text('Reintentar'),
          ),
        ]),
      );
    } else if (!cuentasAsync.hasValue) {
      contenido = Padding(
        padding: EdgeInsets.only(top: medidas.espacioM),
        child: const Text('Leyendo las cuentas…', key: ValueKey('accounts-loading')),
      );
    } else if (visibles.isEmpty) {
      contenido = Padding(
        key: const ValueKey('accounts-empty'),
        padding: EdgeInsets.only(top: medidas.espacioM),
        child: Text(cuentas.isEmpty
            ? 'Todavía no hay cuentas en la lista. Autoriza la primera con su UID.'
            : _filtro == FiltroDeCuentas.activas
                ? 'No hay cuentas activas.'
                : 'No hay cuentas desactivadas.'),
      );
    } else {
      contenido = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final cuenta in visibles)
          Padding(
            padding: EdgeInsets.only(bottom: medidas.espacioM),
            child: _TarjetaDeCuenta(
              cuenta: cuenta,
              propia: cuenta.uid == admin.uid,
              ocupado: _busy,
              autorDelUltimoCambio: cuenta.updatedBy == null
                  ? null
                  : cuentas
                      .where((c) => c.uid == cuenta.updatedBy)
                      .map((c) => _nombreDe(c))
                      .firstOrNull,
              onCopiarUid: () => _copiarUid(cuenta),
              onEditar: () => _editar(cuenta, cuentas: cuentas),
              onCambiarEstado: () => _cambiarEstado(cuenta, cuentas: cuentas),
            ),
          ),
      ]);
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: ListView(
          key: const ValueKey('accounts-list'),
          padding: EdgeInsets.all(medidas.espacioL),
          children: [
            Text(
              'Quiénes pueden entrar a BayStream con la nube. Para dar acceso a '
              'una cuenta nueva, créala primero en Firebase Console '
              '(Authentication) y regístrala aquí con su UID.',
              key: const ValueKey('accounts-intro'),
              style: suave,
            ),
            SizedBox(height: medidas.espacioM),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                key: const ValueKey('account-authorize-button'),
                onPressed: _busy ? null : _autorizar,
                icon: const Icon(Icons.person_add),
                label: const Text('Autorizar cuenta'),
              ),
            ),
            SizedBox(height: medidas.espacioL),
            Wrap(
              spacing: medidas.espacioS,
              runSpacing: medidas.espacioXs,
              children: [
                for (final filtro in FiltroDeCuentas.values)
                  ChoiceChip(
                    key: ValueKey('account-filter-${filtro.name}'),
                    label: Text(_etiquetaDeFiltro(filtro)),
                    selected: _filtro == filtro,
                    onSelected: (_) => setState(() => _filtro = filtro),
                  ),
              ],
            ),
            SizedBox(height: medidas.espacioS),
            Text(
              '${_cuenta(activas, 'activa', 'activas')} · '
              '${_cuenta(desactivadas, 'desactivada', 'desactivadas')}',
              key: const ValueKey('accounts-count'),
            ),
            if (_filtro != FiltroDeCuentas.todas)
              Padding(
                padding: EdgeInsets.only(top: medidas.espacioXs),
                child: Text(
                  'Se ven ${_cuenta(visibles.length, 'cuenta', 'cuentas')} de '
                  '${cuentas.length}.',
                  key: const ValueKey('accounts-shown'),
                  style: textos.bodySmall?.copyWith(color: esquema.onSurfaceVariant),
                ),
              ),
            contenido,
          ],
        ),
      ),
    );
  }

  Widget _bloqueada(BuildContext context, Operator? operator) {
    final esquema = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final medidas = BsMedidas.de(context);
    final texto = switch (operator) {
      null => 'La sesión se cerró. Para administrar cuentas, vuelve a iniciar '
          'sesión con una cuenta de administrador.',
      final Operator cuenta when !cuenta.authorized =>
        'Tu cuenta está desactivada. Se cerró la administración de cuentas: lo '
            'que registres se queda solo en este equipo hasta que el '
            'responsable la reactive. Pídele al responsable que la reactive.',
      _ => 'Esta cuenta ya no es administradora: otro administrador le quitó '
          'el rol. Se cerró la administración de cuentas; para recuperarlo, '
          'pídeselo a otro administrador.',
    };
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(medidas.espacioL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
                child: Icon(Icons.lock,
                    size: 48, color: esquema.onSurfaceVariant)),
            SizedBox(height: medidas.espacioM),
            Text(
              'Administración de cuentas cerrada',
              key: const ValueKey('account-blocked-title'),
              textAlign: TextAlign.center,
              style: textos.titleMedium,
            ),
            SizedBox(height: medidas.espacioS),
            Text(
              texto,
              key: const ValueKey('account-blocked-text'),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: medidas.espacioL),
            FilledButton(
              key: const ValueKey('account-blocked-back'),
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }

  /// Ejecuta una escritura y avisa cómo fue, por el aviso del viaje.
  Future<void> _run(
    Future<Either<Failure, void>> Function() action, {
    required String operation,
    required String done,
    required String corto,
  }) async {
    setState(() => _busy = true);
    String? error;
    try {
      (await action()).fold((failure) => error = failure.message, (_) {});
    } catch (failure, stack) {
      error = vesselErrorMessage(failure, stack, operation);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    // Si mientras tanto perdió el acceso, la pantalla bloqueada ya lo dice.
    if (!_administra(ref.read(operatorProvider).value)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      error == null
          ? avisoDelViaje(texto: done, corto: corto)
          : avisoDelViaje(
              texto: error!,
              corto: 'No se guardó el cambio.',
              fondo: Theme.of(context).colorScheme.error,
            ),
    );
  }

  Future<void> _copiarUid(AuthorizedAccount cuenta) async {
    final nombre = _nombreDe(cuenta);
    try {
      await Clipboard.setData(ClipboardData(text: cuenta.uid));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(avisoDelViaje(
          texto: 'No se pudo copiar el UID de $nombre. Inténtalo de nuevo.',
          corto: 'No se copió el UID.',
          fondo: Theme.of(context).colorScheme.error));
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(avisoDelViaje(
        texto: 'UID de $nombre copiado.', corto: 'UID copiado.'));
  }

  Future<void> _autorizar() async {
    final repo = await ref.read(accountAdminRepositoryProvider.future);
    final uidPropio = ref.read(operatorProvider).value?.uid;
    if (!mounted) return;
    final datos = await _conDialogo(() => showDialog<
            ({String uid, String name, AccountRole role, bool active})>(
        context: context,
        builder: (_) => _DialogoDeAutorizar(uidPropio: uidPropio)));
    if (datos == null || !mounted) return;
    await _run(
      () => repo.authorizeAccount(
          uid: datos.uid,
          name: datos.name,
          role: datos.role.operatorRole,
          isAdmin: datos.role.isAdmin,
          active: datos.active),
      operation: 'autorizar la cuenta',
      done: datos.active
          ? 'Cuenta autorizada: ${datos.name} ya puede entrar.'
          : 'Cuenta registrada: ${datos.name} queda desactivada hasta que la '
              'actives.',
      corto: datos.active ? 'Cuenta autorizada.' : 'Cuenta registrada.',
    );
  }

  Future<void> _editar(AuthorizedAccount cuenta,
      {required List<AuthorizedAccount> cuentas}) async {
    final repo = await ref.read(accountAdminRepositoryProvider.future);
    final propia = cuenta.uid == ref.read(operatorProvider).value?.uid;
    if (!mounted) return;
    final cambio = await _conDialogo(() =>
        showDialog<({String name, AccountRole role})>(
            context: context,
            builder: (_) =>
                _DialogoDeEditar(cuenta: cuenta, propia: propia)));
    if (cambio == null || !mounted) return;
    final siguiente = AuthorizedAccount(
      uid: cuenta.uid,
      name: cambio.name,
      role: cambio.role.operatorRole,
      active: cuenta.active,
      isAdmin: cambio.role.isAdmin,
      updatedAt: cuenta.updatedAt,
      updatedBy: cuenta.updatedBy,
    );
    if (siguiente == cuenta) return;
    // Degradar a otro administrador activo pide la confirmación reforzada.
    final degrada = cuenta.active &&
        cuenta.isAdmin &&
        !cambio.role.isAdmin &&
        !propia &&
        _administradoresActivos(cuentas) <= 2;
    if (degrada) {
      final nombre = _nombreDe(cuenta);
      final ok = await _confirmar(
        titulo: '¿Quitar el rol de administrador a $nombre?',
        texto: 'Al pasar a ${etiquetaDeRol(cambio.role)}, $nombre ya no podrá '
            'autorizar ni activar cuentas; sus demás permisos son los de ese '
            'rol.',
        reforzada: _avisoDePocosAdministradores(_administradoresActivos(cuentas) - 1),
        accion: 'Quitar el rol',
      );
      if (!ok || !mounted) return;
    }
    await _run(
      () => repo.updateAccount(siguiente),
      operation: 'guardar la cuenta',
      done: 'Cuenta guardada: ${siguiente.name} · ${etiquetaDeRol(siguiente.accountRole)}.',
      corto: 'Cuenta guardada.',
    );
  }

  Future<void> _cambiarEstado(AuthorizedAccount cuenta,
      {required List<AuthorizedAccount> cuentas}) async {
    final desactivar = cuenta.active;
    final propia = cuenta.uid == ref.read(operatorProvider).value?.uid;
    final nombre = _nombreDe(cuenta);
    // Desactivar a otro administrador activo pide la confirmación reforzada.
    final activos = _administradoresActivos(cuentas);
    final reforzada =
        desactivar && cuenta.isAdmin && !propia && activos <= 2;
    final ok = await _confirmar(
      titulo: desactivar
          ? (reforzada ? '¿Desactivar al administrador $nombre?' : '¿Desactivar a $nombre?')
          : '¿Activar a $nombre?',
      texto: desactivar
          ? 'Al desactivar a $nombre, su equipo dejará de sincronizar en tiempo '
              'real. Sus movimientos locales no se borran.'
          : 'Al activar a $nombre, su equipo vuelve a sincronizar en tiempo '
              'real y envía los movimientos que tenía pendientes.',
      reforzada: reforzada ? _avisoDePocosAdministradores(activos - 1) : null,
      accion: desactivar ? 'Desactivar' : 'Activar',
    );
    if (!ok || !mounted) return;
    final repo = await ref.read(accountAdminRepositoryProvider.future);
    await _run(
      () => repo.updateAccount(AuthorizedAccount(
          uid: cuenta.uid,
          name: cuenta.name,
          role: cuenta.role,
          active: !desactivar,
          isAdmin: cuenta.isAdmin,
          updatedAt: cuenta.updatedAt,
          updatedBy: cuenta.updatedBy)),
      operation: desactivar ? 'desactivar la cuenta' : 'activar la cuenta',
      done: desactivar
          ? '$nombre está desactivada: su equipo deja de sincronizar en tiempo '
              'real y sus movimientos locales no se borran.'
          : '$nombre está activa: su equipo vuelve a sincronizar en tiempo real.',
      corto: desactivar ? 'Cuenta desactivada.' : 'Cuenta activada.',
    );
  }

  /// Un diálogo de confirmación. Con [reforzada], el recordatorio de que
  /// siempre debe quedar un administrador activo.
  Future<bool> _confirmar({
    required String titulo,
    required String texto,
    required String accion,
    String? reforzada,
  }) async {
    final confirmado = await _conDialogo(() => showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            key: const ValueKey('account-confirm-dialog'),
            scrollable: true,
            title: Text(titulo, key: const ValueKey('account-confirm-title')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texto, key: const ValueKey('account-confirm-text')),
                if (reforzada != null) ...[
                  SizedBox(height: BsMedidas.de(dialogContext).espacioM),
                  Text(reforzada,
                      key: const ValueKey('account-confirm-reinforced'),
                      style: Theme.of(dialogContext)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                              color: Theme.of(dialogContext).colorScheme.error,
                              fontWeight: FontWeight.w600)),
                ],
              ],
            ),
            actions: [
              TextButton(
                key: const ValueKey('account-confirm-cancel'),
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                key: ValueKey(reforzada != null
                    ? 'account-confirm-reinforced-ok'
                    : 'account-confirm-ok'),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(accion),
              ),
            ],
          ),
        ));
    return confirmado == true;
  }
}

/// Una cuenta de la lista: nombre, rol, estado con icono y texto, el UID
/// abreviado con su botón de copiar, y lo que se puede hacer con ella.
class _TarjetaDeCuenta extends StatelessWidget {
  const _TarjetaDeCuenta({
    required this.cuenta,
    required this.propia,
    required this.ocupado,
    required this.autorDelUltimoCambio,
    required this.onCopiarUid,
    required this.onEditar,
    required this.onCambiarEstado,
  });

  final AuthorizedAccount cuenta;
  final bool propia;
  final bool ocupado;
  final String? autorDelUltimoCambio;
  final VoidCallback onCopiarUid;
  final VoidCallback onEditar;
  final VoidCallback onCambiarEstado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final textos = tema.textTheme;
    final medidas = BsMedidas.de(context);
    final mono = tema.extension<BsTextos>()?.datoMono ?? textos.bodyMedium;
    final suave = textos.bodySmall?.copyWith(color: esquema.onSurfaceVariant);
    final rol = cuenta.accountRole;
    final nombre = _nombreDe(cuenta);
    final uid = cuenta.uid;
    final actualizar = cuenta.updatedAt;
    final autor = autorDelUltimoCambio;

    return Card(
      key: ValueKey('account-card-$uid'),
      child: Padding(
        padding: EdgeInsets.all(medidas.espacioM),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(
            spacing: medidas.espacioS,
            runSpacing: medidas.espacioXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ExcludeSemantics(
                  child: Icon(_iconoDeRol(rol), color: esquema.primary)),
              Text(nombre, style: textos.titleSmall),
              if (propia)
                const Chip(
                  key: ValueKey('account-own-chip'),
                  visualDensity: VisualDensity.compact,
                  avatar: ExcludeSemantics(
                      child: Icon(Icons.person, size: 18)),
                  label: Text('Tu cuenta'),
                ),
            ],
          ),
          SizedBox(height: medidas.espacioXs),
          Text('Rol: ${etiquetaDeRol(rol)}', key: ValueKey('account-role-$uid')),
          SizedBox(height: medidas.espacioXs),
          Row(children: [
            ExcludeSemantics(
              child: Icon(
                  cuenta.active ? Icons.check_circle : Icons.block,
                  size: 18,
                  color: cuenta.active
                      ? esquema.primary
                      : esquema.onSurfaceVariant),
            ),
            SizedBox(width: medidas.espacioS),
            Flexible(
                child: Text(cuenta.active ? 'Activa' : 'Desactivada',
                    key: ValueKey('account-state-$uid'))),
          ]),
          SizedBox(height: medidas.espacioS),
          Wrap(
            spacing: medidas.espacioS,
            runSpacing: medidas.espacioXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('UID', style: suave),
              Text(resumenDelUid(uid),
                  key: ValueKey('account-uid-$uid'), style: mono),
              IconButton(
                key: ValueKey('account-copy-uid-$uid'),
                tooltip: 'Copiar UID de $nombre',
                onPressed: ocupado ? null : onCopiarUid,
                icon: const Icon(Icons.copy),
              ),
            ],
          ),
          if (actualizar != null)
            Text(
              'Último cambio: ${fechaCorta(actualizar)}'
              '${autor == null ? '' : ' · por $autor'}',
              key: ValueKey('account-updated-$uid'),
              style: suave,
            ),
          SizedBox(height: medidas.espacioS),
          Wrap(
            spacing: medidas.espacioS,
            runSpacing: medidas.espacioXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton(
                key: ValueKey('account-edit-$uid'),
                onPressed: ocupado ? null : onEditar,
                child: const Text('Editar'),
              ),
              if (cuenta.active)
                OutlinedButton(
                  key: ValueKey('account-deactivate-$uid'),
                  // En la propia cuenta no se puede: la regla se explica abajo.
                  onPressed: ocupado || propia ? null : onCambiarEstado,
                  child: const Text('Desactivar'),
                )
              else
                FilledButton.tonal(
                  key: ValueKey('account-activate-$uid'),
                  onPressed: ocupado ? null : onCambiarEstado,
                  child: const Text('Activar'),
                ),
            ],
          ),
          if (propia) ...[
            SizedBox(height: medidas.espacioS),
            Text(
              'Tu cuenta: puedes cambiar tu nombre, pero no desactivarte ni '
              'quitarte el rol de administrador. Así siempre queda alguien que '
              'pueda administrar las cuentas.',
              key: const ValueKey('account-own-note'),
              style: suave,
            ),
          ],
        ]),
      ),
    );
  }

  // Los genéricos van rellenos, junto a los del paquete (13.11, regla 2).
  static IconData _iconoDeRol(AccountRole rol) => switch (rol) {
        AccountRole.dock => BsIconos.muelle,
        AccountRole.office => BsIconos.oficina,
        AccountRole.admin => Icons.admin_panel_settings,
      };
}

/// Los tres roles como chips de una sola elección, con lo que puede hacer el
/// elegido. Con [onChanged] nulo no se cambia y se lee deshabilitado.
class _SelectorDeRol extends StatelessWidget {
  const _SelectorDeRol({
    required this.prefijo,
    required this.value,
    required this.onChanged,
  });

  final String prefijo;
  final AccountRole value;
  final ValueChanged<AccountRole>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final medidas = BsMedidas.de(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Rol', style: tema.textTheme.labelLarge),
      SizedBox(height: medidas.espacioXs),
      Wrap(
        spacing: medidas.espacioS,
        runSpacing: medidas.espacioXs,
        children: [
          for (final rol in AccountRole.values)
            ChoiceChip(
              key: ValueKey('$prefijo-role-${rol.name}'),
              label: Text(etiquetaDeRol(rol)),
              selected: value == rol,
              onSelected: onChanged == null ? null : (_) => onChanged!(rol),
            ),
        ],
      ),
      SizedBox(height: medidas.espacioXs),
      Text(descripcionDeRol(value),
          key: ValueKey('$prefijo-role-description'),
          style: tema.textTheme.bodySmall
              ?.copyWith(color: tema.colorScheme.onSurfaceVariant)),
    ]);
  }
}

/// «Autorizar cuenta»: el UID que se copió de Firebase Console, el nombre, el
/// rol y si nace activa. Valida al escribir; «Autorizar» solo se enciende con
/// todo válido.
class _DialogoDeAutorizar extends StatefulWidget {
  const _DialogoDeAutorizar({required this.uidPropio});

  /// El UID de quien administra: el propio documento ya existe.
  final String? uidPropio;

  @override
  State<_DialogoDeAutorizar> createState() => _DialogoDeAutorizarState();
}

class _DialogoDeAutorizarState extends State<_DialogoDeAutorizar> {
  final _uid = TextEditingController();
  final _nombre = TextEditingController();
  AccountRole _rol = AccountRole.dock;
  bool _activa = true;
  bool _tocado = false;

  @override
  void dispose() {
    _uid.dispose();
    _nombre.dispose();
    super.dispose();
  }

  String? get _errorDelUid {
    final problema = uidProblem(_uid.text);
    if (problema != null) return problema;
    if (widget.uidPropio != null && _uid.text.trim() == widget.uidPropio) {
      return 'Ese es tu UID: tu propia cuenta ya está autorizada. Para cambiar '
          'su nombre, edítala desde la lista.';
    }
    return null;
  }

  String? get _errorDelNombre => nameProblem(_nombre.text);

  bool get _valido => _errorDelUid == null && _errorDelNombre == null;

  void _enviar() {
    setState(() => _tocado = true);
    if (!_valido) return;
    Navigator.of(context).pop((
      uid: _uid.text.trim(),
      name: _nombre.text.trim(),
      role: _rol,
      active: _activa,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final medidas = BsMedidas.de(context);
    final mono = tema.extension<BsTextos>()?.datoMono ?? tema.textTheme.bodyMedium;
    final errorDelUid = _errorDelUid;
    final errorDelNombre = _errorDelNombre;
    // El motivo aparece al escribir o al intentar guardar, no antes.
    final mostrar = _tocado || _uid.text.trim().isNotEmpty;

    return AlertDialog(
      key: const ValueKey('authorize-dialog'),
      scrollable: true,
      title: const Text('Autorizar cuenta'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // El límite del plan Spark: sin Cloud Functions, el usuario se crea
          // en la consola y aquí solo se autoriza su UID.
          Text(
            'Crea primero el usuario con correo y contraseña en Firebase Console '
            '(Authentication), copia su UID y regístralo aquí para darle acceso.',
            key: const ValueKey('authorize-note'),
            style: tema.textTheme.bodyMedium
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
          SizedBox(height: medidas.espacioM),
          TextField(
            key: const ValueKey('authorize-uid'),
            controller: _uid,
            autofocus: true,
            style: mono,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.none,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'UID',
              hintText: 'Pégalo desde Firebase Console',
              helperText: 'De 4 a 128 caracteres: letras, números y «_», «.», '
                  '«:» o «-».',
              errorText: mostrar ? errorDelUid : null,
              errorMaxLines: 6,
            ),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: medidas.espacioM),
          TextField(
            key: const ValueKey('authorize-name'),
            controller: _nombre,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nombre visible',
              helperText: 'De 1 a 80 caracteres: es lo que firma lo que registre.',
              errorText: _tocado || _nombre.text.trim().isNotEmpty
                  ? errorDelNombre
                  : null,
              errorMaxLines: 4,
            ),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: medidas.espacioM),
          _SelectorDeRol(
            prefijo: 'authorize',
            value: _rol,
            onChanged: (rol) => setState(() => _rol = rol),
          ),
          SizedBox(height: medidas.espacioXs),
          SwitchListTile(
            key: const ValueKey('authorize-active'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Activa'),
            subtitle: Text(_activa
                ? 'Entra y sincroniza desde el primer momento.'
                : 'Queda registrada, pero sin acceso hasta que la actives.'),
            value: _activa,
            onChanged: (valor) => setState(() => _activa = valor),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('authorize-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('authorize-save'),
          onPressed: _valido ? _enviar : null,
          child: const Text('Autorizar'),
        ),
      ],
    );
  }
}

/// «Editar cuenta»: el nombre y el rol. En la propia cuenta el rol no se
/// cambia, y se dice por qué.
class _DialogoDeEditar extends StatefulWidget {
  const _DialogoDeEditar({required this.cuenta, required this.propia});

  final AuthorizedAccount cuenta;
  final bool propia;

  @override
  State<_DialogoDeEditar> createState() => _DialogoDeEditarState();
}

class _DialogoDeEditarState extends State<_DialogoDeEditar> {
  late final _nombre =
      TextEditingController(text: _nombreDe(widget.cuenta));
  bool _tocado = false;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  String? get _error => nameProblem(_nombre.text);

  bool get _valido => _error == null && _nombre.text.trim().isNotEmpty;

  void _enviar() {
    setState(() => _tocado = true);
    if (!_valido) return;
    Navigator.of(context).pop((
      name: _nombre.text.trim(),
      role: widget.propia ? widget.cuenta.accountRole : _rol,
    ));
  }

  late AccountRole _rol = widget.cuenta.accountRole;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final medidas = BsMedidas.de(context);
    return AlertDialog(
      key: const ValueKey('edit-dialog'),
      scrollable: true,
      title: const Text('Editar cuenta'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.propia)
            Padding(
              padding: EdgeInsets.only(bottom: medidas.espacioM),
              child: Text(
                'En tu propia cuenta solo puedes cambiar el nombre: un '
                'administrador no puede desactivarse ni quitarse el rol, para '
                'que siempre quede al menos un administrador activo.',
                key: const ValueKey('edit-own-note'),
                style: tema.textTheme.bodyMedium
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
            ),
          TextField(
            key: const ValueKey('edit-name'),
            controller: _nombre,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nombre visible',
              helperText: 'De 1 a 80 caracteres.',
              errorText: _tocado || _nombre.text.trim().isNotEmpty ? _error : null,
              errorMaxLines: 4,
            ),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: medidas.espacioM),
          _SelectorDeRol(
            prefijo: 'edit',
            value: _rol,
            onChanged: widget.propia ? null : (rol) => setState(() => _rol = rol),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('edit-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('edit-save'),
          onPressed: _valido ? _enviar : null,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
