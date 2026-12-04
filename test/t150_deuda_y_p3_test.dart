// T-150 · Deuda técnica de herramientas y cierre de observaciones P3
// (SPRINT-4.md, decisión 10.185; una sola entrega quirúrgica).
//
// Solo datos sintéticos (TSTU…): nada de almacén real, nube ni corpus. Cubre:
//  - O-143-3: nada bajo tool/ depende de build/ y analysis_options.yaml
//    excluye build/** sin relajar un lint ni excluir lib/, test/ o tool/;
//  - O-128-1: tool/t93_msix.ps1 lee msix_version del pubspec.yaml cuando no
//    recibe -Version (se prueba la función real de PowerShell, sin compilar);
//  - T147-E3-01 a T147-E3-04 (10.178), de la entrega 3 de T-147;
//  - los dos P3 de la entrega 1 del Bloque 2 (10.183): llaves normalizadas en
//    app.dart y conteo de los comentarios de tool/t149_reglas.mjs;
//  - test/t102_weight_display_test.dart borra su carpeta de %TEMP%.
import 'dart:async';
import 'dart:io';

import 'package:baystream/core/app.dart';
import 'package:baystream/core/design/design.dart';
import 'package:baystream/core/errors/failures.dart';
import 'package:baystream/features/vessel/data/services/baplie_parser_service.dart';
import 'package:baystream/features/vessel/domain/entities/entities.dart';
import 'package:baystream/features/vessel/domain/repositories/local_vessel_repository.dart';
import 'package:baystream/features/vessel/domain/repositories/operation_sync_repository.dart';
import 'package:baystream/features/vessel/presentation/formatters/operation_text.dart';
import 'package:baystream/features/vessel/presentation/pages/vessel_overview_page.dart';
import 'package:baystream/features/vessel/presentation/providers/discharge_provider.dart';
import 'package:baystream/features/vessel/presentation/providers/loading_operation_provider.dart';
import 'package:baystream/features/vessel/presentation/providers/movement_log_provider.dart';
import 'package:baystream/features/vessel/presentation/providers/sync_providers.dart';
import 'package:baystream/features/vessel/presentation/providers/vessel_providers.dart';
import 'package:baystream/features/vessel/presentation/providers/voyage_ui_state.dart';
import 'package:baystream/features/vessel/presentation/widgets/discharge_controls.dart';
import 'package:baystream/features/vessel/presentation/widgets/hatch_operation_controls.dart';
import 'package:baystream/features/vessel/presentation/widgets/loading_controls.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/local_profile_test_support.dart';
import 'support/t147_listado_support.dart';
import 'support/t147e2_support.dart';
import 't84_hatch_operation_test.dart' show t84Loading, t84Operation;

// --------------------------------------------------------- entradas sintéticas

final _llegada88 = e2PlanEdi([
  e2Grupo('0300182', t147Matricula(21), '45G1', 'GTSTC', 'LNH', carga: 'HNPCR'),
]);

/// Un plan de carga con una reserva en el nivel 90, fuera de [_geometria88].
final _carga90 = e2PlanEdi([
  e2Grupo('0300182', t147Matricula(23), '45G1', 'USHOU', 'GTSTC'),
  e2Reserva('0300190', '45G1', 'USHOU', 'GTSTC'),
]);

VesselGeometry _geometria88() => const VesselGeometry(
      portRows: 2,
      starboardRows: 2,
      holdTiers: [2, 4],
      deckTiers: [82, 84, 86, 88],
    );

/// Una operación publicada de la escala del archivo, abierta o cerrada.
Operation _operacion(String id, VesselVoyage viaje, {bool cerrada = false}) =>
    Operation(
      id: id,
      vesselName: viaje.vessel.name,
      voyageNumber: viaje.voyageNumber,
      portOfCall: 'GTSTC',
      createdAt: DateTime.utc(2026, 12, 1, 8),
      closedAt: cerrada ? DateTime.utc(2026, 12, 1, 9) : null,
      published: true,
    );

const _abierta = SyncStatus(SyncState.upToDate);
const _cerrada = SyncStatus(SyncState.upToDate, closed: true);

// -------------------------------------------------------------------- dobles

/// La bitácora del equipo en memoria. `getOperation` responde con lo que
/// «tiene guardado», como la de Hive: es lo que mira `appendMovement`.
class _Bitacora extends E2Bitacora {
  final Map<String, List<MovementRecord>> movimientos = {};
  final Map<String, Operation> guardadas;
  final _cambios = StreamController<String>.broadcast();
  var _secuencia = 0;

  _Bitacora(List<Operation> super.inicial)
      : guardadas = {for (final o in inicial) o.id: o};

  List<MovementRecord> de(String id) =>
      List.unmodifiable(movimientos[id] ?? const []);

  /// Lo que ven `OperationSources.find` y las derivaciones: lo guardado.
  @override
  Future<Either<Failure, List<Operation>>> getOperations() async =>
      Right(guardadas.values.toList());

  @override
  Future<Either<Failure, Operation?>> getOperation(String id) async =>
      Right(guardadas[id]);

  @override
  Future<Either<Failure, void>> saveOperation(Operation operation) async {
    guardadas[operation.id] = operation;
    return super.saveOperation(operation);
  }

  @override
  Future<Either<Failure, MovementRecord>> append(
      MovementDraft draft, MovementAuthor author) async {
    final lista = movimientos.putIfAbsent(draft.operationId, () => []);
    final registro = MovementRecord(
        Movement(
          id: 'm-${++_secuencia}',
          operationId: draft.operationId,
          type: draft.type,
          target: draft.target,
          payload: draft.payload,
          author: author,
          deviceId: 'dev-t150',
          sequence: _secuencia,
          createdAt: DateTime.utc(2026, 12, 4, 12, _secuencia),
        ),
        SendState.pending);
    lista.add(registro);
    _cambios.add(draft.operationId);
    return Right(registro);
  }

  /// Avisa de cada anexo, como la de Hive: la hoja vuelve a derivar su estado.
  @override
  Stream<List<MovementRecord>> watch(String operationId) async* {
    yield de(operationId);
    await for (final cambiada in _cambios.stream) {
      if (cambiada == operationId) yield de(operationId);
    }
  }
}

/// El almacén local del equipo, en memoria.
class _AlmacenLocal implements LocalVesselRepository {
  final List<VesselProfile> perfiles = [];
  final List<VesselVoyage> viajes = [];
  String? ultimaEscala;

  @override
  Future<Either<Failure, List<VesselProfile>>> getAllProfiles() async =>
      Right(List.unmodifiable(perfiles));

  @override
  Future<Either<Failure, void>> saveProfile(VesselProfile profile,
      {bool nameMatchConfirmed = false}) async {
    perfiles.removeWhere((p) => p.key == profile.key);
    perfiles.add(profile);
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<VesselVoyage>>> getAllVoyages() async =>
      Right(List.unmodifiable(viajes));

  @override
  Future<Either<Failure, void>> saveVoyage(VesselVoyage voyage) async {
    viajes.removeWhere((v) => v.id == voyage.id);
    viajes.insert(0, voyage);
    return const Right(null);
  }

  @override
  Future<Either<Failure, String?>> getLastConfirmedPortOfCall() async =>
      Right(ultimaEscala);

  @override
  Future<Either<Failure, void>> setLastConfirmedPortOfCall(String? port) async {
    ultimaEscala = port;
    return const Right(null);
  }

  /// Como el de Hive: coincide por identidad, y sin ella propone los perfiles
  /// que llevan el mismo nombre.
  @override
  Future<Either<Failure, VesselProfileLookup>> findProfileFor(
      Vessel vessel) async {
    final automatico = perfiles
        .where((p) => p.identity.matchesAutomatically(vessel.profileIdentity))
        .firstOrNull;
    if (automatico != null) {
      return Right(VesselProfileLookup(automaticMatch: automatico));
    }
    return Right(VesselProfileLookup(
        nameCandidates: perfiles
            .where((p) =>
                p.vesselName.trim().toUpperCase() ==
                vessel.name.trim().toUpperCase())
            .toList()));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// El almacén del homónimo de T147-E3-03: dos perfiles guardados con el nombre
/// del archivo y con **otro** IMO cada uno (ninguno coincide por identidad, así
/// que el buque solo se distingue por su nombre), y el último viaje confirmado
/// del primero en esta escala: sin eso no se intenta la publicación directa y
/// nunca se llega al rechazo.
_AlmacenLocal _conHomonia() {
  final viaje = BaplieParserService().parse(_llegada88);
  final perfiles = [
    for (final imo in ['1111111', '2222222'])
      VesselProfile(
        identity:
            VesselIdentity(source: VesselIdentitySource.imo, value: imo),
        vesselName: viaje.vessel.name,
        geometry: _geometria88(),
        origin: VesselProfileOrigin.declaredByUser,
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
  ];
  return _AlmacenLocal()
    ..perfiles.addAll(perfiles)
    ..viajes.add(viaje
        .withGeometry(_geometria88(), portOfCall: 'GTSTC')
        .copyWith(vesselProfileKey: perfiles.first.key))
    ..ultimaEscala = 'GTSTC';
}

/// Un contenedor con los repositorios en memoria, para hablar con el
/// `VoyageNotifier` sin pantalla.
ProviderContainer _contenedor(_Bitacora bitacora, _AlmacenLocal almacen) {
  final contenedor = ProviderContainer(overrides: [
    vesselRepositoryProvider.overrideWithValue(ParserOnlyRepository()),
    localVesselRepositoryProvider.overrideWith((_) async => almacen),
    movementLogRepositoryProvider.overrideWith((_) async => bitacora),
  ]);
  addTearDown(contenedor.dispose);
  return contenedor;
}

/// Carga otro BAPLIE por la entrada real de la página de inicio.
class _ReplicaDeCarga extends VoyageNotifier {
  final String contenido;
  _ReplicaDeCarga(this.contenido);
  @override
  Future<LoadFileResult> loadVesselFromFile() =>
      parseBaplieContent(contenido, fileName: 'homonimo.edi');
}

/// Las pantallas de tapa y de carga de T-84 sobre la bitácora en memoria: la
/// operación es la que arma `t84Operation` con lo que haya en ella, y el
/// estado del motor lo controla la prueba por [estados].
Widget _conT84(_Bitacora bitacora, Stream<SyncStatus> estados,
        {required Widget home}) =>
    ProviderScope(
      overrides: [
        movementLogRepositoryProvider.overrideWith((_) async => bitacora),
        loadingOperationProvider(t84Loading).overrideWith((ref) async* {
          await for (final registros in bitacora.watch('op')) {
            yield t84Operation(registros.map((r) => r.movement));
          }
        }),
        activeOperationProvider.overrideWith((_) async => null),
        syncStatusProvider.overrideWith((_) => estados),
      ],
      child: MaterialApp(home: home),
    );

/// El botón «Deshacer» de un aviso, no el de la hoja.
Finder _enElAviso(String texto) => find.descendant(
    of: find.byType(SnackBar), matching: find.text(texto));

/// Pantalla alta: la hoja de tapas es una lista perezosa y la tarjeta del
/// conflicto, que va al final, no se construye si no cabe.
void _pantallaAlta(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('O-143-3 · tool/ no depende de build/ y build/ sale del análisis', () {
    test(
        'analysis_options.yaml excluye build/** sin tocar lints ni lib, test, tool',
        () {
      final texto = File('analysis_options.yaml').readAsStringSync();
      expect(texto, contains('include: package:flutter_lints/flutter.yaml'));
      final analizador = texto.substring(texto.indexOf('analyzer:'));
      final exclusion = analizador.substring(analizador.indexOf('exclude:'),
          analizador.indexOf('errors:'));
      final exclusiones = RegExp(r'^\s{4}-\s*"?([^"\s#]+)"?\s*\r?$',
              multiLine: true)
          .allMatches(exclusion)
          .map((m) => m.group(1)!)
          .toList();
      expect(exclusiones, contains('build/**'));
      for (final carpeta in ['lib/', 'test/', 'tool/']) {
        expect(exclusiones.any((e) => e.contains(carpeta)), isFalse,
            reason: 'no se excluye $carpeta');
      }
      // Lo que ya había sigue igual.
      expect(exclusiones, contains('**/*.g.dart'));
      expect(exclusiones, contains('**/*.freezed.dart'));
      expect(analizador, contains('invalid_annotation_target: ignore'));
      // Ninguna regla de lint se relajó: son las 31 de la base (c0b0ad2).
      final reglas = RegExp(r'^\s{4}-\s*([a-z_]+)\s*\r?$', multiLine: true)
          .allMatches(texto.substring(
              texto.indexOf('linter:'), texto.indexOf('analyzer:')))
          .map((m) => m.group(1)!)
          .toList();
      expect(reglas, [
        'always_declare_return_types',
        'avoid_empty_else',
        'avoid_print',
        'avoid_relative_lib_imports',
        'avoid_slow_async_io',
        'avoid_type_to_string',
        'avoid_types_as_parameter_names',
        'avoid_web_libraries_in_flutter',
        'cancel_subscriptions',
        'close_sinks',
        'collection_methods_unrelated_type',
        'comment_references',
        'control_flow_in_finally',
        'empty_statements',
        'hash_and_equals',
        'literal_only_boolean_expressions',
        'no_adjacent_strings_in_list',
        'no_duplicate_case_values',
        'no_logic_in_create_state',
        'prefer_void_to_null',
        'throw_in_finally',
        'unnecessary_statements',
        'unrelated_type_equality_checks',
        'use_build_context_synchronously',
        'valid_regexps',
        'prefer_const_constructors',
        'prefer_const_declarations',
        'prefer_final_fields',
        'prefer_final_locals',
        'sort_child_properties_last',
        'use_key_in_widget_constructors',
      ]);
    });

    test('ningún Dart de tool/ importa, exporta ni parte de build/', () {
      final darts = Directory('tool')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));
      final patron = RegExp(r"^\s*(import|export|part)\s+'[^']*build/",
          multiLine: true);
      final dependientes = <String>[
        for (final archivo in darts)
          if (patron.hasMatch(archivo.readAsStringSync())) archivo.path,
      ];
      expect(dependientes, isEmpty);
    });

    test('el banco de T-124 recibe sus entradas y el generador escribe la entrada',
        () {
      final banco = File('tool/t124_main.dart').readAsStringSync();
      expect(banco, isNot(contains('t124_entradas.dart')));
      expect(banco, contains('void bancoT124('));
      final generador = File('tool/t124_entradas.py').readAsStringSync();
      expect(generador, contains("import '../../tool/t124_main.dart';"));
      expect(generador, contains('bancoT124('));
      expect(generador, contains('t124_main.dart'));
    });
  });

  group('O-128-1 · tool/t93_msix.ps1 lee msix_version del pubspec', () {
    test('-Version ya no trae 1.0.0.0 por omisión: sin él manda el pubspec', () {
      final script = File('tool/t93_msix.ps1').readAsStringSync();
      expect(script, isNot(contains(r"[string]$Version = '")));
      expect(script, contains(r'[string]$Version,'));
      expect(script, contains(r"$PSBoundParameters.ContainsKey('Version')"));
      expect(script, contains('Get-MsixVersionDelPubspec -Ruta'));
      // La validación de siempre sigue después de resolver la versión, y
      // vale también para la que sale del pubspec.
      final validar =
          script.indexOf(r"if ($Version -notmatch '^\d+\.\d+\.\d+\.0$')");
      expect(validar, greaterThan(0));
      expect(script.indexOf("ContainsKey('Version')"), lessThan(validar));
    });

    /// Corre la función real de PowerShell sobre un pubspec, sin compilar nada.
    Future<ProcessResult> resolver(String pubspec) {
      final carpeta = Directory.systemTemp.createTempSync('t150-msix-');
      addTearDown(() => carpeta.deleteSync(recursive: true));
      File('${carpeta.path}/resolver.ps1').writeAsStringSync(r'''
param([string]$Biblioteca, [string]$Pubspec)
. $Biblioteca
try {
    Get-MsixVersionDelPubspec -Ruta $Pubspec
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
''');
      return Process.run('powershell.exe', [
        '-NoProfile',
        '-ExecutionPolicy',
        'Bypass',
        '-File',
        '${carpeta.path}/resolver.ps1',
        '-Biblioteca',
        File('tool/t93_version.ps1').absolute.path,
        '-Pubspec',
        pubspec,
      ]);
    }

    test('con el pubspec.yaml del repositorio devuelve su msix_version',
        () async {
      final r = await resolver(File('pubspec.yaml').absolute.path);
      final esperada = RegExp(r'^\s*msix_version:\s*(\S+)\s*$', multiLine: true)
          .firstMatch(File('pubspec.yaml').readAsStringSync())!
          .group(1);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect((r.stdout as String).trim(), esperada);
    }, skip: Platform.isWindows ? null : 'PowerShell es de Windows');

    test('lee msix_version de un pubspec sintético y exige X.Y.Z.W', () async {
      final carpeta = Directory.systemTemp.createTempSync('t150-msix-');
      addTearDown(() => carpeta.deleteSync(recursive: true));
      File('${carpeta.path}/bien.yaml').writeAsStringSync(
          'version: 2.3.4+7\nmsix_config:\n  msix_version: 2.3.4.0\n');
      final bien = await resolver('${carpeta.path}/bien.yaml');
      expect(bien.exitCode, 0, reason: '${bien.stderr}');
      expect((bien.stdout as String).trim(), '2.3.4.0');

      // Sin la forma X.Y.Z.W y sin la línea, falla y dice qué falta.
      File('${carpeta.path}/corto.yaml').writeAsStringSync(
          'version: 2.3.4+7\nmsix_config:\n  msix_version: 2.3.4\n');
      final corto = await resolver('${carpeta.path}/corto.yaml');
      expect(corto.exitCode, isNot(0));
      expect('${corto.stderr}', contains('X.Y.Z.W'));

      File('${carpeta.path}/sin.yaml').writeAsStringSync('version: 2.3.4+7\n');
      final sin = await resolver('${carpeta.path}/sin.yaml');
      expect(sin.exitCode, isNot(0));
      expect('${sin.stderr}', contains('msix_version'));
    }, skip: Platform.isWindows ? null : 'PowerShell es de Windows');
  });

  group('T147-E3-01 · «Deshacer» con el cierre conocido solo por el motor', () {
    testWidgets(
        'el aviso de descarga no escribe la anulación si la bitácora aún no guardó el cierre',
        (tester) async {
      final llegada =
          e2Plan(_llegada88).withGeometry(_geometria88(), portOfCall: 'GTSTC');
      final bitacora = _Bitacora([_operacion('op-t150-descarga', llegada)]);
      final estados = StreamController<SyncStatus>.broadcast();
      addTearDown(estados.close);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          vesselRepositoryProvider.overrideWithValue(ParserOnlyRepository()),
          movementLogRepositoryProvider.overrideWith((_) async => bitacora),
          activeOperationProvider.overrideWith(
              (_) async => bitacora.guardadas['op-t150-descarga']),
          syncStatusProvider.overrideWith((_) => estados.stream),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(builder: (context, ref, _) {
              ref.watch(dischargeProgressProvider(llegada));
              ref.watch(activeOperationProvider);
              ref.watch(syncStatusProvider);
              return TextButton(
                key: const ValueKey('t150-descargar'),
                onPressed: () => onDischargeTap(context, ref, llegada,
                    llegada.bays[30]!.containers.first,
                    openDetails: () {}),
                child: const Text('Descargar'),
              );
            }),
          ),
        ),
      ));
      estados.add(_abierta);
      await tester.pumpAndSettle();

      // Con la operación abierta, el aviso trae «Deshacer».
      await tester.tap(find.byKey(const ValueKey('t150-descargar')));
      await tester.pumpAndSettle();
      expect(find.text('Deshacer'), findsOneWidget);
      expect(bitacora.de('op-t150-descarga'), hasLength(1));

      // El motor ya sabe que la operación cerró, pero el guardado del cierre en
      // la bitácora falló (fallo de disco de T-143, corrección 2).
      estados.add(_cerrada);
      await tester.pump();
      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();
      expect(bitacora.guardadas['op-t150-descarga']!.closed, isFalse,
          reason: 'el montaje sigue sin el cierre en la bitácora');
      expect(bitacora.de('op-t150-descarga'), hasLength(1),
          reason: 'no se escribe la anulación en una operación cerrada');
      expect(find.textContaining('No se deshizo'), findsOneWidget);
    });

    testWidgets('el aviso de tapa no escribe la anulación con la operación cerrada',
        (tester) async {
      final bitacora = _Bitacora(const []);
      final estados = StreamController<SyncStatus>.broadcast();
      addTearDown(estados.close);
      await tester.pumpWidget(_conT84(bitacora, estados.stream,
          home: HatchOperationPage(voyage: t84Loading, initialBay: 3)));
      estados.add(_abierta);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('hatch-remove-T:3-1')));
      await tester.pumpAndSettle();
      expect(bitacora.de('op'), hasLength(1));
      expect(_enElAviso('Deshacer'), findsOneWidget);

      estados.add(_cerrada);
      await tester.pump();
      await tester.tap(_enElAviso('Deshacer'));
      await tester.pumpAndSettle();
      expect(bitacora.de('op'), hasLength(1),
          reason: 'no se escribe la anulación en una operación cerrada');
      // Esta hoja no avisa con un SnackBar: escribe el error en su cuerpo, que
      // con la operación cerrada ya traía el aviso de solo consulta.
      expect(find.text(closedOperationReadOnlyMessage), findsNWidgets(2));
    });

    /// La hoja de carga de T-84 con un botón que abre su formulario. Los
    /// proveedores del estado del motor se mantienen vivos desde el arranque:
    /// el canal es de difusión y descarta lo que emite sin oyentes.
    Future<void> montarCarga(WidgetTester tester, _Bitacora bitacora,
        StreamController<SyncStatus> estados) async {
      await tester.pumpWidget(_conT84(bitacora, estados.stream,
          home: Scaffold(
        body: Consumer(builder: (context, ref, _) {
          ref.watch(activeOperationProvider);
          ref.watch(syncStatusProvider);
          final operation = ref.watch(loadingOperationProvider(t84Loading)).value;
          return TextButton(
            key: const ValueKey('t150-abrir-carga'),
            onPressed: operation == null
                ? null
                : () => openLoadingRow(
                    context, ref, t84Loading, operation.list!.byOrder(1)!),
            child: const Text('Cargar'),
          );
        }),
      )));
      estados.add(_abierta);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('t150-abrir-carga')));
      await tester.pumpAndSettle();
    }

    testWidgets(
        'el formulario de carga bloquea si la operación cierra con él abierto',
        (tester) async {
      final bitacora = _Bitacora(const []);
      final estados = StreamController<SyncStatus>.broadcast();
      addTearDown(estados.close);
      await montarCarga(tester, bitacora, estados);
      expect(find.byKey(const ValueKey('loading-confirm')), findsOneWidget);

      // Cierra mientras el formulario está abierto: ni pregunta por la tapa.
      estados.add(_cerrada);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('loading-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Quitar tapa y continuar'), findsNothing);
      expect(bitacora.de('op'), isEmpty);
      expect(find.text(closedOperationReadOnlyMessage), findsOneWidget);
    });

    testWidgets(
        'el aviso de carga no deshace los tres movimientos con la operación cerrada',
        (tester) async {
      final bitacora = _Bitacora(const []);
      final estados = StreamController<SyncStatus>.broadcast();
      addTearDown(estados.close);
      await montarCarga(tester, bitacora, estados);

      // Tapa, descarga y carga: los tres movimientos de T-84.
      await tester.ensureVisible(find.byKey(const ValueKey('loading-confirm')));
      await tester.tap(find.byKey(const ValueKey('loading-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Quitar tapa y continuar'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('hatch-remove-continue')));
      await tester.pumpAndSettle();
      expect(bitacora.de('op'), hasLength(3));
      expect(find.text('Deshacer'), findsOneWidget);

      estados.add(_cerrada);
      await tester.pump();
      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();
      expect(bitacora.de('op'), hasLength(3),
          reason: 'ninguno de los tres se anula');
      expect(find.textContaining('No se deshizo'), findsOneWidget);
    });
  });

  group('T147-E3-04 · «Deshacer conflicto» con la operación cerrada', () {
    testWidgets('el botón se deshabilita y ya no abre el motivo', (tester) async {
      _pantallaAlta(tester);
      final bitacora = _Bitacora(const []);
      final estados = StreamController<SyncStatus>.broadcast();
      addTearDown(estados.close);
      await tester.pumpWidget(_conT84(bitacora, estados.stream,
          home: HatchOperationPage(voyage: t84Loading, initialBay: 3)));
      estados.add(_abierta);
      await tester.pumpAndSettle();

      // Reponer sin haber quitado deja un conflicto de tapa.
      await tester.tap(find.byKey(const ValueKey('hatch-replace-T:3-1')));
      await tester.pumpAndSettle();
      expect(bitacora.de('op'), hasLength(1));
      expect(find.text('Deshacer conflicto'), findsOneWidget);

      estados.add(_cerrada);
      await tester.pumpAndSettle();
      final boton = tester.widget<TextButton>(
          find.widgetWithText(TextButton, 'Deshacer conflicto'));
      expect(boton.onPressed, isNull);
      await tester.ensureVisible(find.text('Deshacer conflicto'));
      await tester.tap(find.text('Deshacer conflicto'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('annul-by-mistake')), findsNothing);
      expect(bitacora.de('op'), hasLength(1));
    });
  });

  group('T147-E3-02 · el último error no queda pegajoso', () {
    test(
        'confirmGeometry reinicia lastErrorWasClosedOperation aunque regrese antes',
        () async {
      final bitacora =
          _Bitacora([_operacion('op-t150-pegajoso', e2Plan(_carga90), cerrada: true)]);
      final contenedor = _contenedor(bitacora, _AlmacenLocal());
      final notifier = contenedor.read(voyageNotifierProvider.notifier);

      expect(
          (await notifier.parseBaplieContent(_carga90, fileName: 'carga90.edi'))
              .preview,
          isTrue);
      // La geometría ampliada cubre el nivel 90: llega a publicar y choca con
      // la escala cerrada.
      final cerrado = await notifier.confirmGeometry(
          _geometria88().expandToCover(e2Plan(_carga90).stowagePositions),
          portOfCall: 'GTSTC');
      expect(cerrado, isNotNull);
      expect(notifier.lastErrorWasClosedOperation, isTrue);

      // Un retorno temprano (la geometría no cubre la carga) ya no es el
      // rechazo por cierre: lo que venga después dice lo que pasó esta vez.
      final temprano =
          await notifier.confirmGeometry(_geometria88(), portOfCall: 'GTSTC');
      expect(temprano, contains('deja posiciones del archivo fuera del plano'));
      expect(notifier.lastErrorWasClosedOperation, isFalse);
    });
  });

  group('T147-E3-03 · homónimo sobre escala cerrada: diálogo, no aviso', () {
    test('resolveIdentity marca el rechazo por operación cerrada', () async {
      final bitacora = _Bitacora(
          [_operacion('op-t150-homonimo', e2Plan(_llegada88), cerrada: true)]);
      final almacen = _conHomonia();
      final contenedor = _contenedor(bitacora, almacen);
      final notifier = contenedor.read(voyageNotifierProvider.notifier);

      final primera = await notifier.parseBaplieContent(_llegada88,
          fileName: 'homonimo.edi');
      expect(primera.needsIdentity, isTrue);
      final elegida =
          await notifier.resolveIdentity(almacen.perfiles.first);
      expect(elegida.success, isFalse);
      expect(elegida.closedOperation, isTrue,
          reason: 'el rechazo por escala cerrada se marca como tal');
    });

    testWidgets('la página de inicio abre el diálogo de operación cerrada',
        (tester) async {
      final bitacora = _Bitacora([
        _operacion('op-t150-homonimo-ui', e2Plan(_llegada88), cerrada: true),
      ]);
      final almacen = _conHomonia();
      final notifier = _ReplicaDeCarga(_llegada88);
      tester.view.physicalSize = const Size(1000, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      // La travesía del inicio (DESIGN.md 13.11, regla 7) nunca se asienta;
      // con el movimiento reducido, pumpAndSettle vuelve.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          vesselRepositoryProvider.overrideWithValue(ParserOnlyRepository()),
          localVesselRepositoryProvider.overrideWith((_) async => almacen),
          movementLogRepositoryProvider.overrideWith((_) async => bitacora),
          voyageNotifierProvider.overrideWith(() => notifier),
        ],
        child: const MaterialApp(home: VesselOverviewPage()),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('select-file')));
      await tester.pumpAndSettle();
      expect(notifier.previewReason, PreviewReason.homonimo);
      expect(find.byKey(const ValueKey('preview-banner')), findsOneWidget);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(find.text('Confirma la identidad del buque'), findsOneWidget);

      // El perfil elegido dispara la publicación directa sobre la escala
      // cerrada: diálogo legible por rol, no el aviso de 10 s.
      await tester.tap(find
          .widgetWithText(ListTile, almacen.perfiles.first.vesselName)
          .first);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byKey(const ValueKey('dialogo-operacion-cerrada')),
          findsOneWidget);
      expect(find.text('Operación ya cerrada'), findsOneWidget);
    });
  });

  group('10.183 · los dos P3 de la entrega 1 del Bloque 2', () {
    test('bayStreamTemaClaro y bayStreamTemaOscuro normalizan las llaves', () {
      // La firma ya normalizaba; la tabla que recibe el tema, no.
      final claro =
          bayStreamTemaClaro(asignacionesDePuertos: const {' mxver ': 15});
      final colores = claro.extension<BsColoresSemanticos>()!;
      expect(colores.categorico('MXVER'), colores.categoricos[15]);
      // La firma canónica sigue mandando: es la misma instancia.
      expect(
          identical(claro,
              bayStreamTemaClaro(asignacionesDePuertos: const {'MXVER': 15})),
          isTrue);

      final oscuro =
          bayStreamTemaOscuro(asignacionesDePuertos: const {'pablb': 16});
      final noche = oscuro.extension<BsColoresSemanticos>()!;
      expect(noche.categorico('PABLB'), noche.categoricos[16]);
      expect(
          identical(
              oscuro,
              bayStreamTemaOscuro(
                  asignacionesDePuertos: const {' PABLB ': 16})),
          isTrue);
      // Sin asignaciones, la instancia base exacta (t114_tema_cache_test).
      expect(identical(bayStreamTemaClaro(), bayStreamTemaClaro()), isTrue);
      expect(identical(bayStreamTemaOscuro(), bayStreamTemaOscuro()), isTrue);
    });

    test('los comentarios de conteo de tool/t149_reglas.mjs dicen lo que corre',
        () {
      final fuente = File('tool/t149_reglas.mjs').readAsStringSync();
      final t115 = RegExp("await expect\\('T-115',").allMatches(fuente).length;
      final t149 = RegExp("await expect\\('T-149',").allMatches(fuente).length;
      expect(t115, 23);
      expect(t149, 30);
      expect(fuente, contains('// A · T-115 config/port_colors (23 casos)'));
      expect(fuente,
          contains('// B · T-149 authorized/{uid} y rol de administrador (30 casos)'));
    });

    test('t102: la prueba del PDF sintético borra su carpeta de %TEMP%', () {
      final fuente = File('test/t102_weight_display_test.dart').readAsStringSync();
      expect(fuente,
          contains("Directory.systemTemp.createTempSync('t102-synthetic-')"));
      expect(fuente, contains('addTearDown('));
      expect(fuente, isNot(contains('createTemp(')));
    });
  });
}
