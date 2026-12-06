import 'dart:async';

import 'package:file_picker/file_picker.dart';
import '../../../../core/errors/failures.dart';
import '../formatters/consulta_de_busqueda.dart' show CargaEspecial;
import '../formatters/vessel_error_message.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/vessel_repository_impl.dart';
import '../../data/services/baplie_parser_service.dart';
import '../../domain/entities/entities.dart';
import '../../domain/services/current_profile_parameters.dart';
import '../../domain/repositories/operation_sync_repository.dart'
    show OperationSyncRepository;
import '../../domain/services/operation_sources.dart';
import 'movement_log_provider.dart';
import 'plan_attach_provider.dart';
import 'sync_providers.dart' show operationSyncProvider, operatorProvider;
import 'voyage_ui_state.dart' show PreviewReason;
import '../../domain/repositories/vessel_repository.dart';
import '../../domain/repositories/local_vessel_repository.dart';
import '../../data/repositories/local_vessel_repository_factory.dart';

/// Una instancia compartida por la aplicación. La presentación usa el contrato.
final localVesselRepositoryProvider =
    FutureProvider<LocalVesselRepository>((ref) async {
  var disposed = false;
  LocalVesselRepository? repository;
  ref.onDispose(() {
    disposed = true;
    if (repository != null) unawaited(repository.close());
  });
  repository = await openLocalVesselRepository();
  if (disposed) await repository.close();
  return repository;
});

final savedVesselProfilesProvider =
    FutureProvider<List<VesselProfile>>((ref) async {
  final local = await ref.watch(localVesselRepositoryProvider.future);
  return (await local.getAllProfiles()).fold(
      (failure) => throw VesselOperationFailure(failure),
      (profiles) => profiles);
});

final recentVoyagesProvider = FutureProvider<List<VesselVoyage>>((ref) async {
  final local = await ref.watch(localVesselRepositoryProvider.future);
  return (await local.getAllVoyages()).fold(
      (failure) => throw VesselOperationFailure(failure), (voyages) => voyages);
});

/// Provider del servicio de parsing BAPLIE
final baplieParserServiceProvider = Provider<BaplieParserService>((ref) {
  return BaplieParserService();
});

/// Provider del repositorio de buques
final vesselRepositoryProvider = Provider<VesselRepository>((ref) {
  final parserService = ref.watch(baplieParserServiceProvider);
  return VesselRepositoryImpl(parserService: parserService);
});

/// Provider del viaje actual - maneja estado async manualmente
final voyageNotifierProvider =
    NotifierProvider<VoyageNotifier, AsyncValue<VesselVoyage?>>(
  VoyageNotifier.new,
);

/// Resultado de la operación de carga de archivo
class LoadFileResult {
  final bool success;
  final String? fileName;
  final String? errorMessage;

  /// El archivo se parseó pero el viaje quedó pendiente de que el usuario
  /// confirme la geometría del buque. Todavía no hay nada publicado.
  final bool needsGeometry;
  final bool needsIdentity;

  /// El plano se ve en previo («ver primero, confirmar después»): hay viaje
  /// visible y nada guardado. Trae también [needsGeometry], porque confirmar
  /// el perfil sigue siendo el paso que publica.
  final bool preview;

  /// T-147, entrega 3 (O-147-12; 10.176, D3) · Verdadero cuando el rechazo se
  /// produjo porque la operación de la escala ya está cerrada.
  final bool closedOperation;

  const LoadFileResult._({
    required this.success,
    this.fileName,
    this.errorMessage,
    this.needsGeometry = false,
    this.needsIdentity = false,
    this.preview = false,
    this.closedOperation = false,
  });

  factory LoadFileResult.success(String fileName) =>
      LoadFileResult._(success: true, fileName: fileName);

  factory LoadFileResult.needsGeometry(String fileName) =>
      LoadFileResult._(success: true, fileName: fileName, needsGeometry: true);

  factory LoadFileResult.preview(String fileName) => LoadFileResult._(
      success: true, fileName: fileName, needsGeometry: true, preview: true);

  factory LoadFileResult.needsIdentity(String fileName) =>
      LoadFileResult._(success: true, fileName: fileName, needsIdentity: true);

  factory LoadFileResult.error(String message, {bool closedOperation = false}) =>
      LoadFileResult._(
          success: false,
          errorMessage: message,
          closedOperation: closedOperation);

  factory LoadFileResult.cancelled() => const LoadFileResult._(success: false);

  bool get isCancelled => !success && errorMessage == null;
}

/// Notifier para manejar operaciones de viajes (Riverpod 3.x)
class VoyageNotifier extends Notifier<AsyncValue<VesselVoyage?>> {
  /// Viaje parseado que todavía no se publica porque falta confirmar la
  /// geometría del buque.
  ///
  /// Sostiene el invariante de C-3: **un viaje publicado siempre trae
  /// geometría**. El único lugar que lo rompe o lo mantiene es este notifier.
  VesselVoyage? _pendingVoyage;
  VesselProfile? _pendingProfile;
  VesselProfile? _publishedProfile;
  bool _lastErrorWasClosedOperation = false;

  /// T-147, entrega 3 (O-147-12; 10.176, D3) · Verdadero si el último error de
  /// [confirmGeometry] se debió a una operación ya cerrada.
  bool get lastErrorWasClosedOperation => _lastErrorWasClosedOperation;
  List<VesselProfile> _identityCandidates = const [];
  bool _nameMatchConfirmed = false;
  bool _newProfile = false;
  bool _busy = false;
  String _fileName = 'BAPLIE';
  String? _pendingBaplieText;
  String? _lastConfirmedPortOfCall;
  String? get lastConfirmedPortOfCall => _lastConfirmedPortOfCall;

  // El previo («ver primero, confirmar después», DESIGN.md 7): el viaje
  // pendiente se ve en `state` con la geometría propuesta, sin guardar nada.
  // Lo que había antes se guarda para volver a ello si se descarta.
  bool _preview = false;
  PreviewReason? _previewReason;
  String? _previewPortOfCall;
  String? _previewNota;
  AsyncValue<VesselVoyage?>? _stateBeforePreview;
  VesselProfile? _publishedBeforePreview;
  List<VesselParameter> _keptBeforePreview = const [];

  /// Hay un plano en previo: visible, sin confirmar, sin guardar.
  bool get isPreview => _preview;

  /// Por qué el plano abrió en previo.
  PreviewReason? get previewReason => _previewReason;

  /// La escala que la app propone para el previo.
  String? get previewPortOfCall => _previewPortOfCall;

  /// T-130 · Lo que la banda dice cuando la escala ya tiene una operación
  /// publicada (`PreviewReason.operacionPublicada`).
  String? get previewNota => _previewNota;

  /// El nombre del archivo leído (o «BAPLIE» si no se sabe). No se llama
  /// `fileName` porque los bancos de tool/ ya usan ese nombre en sus subclases.
  String get loadedFileName => _fileName;

  VesselProfile? get currentProfile => _pendingProfile ?? _publishedProfile;

  /// Perfil de la instantánea publicada, nunca el borrador de otro buque. En
  /// previo no hay: el peso por pila y las tomas quedan sin evaluar.
  VesselProfile? get publishedProfile => _preview ? null : _publishedProfile;

  /// Parámetros del perfil vigente que no se aplicaron al reabrir el viaje
  /// visible porque dejarían carga fuera del plano (T-61).
  List<VesselParameter> get reopenKeptParameters => _reopenKeptParameters;
  List<VesselParameter> _reopenKeptParameters = const [];
  bool get canChooseTemplate =>
      _pendingVoyage != null && _newProfile && _identityCandidates.isEmpty;

  /// Elegir una plantilla solo cambia el borrador del buque pendiente.
  void useTemplate(VesselProfile source) {
    if (!canChooseTemplate || _busy) {
      throw const VesselActionRequired(
          'No hay un buque nuevo confirmado para usar la plantilla. '
          'Confirma primero el buque o inicia otra carga.');
    }
    _pendingProfile = source.cloneFor(_pendingVoyage!.vessel);
  }

  List<VesselProfile> get identityCandidates =>
      List.unmodifiable(_identityCandidates);
  List<String> get outsideProfilePositions {
    final voyage = _pendingVoyage;
    final profile = _pendingProfile;
    if (voyage == null || profile == null) return const [];
    return voyage.stowagePositions
        .where((p) => !profile.geometry.covers(p))
        .map((p) => p.rawCode)
        .toSet()
        .toList()
      ..sort();
  }

  /// Viaje a la espera de que se confirmen los parámetros del buque.
  VesselVoyage? get pendingVoyage => _pendingVoyage;

  /// Viaje publicado, o `null` si no hay ninguno. En previo es el que estaba
  /// publicado antes de abrir el archivo, no el que se ve.
  VesselVoyage? get publishedVoyage {
    final published = _preview ? _stateBeforePreview : state;
    return published != null && published.hasValue ? published.value : null;
  }

  /// El viaje que se ve: el previo o el publicado.
  VesselVoyage? get visibleVoyage => state.hasValue ? state.value : null;

  @override
  AsyncValue<VesselVoyage?> build() {
    return const AsyncValue.data(null);
  }

  /// Una publicación también puede cambiar solo las tomas o su origen,
  /// guardados en publishedProfile y no en la igualdad de VesselVoyage.
  /// Riverpod 3 compara por ==: notificar cada nueva instantánea publicada
  /// evita conservar validaciones calculadas con el perfil anterior.
  @override
  bool updateShouldNotify(
          AsyncValue<VesselVoyage?> previous, AsyncValue<VesselVoyage?> next) =>
      !identical(previous, next);

  /// Abre el selector de archivos, lee el contenido y parsea el BAPLIE
  /// Retorna un resultado indicando éxito, error o cancelación
  Future<LoadFileResult> loadVesselFromFile() async {
    if (_busy || _pendingVoyage != null) {
      return LoadFileResult.error(
          'Ya hay una carga en curso. Termínala o cancélala antes de abrir otra.');
    }
    try {
      // Abrir selector de archivos nativo
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: true,
        dialogTitle: 'Seleccionar archivo BAPLIE',
      );

      // Usuario canceló la selección
      if (result == null || result.files.isEmpty) {
        return LoadFileResult.cancelled();
      }

      final file = result.files.first;

      // Verificar que el archivo tenga contenido
      if (file.bytes == null || file.bytes!.isEmpty) {
        return LoadFileResult.error('Archivo «${file.name}»: $notBaplieFileMessage');
      }

      return parseBaplieContent(String.fromCharCodes(file.bytes!),
          fileName: file.name);
    } catch (e, stack) {
      return LoadFileResult.error(
          vesselErrorMessage(e, stack, 'abrir el archivo'));
    }
  }

  /// Ambas entradas pasan por identidad/perfil antes de publicar el viaje.
  Future<LoadFileResult> parseBaplieContent(
    String content, {
    String fileName = 'BAPLIE',
  }) async {
    if (_busy || _pendingVoyage != null) {
      return LoadFileResult.error(
          'Ya hay una carga en curso. Termínala o cancélala antes de abrir otra.');
    }
    _busy = true;
    final previousState = state;
    _fileName = fileName;
    state = const AsyncValue.loading();
    try {
      final result =
          await ref.read(vesselRepositoryProvider).parseBaplieFile(content);
      final voyage = result.fold((failure) {
        if (failure.code == 'unsupported_baplie_version') {
          throw VesselActionRequired(
              'Archivo «$fileName»: ${vesselFailureMessage(failure)}');
        }
        throw VesselOperationFailure(failure);
      }, (v) => v);
      final local = await ref.read(localVesselRepositoryProvider.future);
      _lastConfirmedPortOfCall = voyage.portOfNextCall == null
          ? null
          : (await local.getLastConfirmedPortOfCall()).fold(
              (failure) => throw VesselOperationFailure(failure),
              (port) => port);
      final lookupResult = await local.findProfileFor(voyage.vessel);
      final lookup = lookupResult.fold(
          (failure) => throw VesselOperationFailure(failure), (v) => v);
      _pendingVoyage = voyage;
      _pendingBaplieText = content;
      _fileName = fileName;
      _nameMatchConfirmed = false;
      _identityCandidates = lookup.nameCandidates;
      state = previousState;
      if (lookup.requiresConfirmation) {
        // Homónimo: el plano se ve con el perfil propuesto desde el archivo;
        // «Confirmar» pide elegir el buque antes de los parámetros.
        _pendingProfile = VesselProfile.proposeFrom(voyage);
        _abrirPrevio(PreviewReason.homonimo,
            voyage.suggestPortOfCall(_lastConfirmedPortOfCall));
        return LoadFileResult.needsIdentity(fileName);
      }
      return await _useProfile(lookup.automaticMatch);
    } catch (error, stack) {
      _clearPending();
      state = previousState;
      final closed = error is ValidationFailure &&
          error.code == OperationSources.closedOperationCode;
      return LoadFileResult.error(
          vesselErrorMessage(error, stack, 'leer el archivo «$fileName»'),
          closedOperation: closed);
    } finally {
      _busy = false;
    }
  }

  /// Una coincidencia de nombre se resuelve solo por una elección explícita.
  Future<LoadFileResult> resolveIdentity(VesselProfile? selected) async {
    if (_busy) {
      return LoadFileResult.error(
          'Hay una operación en curso. Espera a que termine e inténtalo de nuevo.');
    }
    final voyage = _pendingVoyage;
    if (voyage == null || _identityCandidates.isEmpty) {
      return LoadFileResult.error(
          'No hay una identidad pendiente. Carga un BAPLIE para elegir el buque.');
    }
    if (selected != null && !_identityCandidates.contains(selected)) {
      return LoadFileResult.error(
          'El perfil no corresponde a este buque. Elige uno de los perfiles propuestos.');
    }
    if (selected == null &&
        _identityCandidates.any((p) => p.key == voyage.vessel.profileKey)) {
      return LoadFileResult.error(
          'No se pueden distinguir estos buques solo por nombre. '
          'Pide una exportación con IMO o indicativo en el archivo.');
    }
    _nameMatchConfirmed = true;
    _identityCandidates = const [];
    _busy = true;
    try {
      return await _useProfile(selected);
    } catch (error, stack) {
      // T-150 (T147-E3-03): el homónimo elegido puede chocar con una escala
      // cerrada; se marca como en `parseBaplieContent`, para que la pantalla
      // abra el diálogo y no el aviso.
      final closed = error is ValidationFailure &&
          error.code == OperationSources.closedOperationCode;
      return LoadFileResult.error(
          vesselErrorMessage(error, stack, 'aplicar el perfil del buque'),
          closedOperation: closed);
    } finally {
      _busy = false;
    }
  }

  Future<LoadFileResult> _useProfile(VesselProfile? saved) async {
    final voyage = _pendingVoyage!;
    _newProfile = saved == null;
    _pendingProfile = (saved ?? VesselProfile.proposeFrom(voyage)).copyWith(
        observedHoldBayNumbers: {...?saved?.observedHoldBayNumbers,
          ...observedHoldBays(voyage, saved?.geometry ?? VesselProfile.proposeFrom(voyage).geometry)});
    final proposedPort = voyage.suggestPortOfCall(_lastConfirmedPortOfCall);
    final covers =
        saved != null && saved.geometry.coversAll(voyage.stowagePositions);
    // Regla estricta de publicación directa (DESIGN.md 7.2; 10.4): el perfil
    // guardado cubre toda la carga Y la escala propuesta es la última
    // confirmada para este buque en este dispositivo, y el archivo deja claro
    // si es de llegada o de carga. Si falta cualquiera, el plano abre en
    // previo. Un plano de llegada propone el puerto de salida (hallazgo 5 del
    // manual): sin la coincidencia, no se opera hasta confirmar.
    if (covers &&
        proposedPort != null &&
        proposedPort == await _lastConfirmedPortFor(saved) &&
        OperationSources.baplieKind(voyage, proposedPort) != null) {
      // T-130 (10.90): la publicación directa nunca agrega un plan a una
      // operación publicada sin que la oficina lo vea. Si la escala ya tiene
      // una de este buque, aquí o en la nube, el plano abre en previo y la
      // banda dice cuál es el caso; «Confirmar» lleva al diálogo.
      final kind = OperationSources.baplieKind(voyage, proposedPort)!;
      final lookup = await lookupForPlan(proposedPort, kind);
      if (lookup is NoPublishedOperation ||
          (lookup is PlanAlreadyThere && lookup.sameContent)) {
        await _publish(voyage, _pendingProfile!, proposedPort);
        return LoadFileResult.success(_fileName);
      }
      _abrirPrevio(PreviewReason.operacionPublicada, proposedPort,
          nota: textoDeLaBusqueda(lookup,
              vesselName: voyage.vessel.name, port: proposedPort, kind: kind));
      return LoadFileResult.preview(_fileName);
    }
    _abrirPrevio(
        saved == null
            ? PreviewReason.buqueNuevo
            : !covers
                ? PreviewReason.fueraDelPerfil
                : PreviewReason.escalaPorDecidir,
        proposedPort);
    return LoadFileResult.preview(_fileName);
  }

  /// La última escala confirmada para este buque en este dispositivo: la del
  /// viaje guardado más reciente de este perfil que tenga escala. Se lee del
  /// almacén local existente; no hay un dato nuevo que guardar.
  Future<String?> _lastConfirmedPortFor(VesselProfile profile) async {
    final local = await ref.read(localVesselRepositoryProvider.future);
    final voyages = (await local.getAllVoyages()).fold(
        (failure) => throw VesselOperationFailure(failure), (value) => value);
    for (final voyage in voyages) {
      final key = voyage.vesselProfileKey ?? voyage.vessel.profileKey;
      if (key == profile.key && voyage.portOfCall != null) {
        return voyage.portOfCall;
      }
    }
    return null;
  }

  /// Publica el previo en `state` («ver primero, confirmar después»): el plano
  /// se ve con la geometría propuesta, sin escala y sin guardar nada. No es
  /// una escritura: `_publish` sigue siendo la única.
  void _abrirPrevio(PreviewReason motivo, String? escala, {String? nota}) {
    final voyage = _pendingVoyage!;
    final profile = _pendingProfile!;
    final geometry = profile.geometry.coversAll(voyage.stowagePositions)
        ? profile.geometry
        : VesselGeometry.proposeFrom(voyage.stowagePositions,
            parameters: profile.geometry);
    if (!_preview) {
      _stateBeforePreview = state;
      _publishedBeforePreview = _publishedProfile;
      _keptBeforePreview = _reopenKeptParameters;
    }
    _preview = true;
    _previewReason = motivo;
    _previewPortOfCall = escala;
    _previewNota = nota;
    _reopenKeptParameters = const [];
    ref.read(selectedBayProvider.notifier).clear();
    ref.read(highlightedContainerProvider.notifier).clear();
    ref.read(selectedCarrierProvider.notifier).clear();
    ref.read(selectedDischargePortProvider.notifier).clear();
    ref.read(selectedSpecialCargoProvider.notifier).clear();
    ref.read(selectedTypeFilterProvider.notifier).clear();
    state = AsyncValue.data(voyage
        .withGeometry(geometry)
        .copyWith(vesselProfileKey: profile.key));
  }

  /// Descarta el previo y vuelve a lo que había antes: nada, o el viaje que
  /// estaba publicado. No borra nada, porque el previo nunca se guardó.
  void discardPreview() {
    if (_busy || !_preview) return;
    final before =
        _stateBeforePreview ?? const AsyncValue<VesselVoyage?>.data(null);
    _publishedProfile = _publishedBeforePreview;
    _reopenKeptParameters = _keptBeforePreview;
    _clearPending();
    state = before;
  }

  /// T-130 · La búsqueda de la oficina para el plano pendiente en [port]: la
  /// operación publicada y abierta de ese buque en esa escala, en este equipo
  /// y en la nube (con sesión autorizada). Sin plano pendiente no hay nada
  /// que buscar.
  Future<PlanAttachment> lookupForPlan(
      String port, OperationSourceKind kind) async {
    final voyage = _pendingVoyage ?? publishedVoyage;
    final text = _pendingBaplieText;
    if (voyage == null || text == null) return const NoPublishedOperation();
    final log = await ref.read(movementLogRepositoryProvider.future);
    final operator = ref.read(operatorProvider).value;
    final sync = operator != null && operator.authorized
        ? await ref.read(operationSyncProvider.future)
        : null;
    return lookupPlanAttachment(
        log: log,
        sync: sync,
        vesselName: voyage.vessel.name,
        port: port,
        kind: kind,
        content: text);
  }

  /// Único punto de publicación: siempre inyecta la geometría del perfil.
  ///
  /// T-130 · Con [attachTo], la fuente se agrega a esa operación publicada
  /// por la nube ([sync]), con la confirmación que ya dio la oficina.
  Future<void> _publish(
      VesselVoyage voyage, VesselProfile profile, String? portOfCall,
      {bool confirmedCall = false,
      OperationSourceKind? sourceKind,
      Operation? attachTo,
      OperationSyncRepository? sync}) async {
    final published = voyage
        .withGeometry(profile.geometry, portOfCall: portOfCall)
        .copyWith(
            vesselProfileKey: profile.key, clearPortOfCall: portOfCall == null);
    final local = await ref.read(localVesselRepositoryProvider.future);
    final text = _pendingBaplieText;
    if (text != null && portOfCall != null) {
      final kind =
          OperationSources.baplieKind(voyage, portOfCall) ?? sourceKind;
      if (kind == null || kind == OperationSourceKind.exportList) {
        throw const VesselActionRequired(
            'Falta indicar si este BAPLIE es de llegada o de carga: elige una opción.');
      }
      final log = await ref.read(movementLogRepositoryProvider.future);
      await OperationSources.save(log, published, portOfCall,
          OperationSource(kind: kind, fileName: _fileName, content: text),
          sync: sync, attachTo: attachTo);
      ref.read(operationSourcesRevisionProvider.notifier).changed();
    }
    (await local.saveVoyage(published))
        .fold((failure) => throw VesselOperationFailure(failure), (_) {});
    if (confirmedCall) {
      (await local.setLastConfirmedPortOfCall(portOfCall))
          .fold((failure) => throw VesselOperationFailure(failure), (_) {});
      _lastConfirmedPortOfCall = portOfCall;
    }
    ref.invalidate(recentVoyagesProvider);
    _publishedProfile = profile;
    _reopenKeptParameters = const [];
    _clearPending();
    state = AsyncValue.data(published);
  }

  /// Publica el viaje con la geometría que el usuario confirmó.
  ///
  /// Sirve para el viaje pendiente y también para corregir la geometría de uno
  /// ya publicado. Solo delega en `_publish` después de guardar correctamente.
  Future<String?> confirmGeometry(VesselGeometry geometry,
      {String? portOfCall,
      OperationSourceKind? sourceKind,
      Set<String>? reeferSlots,
      Map<int, HatchCoverDeclaration>? hatchCovers,
      Set<int>? observedHoldBayNumbers,
      VesselProfileOrigin? reeferSlotsOrigin,
      Operation? attachTo,
      OperationSyncRepository? sync}) async {
    // T-150 (T147-E3-02): se reinicia al empezar. Si se dejaba para después
    // de las validaciones, un retorno temprano (geometría que no cubre la
    // carga, tapa mal declarada) dejaba pegado el rechazo por cierre anterior.
    _lastErrorWasClosedOperation = false;
    if (_busy) {
      return 'Hay una operación en curso. Espera a que termine e inténtalo de nuevo.';
    }
    if (_identityCandidates.isNotEmpty) {
      return 'La identidad del buque está sin confirmar: confírmala primero.';
    }
    final target = _pendingVoyage ?? publishedVoyage;
    if (target == null) {
      return 'No hay un viaje para confirmar. Carga un BAPLIE primero.';
    }
    if (!geometry.coversAll(target.stowagePositions)) {
      return 'La geometría deja posiciones del archivo fuera del plano. '
          'Amplía las filas o niveles para incluirlas.';
    }
    if (_pendingBaplieText != null &&
        portOfCall != null &&
        OperationSources.baplieKind(target, portOfCall) == null &&
        (sourceKind == null || sourceKind == OperationSourceKind.exportList)) {
      return 'Falta indicar si este BAPLIE es de llegada o de carga: elige una opción.';
    }
    final profile = (currentProfile ?? VesselProfile.proposeFrom(target))
        .copyWith(
            geometry: geometry,
            hatchCovers: hatchCovers,
            observedHoldBayNumbers: {...?observedHoldBayNumbers,
              ...?currentProfile?.observedHoldBayNumbers, ...observedHoldBays(target, geometry)},
            reeferSlots: reeferSlots,
            reeferSlotsOrigin: reeferSlotsOrigin,
            origin: VesselProfileOrigin.declaredByUser,
            updatedAt: DateTime.now());
    if (profile.hatchCoverError != null) return profile.hatchCoverError;
    _busy = true;
    try {
      final local = await ref.read(localVesselRepositoryProvider.future);
      final saved = await local.saveProfile(profile,
          nameMatchConfirmed: _nameMatchConfirmed || _pendingVoyage == null);
      final error = saved.fold<String?>(
          (failure) => vesselFailureMessage(failure, 'guardar el perfil del buque'),
          (_) => null);
      if (error != null) return error;
      ref.invalidate(savedVesselProfilesProvider);
      await _publish(target, profile, portOfCall,
          confirmedCall: true,
          sourceKind: sourceKind,
          attachTo: attachTo,
          sync: sync);
      return null;
    } catch (error, stack) {
      _lastErrorWasClosedOperation = error is ValidationFailure &&
          error.code == OperationSources.closedOperationCode;
      return vesselErrorMessage(error, stack, 'confirmar la geometría del buque');
    } finally {
      _busy = false;
    }
  }

  /// Edita un perfil sin necesitar cargar un archivo. Si su buque tiene viaje
  /// visible, preserva la cobertura de su carga y actualiza su plano al guardar.
  Future<String?> saveEditedProfile(
      VesselProfile original, VesselProfile edited) async {
    if (_busy || _pendingVoyage != null) {
      return 'Ya hay una carga en curso. Termínala o cancélala antes de abrir otra.';
    }
    if (original.identity != edited.identity ||
        original.vesselName != edited.vesselName) {
      return 'La edición de parámetros no permite cambiar la identidad del buque. '
          'Abre el perfil correcto antes de editar.';
    }
    final voyage = publishedVoyage;
    final applies = _publishedProfile?.key == original.key && voyage != null;
    if (applies && !edited.geometry.coversAll(voyage.stowagePositions)) {
      return 'La geometría deja posiciones del viaje abierto fuera del plano. '
          'Amplía las filas o niveles para incluirlas.';
    }
    if (edited.hatchCoverError != null) return edited.hatchCoverError;
    if (original == edited) return null;
    _busy = true;
    try {
      final local = await ref.read(localVesselRepositoryProvider.future);
      final profiles = (await local.getAllProfiles()).fold(
          (failure) => throw VesselOperationFailure(failure), (value) => value);
      if (!profiles.contains(original)) {
        return 'El perfil cambió. Vuelve a abrirlo antes de editar.';
      }
      final result = await local.saveProfile(edited, nameMatchConfirmed: true);
      final error = result.fold<String?>(
          (failure) => vesselFailureMessage(failure, 'guardar el perfil del buque'),
          (_) => null);
      if (error != null) return error;
      ref.invalidate(savedVesselProfilesProvider);
      if (applies) await _publish(voyage, edited, voyage.portOfCall);
      return null;
    } catch (error, stack) {
      return vesselErrorMessage(error, stack, 'guardar los parámetros del buque');
    } finally {
      _busy = false;
    }
  }

  /// Reabre la instantánea local, sin parser, selector de archivo ni nube.
  Future<String?> openRecentVoyage(String id) async {
    if (_busy || _pendingVoyage != null) {
      return 'Ya hay una carga en curso. Termínala o cancélala antes de abrir otra.';
    }
    _busy = true;
    try {
      final local = await ref.read(localVesselRepositoryProvider.future);
      final voyage = (await local.getVoyageById(id)).fold(
          (failure) => throw VesselOperationFailure(failure), (value) => value);
      if (voyage == null) {
        return 'El viaje ya no está guardado. Vuelve a cargar su BAPLIE.';
      }
      final geometry = voyage.geometry;
      if (geometry == null || !geometry.coversAll(voyage.stowagePositions)) {
        return 'Este viaje no tiene una geometría válida guardada. Vuelve a cargar el BAPLIE.';
      }
      final profiles = (await local.getAllProfiles()).fold(
          (failure) => throw VesselOperationFailure(failure), (value) => value);
      VesselProfile? profile;
      for (final saved in profiles) {
        if (voyage.vesselProfileKey != null
            ? saved.key == voyage.vesselProfileKey
            : saved.identity
                .matchesAutomatically(voyage.vessel.profileIdentity)) {
          profile = saved;
          break;
        }
      }
      // T-61: las dimensiones son las del viaje (la geometría histórica no se
      // ensancha); los parámetros del buque salen del perfil vigente, salvo
      // el que dejaría carga fuera del plano, que conserva el valor guardado.
      final reopened = profile == null
          ? null
          : applyCurrentProfileParameters(
              voyageGeometry: geometry,
              profileGeometry: profile.geometry,
              positions: voyage.stowagePositions);
      final effective = reopened?.geometry ?? geometry;
      _publishedProfile = (profile ?? VesselProfile.proposeFrom(voyage))
          .copyWith(geometry: effective);
      _reopenKeptParameters = reopened?.keptFromVoyage ?? const [];
      _clearPending();
      ref.read(selectedBayProvider.notifier).clear();
      ref.read(highlightedContainerProvider.notifier).clear();
      ref.read(selectedCarrierProvider.notifier).clear();
      ref.read(selectedDischargePortProvider.notifier).clear();
      ref.read(selectedSpecialCargoProvider.notifier).clear();
      ref.read(selectedTypeFilterProvider.notifier).clear();
      state = AsyncValue.data(
          effective == geometry ? voyage : voyage.withGeometry(effective));
      return null;
    } catch (error, stack) {
      return vesselErrorMessage(error, stack, 'abrir el viaje guardado');
    } finally {
      _busy = false;
    }
  }

  Future<String?> deleteRecentVoyage(String id) async {
    if (_busy || _pendingVoyage != null) {
      return 'Ya hay una carga en curso. Termínala o cancélala antes de abrir otra.';
    }
    _busy = true;
    try {
      final local = await ref.read(localVesselRepositoryProvider.future);
      (await local.deleteVoyage(id))
          .fold((failure) => throw VesselOperationFailure(failure), (_) {});
      ref.invalidate(recentVoyagesProvider);
      // El viaje abierto sigue visible; borrar la copia local no borra el perfil.
      return null;
    } catch (error, stack) {
      return vesselErrorMessage(error, stack, 'eliminar el viaje guardado');
    } finally {
      _busy = false;
    }
  }

  /// Descarta el viaje pendiente. Si está en previo, vuelve a lo de antes.
  void discardPendingVoyage() {
    if (_busy) return;
    if (_preview) {
      discardPreview();
    } else {
      _clearPending();
    }
  }

  void _clearPending() {
    _pendingVoyage = null;
    _pendingBaplieText = null;
    _pendingProfile = null;
    _identityCandidates = const [];
    _nameMatchConfirmed = false;
    _newProfile = false;
    _preview = false;
    _previewReason = null;
    _previewPortOfCall = null;
    _previewNota = null;
    _stateBeforePreview = null;
    _publishedBeforePreview = null;
    _keptBeforePreview = const [];
  }

  /// Limpia el viaje cargado
  void clearVoyage() {
    if (_busy) return;
    _clearPending();
    _publishedProfile = null;
    _reopenKeptParameters = const [];
    state = const AsyncValue.data(null);
  }
}

/// Provider para obtener contenedores de una bahía específica
final containersInBayProvider =
    Provider.family<List<ContainerUnit>, int>((ref, bayNumber) {
  final voyageAsync = ref.watch(voyageNotifierProvider);

  return voyageAsync.maybeWhen(
    data: (voyage) {
      if (voyage == null) return [];
      return voyage.getContainersInBay(bayNumber);
    },
    orElse: () => [],
  );
});

/// Provider para el filtro de naviera seleccionada
final selectedCarrierProvider =
    NotifierProvider<SelectedCarrierNotifier, String?>(
  SelectedCarrierNotifier.new,
);

/// Notifier para la naviera seleccionada
class SelectedCarrierNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? carrier) {
    state = carrier;
  }

  void clear() {
    state = null;
  }
}

/// T-120 · El destino elegido en la Lista: el código del puerto de descarga,
/// `FiltrosDeLaLista.sinDestino` (la cadena vacía) para «Sin destino», o
/// `null` para todos. Con la misma forma que [selectedCarrierProvider].
final selectedDischargePortProvider =
    NotifierProvider<SelectedDischargePortNotifier, String?>(
  SelectedDischargePortNotifier.new,
);

/// Notifier del destino elegido en la Lista.
class SelectedDischargePortNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? port) {
    state = port;
  }

  void clear() {
    state = null;
  }
}

/// T-120 · Las cargas especiales elegidas en la Lista: cualquiera de ellas
/// (D7 de la 10.148). Vacío, sin filtro.
final selectedSpecialCargoProvider =
    NotifierProvider<SelectedSpecialCargoNotifier, Set<CargaEspecial>>(
  SelectedSpecialCargoNotifier.new,
);

/// Notifier de las cargas especiales elegidas en la Lista.
class SelectedSpecialCargoNotifier extends Notifier<Set<CargaEspecial>> {
  @override
  Set<CargaEspecial> build() => const <CargaEspecial>{};

  /// La pone o la quita.
  void toggle(CargaEspecial carga) {
    state = state.contains(carga)
        ? (Set<CargaEspecial>.of(state)..remove(carga))
        : <CargaEspecial>{...state, carga};
  }

  void clear() {
    state = const <CargaEspecial>{};
  }
}

/// Provider para obtener lista de navieras únicas del viaje
// T-122 (H6): `carriersListProvider` y `filteredContainersProvider` viven en
// `loading_operation_provider.dart`, junto a `aboardContainersProvider`, para
// que la Lista cuente también los vacíos asignados a una reserva.

/// Provider para estadísticas del viaje actual
final voyageStatsProvider = Provider<VoyageStats?>((ref) {
  final voyageAsync = ref.watch(voyageNotifierProvider);

  return voyageAsync.maybeWhen(
    data: (voyage) {
      if (voyage == null) return null;
      return VoyageStats(
        totalContainers: voyage.totalContainers,
        fullContainers: voyage.fullContainers,
        emptyContainers: voyage.emptyContainers,
        totalWeight: voyage.totalWeight,
        totalGrossWeight: voyage.totalGrossWeight,
        totalVgmWeight: voyage.totalVgmWeight,
        totalBays: voyage.bays.values
            .where((bay) =>
                bay.containers.isNotEmpty ||
                bay.slotsOccupiedByNeighbors.isNotEmpty)
            .length,
      );
    },
    orElse: () => null,
  );
});

/// Provider para el contenedor resaltado (búsqueda)
final highlightedContainerProvider =
    NotifierProvider<HighlightedContainerNotifier, String?>(
  HighlightedContainerNotifier.new,
);

/// Notifier para el contenedor resaltado
class HighlightedContainerNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void highlight(String containerId) {
    state = containerId;
  }

  void clear() {
    state = null;
  }
}

/// Provider para la bahía seleccionada en el Bay Plan
final selectedBayProvider = NotifierProvider<SelectedBayNotifier, int?>(
  SelectedBayNotifier.new,
);

/// Notifier para la bahía seleccionada
class SelectedBayNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int bayNumber) {
    state = bayNumber;
  }

  void clear() {
    state = null;
  }
}

/// Tipos visuales seleccionables desde la leyenda del Bay Plan
enum LegendFilterType { full, empty, imo, reefer, oog, transit }

/// Provider para el filtro visual activo desde la leyenda interactiva (RF-011)
final selectedTypeFilterProvider =
    NotifierProvider<SelectedTypeFilterNotifier, LegendFilterType?>(
  SelectedTypeFilterNotifier.new,
);

/// Notifier que permite alternar el filtro visual del Bay Plan
class SelectedTypeFilterNotifier extends Notifier<LegendFilterType?> {
  @override
  LegendFilterType? build() => null;

  /// Selecciona el tipo; si ya estaba activo, lo limpia (toggle).
  void toggle(LegendFilterType type) {
    state = state == type ? null : type;
  }

  void clear() {
    state = null;
  }
}

/// Clase para estadísticas del viaje
class VoyageStats {
  final int totalContainers;
  final int fullContainers;
  final int emptyContainers;

  /// Peso efectivo del viaje (T-66): VGM si viene, si no el bruto.
  final double totalWeight;
  final double totalGrossWeight;
  final double totalVgmWeight;
  final int totalBays;

  const VoyageStats({
    required this.totalContainers,
    required this.fullContainers,
    required this.emptyContainers,
    required this.totalWeight,
    required this.totalGrossWeight,
    required this.totalVgmWeight,
    required this.totalBays,
  });

  double get occupancyRate =>
      totalContainers > 0 ? (fullContainers / totalContainers) * 100 : 0;
}

/// Provider para distribución de contenedores por naviera (operatorCode -> count)
final carrierDistributionProvider = Provider<Map<String, int>>((ref) {
  final voyageAsync = ref.watch(voyageNotifierProvider);
  return voyageAsync.maybeWhen(
    data: (voyage) {
      if (voyage == null) return {};
      final dist = <String, int>{};
      for (final c in voyage.containers) {
        final key = c.operatorCode ?? 'SIN NAVIERA';
        dist[key] = (dist[key] ?? 0) + 1;
      }
      // Ordenar por cantidad descendente
      final sorted = dist.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return Map.fromEntries(sorted);
    },
    orElse: () => {},
  );
});

/// Provider para distribución por puerto de descarga (port -> count)
final portDistributionProvider = Provider<Map<String, int>>((ref) {
  final voyageAsync = ref.watch(voyageNotifierProvider);
  return voyageAsync.maybeWhen(
    data: (voyage) {
      if (voyage == null) return {};
      final dist = <String, int>{};
      for (final c in voyage.containers) {
        final key = c.portOfDischarge ?? 'N/A';
        dist[key] = (dist[key] ?? 0) + 1;
      }
      final sorted = dist.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return Map.fromEntries(sorted);
    },
    orElse: () => {},
  );
});

/// Provider para conteo de carga especial
final specialCargoStatsProvider = Provider<SpecialCargoStats>((ref) {
  final voyageAsync = ref.watch(voyageNotifierProvider);
  return voyageAsync.maybeWhen(
    data: (voyage) {
      if (voyage == null) return const SpecialCargoStats();
      int reefers = 0,
          dangerous = 0,
          oog = 0,
          twentyFt = 0,
          fortyFt = 0,
          fortyFiveFt = 0;
      for (final c in voyage.containers) {
        if (c.isReefer) reefers++;
        if (c.isDangerous) dangerous++;
        if (c.isOverDimension) oog++;
        final size = c.sizeInFeet;
        if (size == 20) {
          twentyFt++;
        } else if (size == 40) {
          fortyFt++;
        } else if (size == 45) {
          fortyFiveFt++;
        }
      }
      return SpecialCargoStats(
        reeferCount: reefers,
        dangerousCount: dangerous,
        oogCount: oog,
        twentyFtCount: twentyFt,
        fortyFtCount: fortyFt,
        fortyFiveFtCount: fortyFiveFt,
      );
    },
    orElse: () => const SpecialCargoStats(),
  );
});

/// Provider para estadísticas por bahía (bayNumber -> {containers, weight})
final bayStatsProvider = Provider<List<BayStat>>((ref) {
  final voyageAsync = ref.watch(voyageNotifierProvider);
  return voyageAsync.maybeWhen(
    data: (voyage) {
      if (voyage == null) return [];
      final stats = <BayStat>[];
      final sortedKeys = voyage.bays.keys.toList()..sort();
      for (final bayNum in sortedKeys) {
        final bay = voyage.bays[bayNum]!;
        stats.add(BayStat(
          bayNumber: bayNum,
          containerCount: bay.containers.length,
          totalWeight: bay.totalWeight,
        ));
      }
      return stats;
    },
    orElse: () => [],
  );
});

/// Estadísticas de carga especial
class SpecialCargoStats {
  final int reeferCount;
  final int dangerousCount;
  final int oogCount;
  final int twentyFtCount;
  final int fortyFtCount;
  final int fortyFiveFtCount;

  const SpecialCargoStats({
    this.reeferCount = 0,
    this.dangerousCount = 0,
    this.oogCount = 0,
    this.twentyFtCount = 0,
    this.fortyFtCount = 0,
    this.fortyFiveFtCount = 0,
  });
}

/// Estadísticas de una bahía individual
class BayStat {
  final int bayNumber;
  final int containerCount;
  final double totalWeight;

  const BayStat({
    required this.bayNumber,
    required this.containerCount,
    required this.totalWeight,
  });
}
