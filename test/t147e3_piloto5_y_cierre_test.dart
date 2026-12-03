// T-147, entrega 3 + hallazgo del Piloto 5 (10.176 · D1, D2 y D3).
// Pruebas sintéticas (TSTU…) sobre:
//  - D1: VesselGeometry.expandToCover, proyección en BayPlanView con nivel 90
//        en bahía 30, openOperationSource sin bucle y guardia del previo normal.
//  - D2: isOperationClosed, bloqueo de registros y «Deshacer» (incluyendo
//        callback de SnackBar visible) y preservación del flujo offline T-143.
//  - D3: código estructurado en ValidationFailure, diálogo diferenciado por rol
//        con «Ir a Nube y cuenta» y duración automática de 10 s en avisoDelViaje.
import 'package:baystream/core/errors/failures.dart';
import 'package:baystream/core/utils/iso_coordinate_parser.dart';
import 'package:baystream/features/vessel/data/services/baplie_parser_service.dart';
import 'package:baystream/features/vessel/domain/entities/entities.dart';
import 'package:baystream/features/vessel/domain/repositories/local_vessel_repository.dart';
import 'package:baystream/features/vessel/domain/repositories/operation_sync_repository.dart';
import 'package:baystream/features/vessel/domain/repositories/session_repository.dart';
import 'package:baystream/features/vessel/domain/repositories/vessel_repository.dart';
import 'package:baystream/features/vessel/domain/services/operation_sources.dart';
import 'package:baystream/features/vessel/presentation/formatters/operation_text.dart';
import 'package:baystream/features/vessel/presentation/pages/change_requests_page.dart';
import 'package:baystream/features/vessel/presentation/pages/cloud_page.dart';
import 'package:baystream/features/vessel/presentation/pages/vessel_overview_page.dart';
import 'package:baystream/features/vessel/presentation/providers/discharge_provider.dart';
import 'package:baystream/features/vessel/presentation/providers/movement_log_provider.dart';
import 'package:baystream/features/vessel/presentation/providers/plano_providers.dart'
    show bayPlanModeProvider;
import 'package:baystream/features/vessel/presentation/providers/sync_providers.dart';
import 'package:baystream/features/vessel/presentation/providers/vessel_providers.dart';
import 'package:baystream/features/vessel/presentation/providers/voyage_ui_state.dart';
import 'package:baystream/features/vessel/presentation/widgets/avisos_del_viaje.dart';
import 'package:baystream/features/vessel/presentation/widgets/bay_plan_view.dart';
import 'package:baystream/features/vessel/presentation/widgets/discharge_controls.dart';
import 'package:baystream/features/vessel/presentation/widgets/hatch_operation_controls.dart';
import 'package:baystream/features/vessel/presentation/widgets/loading_controls.dart';
import 'package:baystream/features/vessel/presentation/widgets/loading_plan_controls.dart'
    show BayPlanMode;
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/t147_listado_support.dart';
import 'support/t147e2_support.dart';

final _llegadaHasta88Edi = e2PlanEdi([
  e2Grupo('0300182', t147Matricula(1), '45G1', 'GTSTC', 'LNH', carga: 'HNPCR'),
  e2Grupo('0300188', t147Matricula(2), '45G1', 'GTSTC', 'LNH', carga: 'HNPCR'),
]);

final _cargaConNivel90Edi = e2PlanEdi([
  e2Grupo('0300182', t147Matricula(3), '45G1', 'USHOU', 'GTSTC'),
  e2Reserva('0300190', '45G1', 'USHOU', 'GTSTC'),
]);

VesselGeometry _geometriaHasta88({double? limitKg = 90000}) => VesselGeometry(
      portRows: 2,
      starboardRows: 2,
      holdTiers: const [2, 4],
      deckTiers: const [82, 84, 86, 88],
      stackWeightLimitKg: limitKg,
    );

class _MemoryLocalVessel implements LocalVesselRepository {
  final List<VesselProfile> _profiles = [];
  final List<VesselVoyage> _voyages = [];
  String? _lastPort;

  @override
  Future<Either<Failure, List<VesselProfile>>> getAllProfiles() async =>
      Right(List.unmodifiable(_profiles));

  @override
  Future<Either<Failure, void>> saveProfile(VesselProfile profile,
      {bool nameMatchConfirmed = false}) async {
    _profiles.removeWhere((p) => p.key == profile.key);
    _profiles.add(profile);
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<VesselVoyage>>> getAllVoyages() async =>
      Right(List.unmodifiable(_voyages));

  @override
  Future<Either<Failure, void>> saveVoyage(VesselVoyage voyage) async {
    _voyages.removeWhere((v) => v.id == voyage.id);
    _voyages.insert(0, voyage);
    return const Right(null);
  }

  @override
  Future<Either<Failure, String?>> getLastConfirmedPortOfCall() async =>
      Right(_lastPort);

  @override
  Future<Either<Failure, void>> setLastConfirmedPortOfCall(String? port) async {
    _lastPort = port;
    return const Right(null);
  }

  @override
  Future<Either<Failure, VesselProfileLookup>> findProfileFor(
      Vessel vessel) async {
    final match = _profiles
        .where((p) => p.identity.matchesAutomatically(vessel.profileIdentity))
        .firstOrNull;
    return Right(VesselProfileLookup(automaticMatch: match));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoryVesselRepo implements VesselRepository {
  final _parser = BaplieParserService();

  @override
  Future<Either<Failure, VesselVoyage>> parseBaplieFile(String content) async {
    try {
      return Right(_parser.parse(content));
    } catch (e) {
      return Left(BaplieParsingFailure(message: '$e'));
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoryLog extends E2Bitacora {
  final Map<String, List<MovementRecord>> _movements = {};
  final Map<String, Operation> _ops;

  _MemoryLog(super.initial) : _ops = {for (final o in initial) o.id: o};

  @override
  Future<Either<Failure, Operation?>> getOperation(String id) async =>
      Right(_ops[id]);

  @override
  Future<Either<Failure, void>> saveOperation(Operation operation) async {
    _ops[operation.id] = operation;
    return super.saveOperation(operation);
  }

  @override
  Future<Either<Failure, MovementRecord>> append(
      MovementDraft draft, MovementAuthor author) async {
    final list = _movements.putIfAbsent(draft.operationId, () => []);
    final record = MovementRecord(
      Movement(
        id: 'm-${list.length + 1}',
        operationId: draft.operationId,
        type: draft.type,
        target: draft.target,
        payload: draft.payload,
        author: author,
        deviceId: 'dev-test',
        sequence: list.length + 1,
        createdAt: DateTime.utc(2026, 12, 1, 9),
      ),
      SendState.pending,
    );
    list.add(record);
    return Right(record);
  }

  @override
  Stream<List<MovementRecord>> watch(String operationId) =>
      Stream.value(List.unmodifiable(_movements[operationId] ?? const []));
}

void main() {
  group('D1 · Piloto 5: ampliación efectiva sin tocar reglas de Firestore', () {
    test('expandToCover devuelve this si ya cubre todas las posiciones', () {
      final base = _geometriaHasta88();
      final pos = [IsoCoordinateParser.parse('0300188')];
      final result = base.expandToCover(pos);
      expect(identical(result, base), isTrue);
    });

    test('expandToCover agrega nivel 90 conservando límite de peso y anclas', () {
      final base = _geometriaHasta88(limitKg: 75000);
      final pos = [IsoCoordinateParser.parse('0300190')];
      final expanded = base.expandToCover(pos);
      expect(expanded.deckTiers, contains(90));
      expect(expanded.coversAll(pos), isTrue);
      expect(expanded.stackWeightLimitKg, 75000);
      expect(expanded.deckTierFloor, base.deckTierFloor);
      expect(expanded.firstDeckTier, base.firstDeckTier);
      expect(expanded.firstHoldTier, base.firstHoldTier);
    });

    test('expandToCover habilita fila central si aparece carga en fila 00', () {
      const base = VesselGeometry(
        portRows: 1,
        starboardRows: 1,
        holdTiers: [2],
        deckTiers: [82],
        centerRowOnDeck: false,
      );
      final pos = [IsoCoordinateParser.parse('0300082')];
      final expanded = base.expandToCover(pos);
      expect(expanded.centerRowOnDeck, isTrue);
      expect(expanded.coversAll(pos), isTrue);
    });

    testWidgets(
        'BayPlanView en modo Carga dibuja nivel 90 del plan adjunto sin aviso de fuera de rejilla',
        (tester) async {
      final arrivalVoyage = e2Plan(_llegadaHasta88Edi)
          .withGeometry(_geometriaHasta88(), portOfCall: 'GTSTC');
      final op = Operation(
        id: 'op-piloto5',
        vesselName: arrivalVoyage.vessel.name,
        voyageNumber: arrivalVoyage.voyageNumber,
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1, 8),
        published: true,
        sources: [
          OperationSource(
            kind: OperationSourceKind.arrivalBaplie,
            fileName: 'llegada.edi',
            content: _llegadaHasta88Edi,
          ),
          OperationSource(
            kind: OperationSourceKind.loadingBaplie,
            fileName: 'carga90.edi',
            content: _cargaConNivel90Edi,
          ),
        ],
      );
      final log = _MemoryLog([op]);
      final local = _MemoryLocalVessel();

      await tester.pumpWidget(ProviderScope(
        overrides: [
          vesselRepositoryProvider.overrideWithValue(_MemoryVesselRepo()),
          movementLogRepositoryProvider.overrideWith((_) async => log),
          localVesselRepositoryProvider.overrideWith((_) async => local),
          activeOperationProvider.overrideWith((_) async => op),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(builder: (context, ref, _) {
              return Column(children: [
                TextButton(
                  key: const ValueKey('modo-carga'),
                  onPressed: () => ref
                      .read(bayPlanModeProvider.notifier)
                      .state = BayPlanMode.loading,
                  child: const Text('Carga'),
                ),
                Expanded(child: BayPlanView(voyage: arrivalVoyage)),
              ]);
            }),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('modo-carga')));
      await tester.pumpAndSettle();

      expect(find.text('90'), findsWidgets);
      expect(find.byKey(const ValueKey('outside-reserved-geometry-notice')),
          findsNothing);
      expect(find.byKey(const ValueKey('outside-geometry-notice')),
          findsNothing);
    });

    testWidgets(
        'openOperationSource abre el plan de carga con nivel 90 sin quedar atrapado en previo',
        (tester) async {
      final arrivalVoyage = e2Plan(_llegadaHasta88Edi);
      final profile88 = VesselProfile.proposeFrom(arrivalVoyage)
          .copyWith(geometry: _geometriaHasta88());
      final op = Operation(
        id: 'op-piloto5-open',
        vesselName: arrivalVoyage.vessel.name,
        voyageNumber: arrivalVoyage.voyageNumber,
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1, 8),
        published: true,
        profile: profile88,
        sources: [
          OperationSource(
            kind: OperationSourceKind.arrivalBaplie,
            fileName: 'llegada.edi',
            content: _llegadaHasta88Edi,
          ),
          OperationSource(
            kind: OperationSourceKind.loadingBaplie,
            fileName: 'carga90.edi',
            content: _cargaConNivel90Edi,
          ),
        ],
      );
      final log = E2Bitacora([op]);
      final local = _MemoryLocalVessel();

      late WidgetRef capturedRef;
      await tester.pumpWidget(ProviderScope(
        overrides: [
          vesselRepositoryProvider.overrideWithValue(_MemoryVesselRepo()),
          movementLogRepositoryProvider.overrideWith((_) async => log),
          localVesselRepositoryProvider.overrideWith((_) async => local),
        ],
        child: MaterialApp(
          home: Consumer(builder: (context, ref, _) {
            capturedRef = ref;
            return const SizedBox.shrink();
          }),
        ),
      ));

      final error = await openOperationSource(
          capturedRef, op, OperationSourceKind.loadingBaplie);
      expect(error, isNull);
      final notifier = capturedRef.read(voyageNotifierProvider.notifier);
      expect(notifier.isPreview, isFalse);
      expect(notifier.publishedVoyage?.geometry?.deckTiers, contains(90));
    });

    testWidgets(
        'Guardia D1: abrir BAPLIE con nivel 90 en previo normal de oficina sigue detectando fueraDelPerfil',
        (tester) async {
      final arrivalVoyage = e2Plan(_llegadaHasta88Edi);
      final profile88 = VesselProfile.proposeFrom(arrivalVoyage).copyWith(
        geometry: _geometriaHasta88(),
        origin: VesselProfileOrigin.declaredByUser,
      );
      final log = _MemoryLog(const []);
      final local = _MemoryLocalVessel();
      await local.saveProfile(profile88, nameMatchConfirmed: true);

      late WidgetRef capturedRef;
      await tester.pumpWidget(ProviderScope(
        overrides: [
          vesselRepositoryProvider.overrideWithValue(_MemoryVesselRepo()),
          movementLogRepositoryProvider.overrideWith((_) async => log),
          localVesselRepositoryProvider.overrideWith((_) async => local),
        ],
        child: MaterialApp(
          home: Consumer(builder: (context, ref, _) {
            capturedRef = ref;
            return const SizedBox.shrink();
          }),
        ),
      ));

      final notifier = capturedRef.read(voyageNotifierProvider.notifier);
      final result = await notifier.parseBaplieContent(_cargaConNivel90Edi,
          fileName: 'carga90.edi');
      expect(result.preview, isTrue);
      expect(notifier.previewReason, PreviewReason.fueraDelPerfil);
    });
  });

  group('D2 · O-147-13: bloqueo de registro y Deshacer con operación cerrada', () {
    test('isOperationClosed detecta cierre local o por SyncStatus', () {
      final openOp = Operation(
        id: 'op-1',
        vesselName: 'MV PRUEBA',
        voyageNumber: '001E',
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1),
        published: true,
      );
      final closedOp = openOp.copyWith(closedAt: DateTime.utc(2026, 12, 1, 10));
      const openStatus = SyncStatus(SyncState.upToDate);
      const closedStatus = SyncStatus(SyncState.upToDate, closed: true);

      expect(isOperationClosed(openOp, openStatus), isFalse);
      expect(isOperationClosed(closedOp, openStatus), isTrue);
      expect(isOperationClosed(openOp, closedStatus), isTrue);
      expect(isOperationClosed(null, closedStatus), isTrue);
      expect(isOperationClosed(null, null), isFalse);
    });

    test(
        'appendMovement y annulMovement bloquean si la operación está cerrada en local (incl. Deshacer)',
        () async {
      final closedOp = Operation(
        id: 'op-closed',
        vesselName: 'MV PRUEBA',
        voyageNumber: '001E',
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1, 8),
        closedAt: DateTime.utc(2026, 12, 1, 9),
        published: true,
      );
      final log = _MemoryLog([closedOp]);
      const author = MovementAuthor(
          uid: 'dock-1', name: 'Muelle', role: OperatorRole.dock);

      final res = await appendMovement(
        log,
        MovementDraft.discharge('op-closed', t147Matricula(1), '0300182'),
        author,
      );
      expect(res.record, isNull);
      expect(res.error, closedOperationReadOnlyMessage);
      expect(await log.watch('op-closed').first, isEmpty);

      final fakeMovement = Movement(
        id: 'm-1',
        operationId: 'op-closed',
        type: MovementType.discharge,
        target: 'C:${t147Matricula(1)}',
        payload: const {'position': '0300182', 'restow': false},
        author: author,
        deviceId: 'dev-1',
        sequence: 1,
        createdAt: DateTime.utc(2026, 12, 1, 8, 30),
      );
      final undoError =
          await annulMovement(log, fakeMovement, markedByMistake, author);
      expect(undoError, closedOperationReadOnlyMessage);
      expect(await log.watch('op-closed').first, isEmpty);
    });

    test('Flujo offline T-143: operación abierta en local sigue permitiendo anexar',
        () async {
      final openOp = Operation(
        id: 'op-offline',
        vesselName: 'MV PRUEBA',
        voyageNumber: '001E',
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1, 8),
        published: true,
      );
      final log = _MemoryLog([openOp]);
      const author = MovementAuthor(
          uid: 'dock-1', name: 'Muelle', role: OperatorRole.dock);

      final res = await appendMovement(
        log,
        MovementDraft.discharge('op-offline', t147Matricula(1), '0300182'),
        author,
      );
      expect(res.error, isNull);
      expect(res.record, isNotNull);
    });

    testWidgets(
        'onDischargeTap y chooseLoadingRow muestran aviso de solo consulta con operación cerrada',
        (tester) async {
      final voyage = e2Plan(_llegadaHasta88Edi)
          .withGeometry(_geometriaHasta88(), portOfCall: 'GTSTC');
      final closedOp = Operation(
        id: 'op-closed-ui',
        vesselName: voyage.vessel.name,
        voyageNumber: voyage.voyageNumber,
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1, 8),
        closedAt: DateTime.utc(2026, 12, 1, 9),
        published: true,
        sources: [
          OperationSource(
            kind: OperationSourceKind.arrivalBaplie,
            fileName: 'llegada.edi',
            content: _llegadaHasta88Edi,
          ),
        ],
      );
      final log = _MemoryLog([closedOp]);
      final container = voyage.bays[30]!.containers.first;

      await tester.pumpWidget(ProviderScope(
        overrides: [
          vesselRepositoryProvider.overrideWithValue(_MemoryVesselRepo()),
          movementLogRepositoryProvider.overrideWith((_) async => log),
          activeOperationProvider.overrideWith((_) async => closedOp),
          syncStatusProvider.overrideWith(
              (_) => Stream.value(const SyncStatus(SyncState.upToDate, closed: true))),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(builder: (context, ref, _) {
              ref.watch(dischargeProgressProvider(voyage));
              ref.watch(activeOperationProvider);
              ref.watch(syncStatusProvider);
              return Column(children: [
                TextButton(
                  key: const ValueKey('tap-descarga'),
                  onPressed: () => onDischargeTap(context, ref, voyage, container,
                      openDetails: () {}),
                  child: const Text('Tocar descarga'),
                ),
                TextButton(
                  key: const ValueKey('tap-vacio'),
                  onPressed: () => chooseLoadingRow(context, ref, voyage,
                      empties: true),
                  child: const Text('Asignar vacío'),
                ),
              ]);
            }),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('tap-descarga')));
      await tester.pumpAndSettle();
      expect(find.text(closedOperationReadOnlyMessage), findsOneWidget);
      expect(await log.watch('op-closed-ui').first, isEmpty);

      await tester.tap(find.byKey(const ValueKey('tap-vacio')));
      await tester.pumpAndSettle();
      expect(find.text(closedOperationReadOnlyMessage), findsOneWidget);
    });

    testWidgets(
        'HatchOperationPage y ChangeRequestsPage reflejan cierre por SyncStatus',
        (tester) async {
      final voyage = e2Plan(_llegadaHasta88Edi)
          .withGeometry(_geometriaHasta88(), portOfCall: 'GTSTC');
      final openLocalOp = Operation(
        id: 'op-sync-closed',
        vesselName: voyage.vessel.name,
        voyageNumber: voyage.voyageNumber,
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1, 8),
        published: true,
        sources: [
          OperationSource(
            kind: OperationSourceKind.arrivalBaplie,
            fileName: 'llegada.edi',
            content: _llegadaHasta88Edi,
          ),
        ],
      );
      final log = _MemoryLog([openLocalOp]);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          vesselRepositoryProvider.overrideWithValue(_MemoryVesselRepo()),
          movementLogRepositoryProvider.overrideWith((_) async => log),
          activeOperationProvider.overrideWith((_) async => openLocalOp),
          syncStatusProvider.overrideWith(
              (_) => Stream.value(const SyncStatus(SyncState.upToDate, closed: true))),
          operatorProvider.overrideWith((_) => Stream.value(const Operator(
                uid: 'dock-1',
                name: 'Muelle',
                role: OperatorRole.dock,
                authorized: true,
              ))),
        ],
        child: MaterialApp(home: ChangeRequestsPage(voyage: voyage)),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Operación cerrada.'), findsOneWidget);
      expect(find.byKey(const ValueKey('new-change-request')), findsNothing);
    });

    testWidgets('HatchOperationPage refleja cierre por SyncStatus',
        (tester) async {
      final voyage = e2Plan(_llegadaHasta88Edi)
          .withGeometry(_geometriaHasta88(), portOfCall: 'GTSTC');
      final openLocalOp = Operation(
        id: 'op-sync-closed-hatch',
        vesselName: voyage.vessel.name,
        voyageNumber: voyage.voyageNumber,
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1, 8),
        published: true,
        sources: [
          OperationSource(
            kind: OperationSourceKind.arrivalBaplie,
            fileName: 'llegada.edi',
            content: _llegadaHasta88Edi,
          ),
        ],
      );
      final log = _MemoryLog([openLocalOp]);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          vesselRepositoryProvider.overrideWithValue(_MemoryVesselRepo()),
          movementLogRepositoryProvider.overrideWith((_) async => log),
          activeOperationProvider.overrideWith((_) async => openLocalOp),
          syncStatusProvider.overrideWith(
              (_) => Stream.value(const SyncStatus(SyncState.upToDate, closed: true))),
        ],
        child: MaterialApp(home: HatchOperationPage(voyage: voyage)),
      ));
      await tester.pumpAndSettle();
      expect(find.text(closedOperationReadOnlyMessage), findsOneWidget);
    });
  });

  group('D3 · O-147-12: código estructurado, diálogo por rol y 10 s', () {
    test('OperationSources.save lanza ValidationFailure con closedOperationCode',
        () async {
      final voyage = e2Plan(_llegadaHasta88Edi)
          .withGeometry(_geometriaHasta88(), portOfCall: 'GTSTC');
      final closedOp = Operation(
        id: 'op-closed-code',
        vesselName: voyage.vessel.name,
        voyageNumber: voyage.voyageNumber,
        portOfCall: 'GTSTC',
        createdAt: DateTime.utc(2026, 12, 1, 8),
        closedAt: DateTime.utc(2026, 12, 1, 9),
        published: true,
        sources: [
          OperationSource(
            kind: OperationSourceKind.arrivalBaplie,
            fileName: 'llegada.edi',
            content: _llegadaHasta88Edi,
          ),
        ],
      );
      final log = _MemoryLog([closedOp]);

      await expectLater(
        () => OperationSources.save(
          log,
          voyage,
          'GTSTC',
          OperationSource(
            kind: OperationSourceKind.loadingBaplie,
            fileName: 'carga90.edi',
            content: _cargaConNivel90Edi,
          ),
        ),
        throwsA(isA<ValidationFailure>()
            .having((f) => f.code, 'code', OperationSources.closedOperationCode)
            .having((f) => f.message, 'message',
                OperationSources.closedMessage())),
      );
    });

    testWidgets(
        'mostrarDialogoOperacionCerrada diferencia oficina vs muelle y navega a Nube y cuenta',
        (tester) async {
      var fueANube = 0;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(children: [
              TextButton(
                key: const ValueKey('abrir-oficina'),
                onPressed: () => mostrarDialogoOperacionCerrada(
                  context,
                  enElMuelle: false,
                  onIrANube: () => fueANube++,
                ),
                child: const Text('Oficina'),
              ),
              TextButton(
                key: const ValueKey('abrir-muelle'),
                onPressed: () => mostrarDialogoOperacionCerrada(
                  context,
                  enElMuelle: true,
                  onIrANube: () => fueANube++,
                ),
                child: const Text('Muelle'),
              ),
            ]),
          ),
        ),
      ));

      // Oficina
      await tester.tap(find.byKey(const ValueKey('abrir-oficina')));
      await tester.pumpAndSettle();
      expect(find.text('Operación ya cerrada'), findsOneWidget);
      expect(find.textContaining('empieza una operación nueva'), findsOneWidget);
      await tester
          .tap(find.byKey(const ValueKey('dialogo-operacion-cerrada-ir-nube')));
      await tester.pumpAndSettle();
      expect(fueANube, 1);

      // Muelle
      await tester.tap(find.byKey(const ValueKey('abrir-muelle')));
      await tester.pumpAndSettle();
      expect(find.text('Operación ya cerrada'), findsOneWidget);
      expect(find.textContaining('En el muelle no se empieza otra'),
          findsOneWidget);
      expect(find.textContaining('empieza una operación nueva'), findsNothing);
      await tester
          .tap(find.byKey(const ValueKey('dialogo-operacion-cerrada-ir-nube')));
      await tester.pumpAndSettle();
      expect(fueANube, 2);
    });

    test('avisoDelViaje usa 10 s en textos largos (>120) y 4 s en textos cortos',
        () {
      final corto = avisoDelViaje(texto: 'Aviso corto.');
      expect(corto.duration, const Duration(milliseconds: 4000));

      final largo = avisoDelViaje(
        texto: 'A' * 125,
      );
      expect(largo.duration, const Duration(seconds: 10));

      final explicito = avisoDelViaje(
        texto: 'A' * 125,
        duracion: const Duration(seconds: 6),
      );
      expect(explicito.duration, const Duration(seconds: 6));
    });
  });
}
