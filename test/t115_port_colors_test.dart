// T-115 · Colores de puerto asignados por la oficina (SPRINT-4.md 10.6 y
// 10.181; DESIGN.md 5.3):
//   - validación estricta de UN/LOCODE (`validarPuertoAsignable`);
//   - guardia de paridad exacta de los 15 puertos fijos entre dominio
//     (`PortColorAssignments`), diseño (`tablaFijaDePuertos`) y reglas
//     (`docs/T149-firestore.rules.propuesta`);
//   - entidad `PortColorAssignments` y caché local en Hive (`_settings`);
//   - `FirestorePortColorsRepository` con `FakeFirebaseFirestore`: primera
//     escritura (`!snap.exists`), concurrencia en ranuras distintas, liberación
//     a `slots: {}`, rechazo por rol `dock`, arranque offline desde caché y
//     vuelta a vacío al perder autorización o cerrar sesión;
//   - caché de tema en `app.dart` + respaldo síncrono seguro en `BayStreamApp`;
//   - interfaz de `ParametersPage` / `PortColorsSection` (oficina, muelle,
//     sin cuenta, 360×800 y 1366×690, claro/oscuro, letra 1.0/1.45/2.0,
//     `meetsGuideline` y capturas sintéticas opcionales con
//     `--dart-define=T115_CAPTURAS=build/t115/e1/capturas`).
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:baystream/core/app.dart';
import 'package:baystream/core/design/design.dart';
import 'package:baystream/core/errors/failures.dart';
import 'package:baystream/features/vessel/data/datasources/hive_vessel_data_source.dart';
import 'package:baystream/features/vessel/data/repositories/firestore_port_colors_repository.dart';
import 'package:baystream/features/vessel/data/repositories/local_vessel_repository_impl.dart';
import 'package:baystream/features/vessel/domain/entities/app_theme_preference.dart';
import 'package:baystream/features/vessel/domain/entities/entities.dart';
import 'package:baystream/features/vessel/domain/repositories/local_vessel_repository.dart';
import 'package:baystream/features/vessel/domain/repositories/port_colors_repository.dart';
import 'package:baystream/features/vessel/domain/repositories/session_repository.dart';
import 'package:baystream/features/vessel/domain/services/un_locode.dart';
import 'package:baystream/features/vessel/presentation/pages/parameters_page.dart';
import 'package:baystream/features/vessel/presentation/providers/port_colors_providers.dart';
import 'package:baystream/features/vessel/presentation/providers/sync_providers.dart';
import 'package:baystream/features/vessel/presentation/providers/theme_preference_provider.dart';
import 'package:baystream/features/vessel/presentation/providers/vessel_providers.dart';
import 'package:baystream/features/vessel/presentation/widgets/port_colors_section.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/t117_oficina_support.dart' show t117CargarFuentes;
import 'support/t129_fake_firestore.dart';

const _capturasDestino = String.fromEnvironment('T115_CAPTURAS');

class _MemorySession implements SessionRepository {
  _MemorySession([this._current]);

  final _changes = StreamController<Operator?>.broadcast();
  Operator? _current;

  @override
  bool get supportsAccounts => true;

  @override
  Operator? get current => _current;

  void setOperator(Operator? next) {
    _current = next;
    _changes.add(next);
  }

  @override
  Stream<Operator?> watchOperator() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<Either<Failure, Operator>> signIn(String email, String password) async =>
      const Left(ServerFailure(message: 'no usado'));

  @override
  Future<Either<Failure, void>> signOut() async {
    setOperator(null);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> sendPasswordReset(String email) async =>
      const Right(null);

  @override
  Future<void> verify() async {}

  @override
  Future<void> dispose() async => _changes.close();
}

class _MemoryLocalCache implements LocalVesselRepository {
  _MemoryLocalCache([this.cached = PortColorAssignments.empty]);

  PortColorAssignments cached;
  int saveCalls = 0;

  @override
  Future<Either<Failure, PortColorAssignments>> getPortColorAssignments() async =>
      Right(cached);

  @override
  Future<Either<Failure, void>> savePortColorAssignments(
    PortColorAssignments assignments,
  ) async {
    saveCalls++;
    cached = assignments;
    return const Right(null);
  }

  @override
  Future<Either<Failure, AppThemePreference>> getThemePreference() async =>
      const Right(AppThemePreference.system);

  @override
  Future<Either<Failure, String?>> getUiPreference(UiPreference key) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> setUiPreference(
    UiPreference key,
    String? value,
  ) async =>
      const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoryPortColorsRepo implements PortColorsRepository {
  _MemoryPortColorsRepo([PortColorAssignments? initial])
      : _current = initial ?? PortColorAssignments.empty;

  final _changes = StreamController<PortColorAssignments>.broadcast();
  PortColorAssignments _current;
  Failure? failNext;

  @override
  bool get supportsCloud => true;

  PortColorAssignments get current => _current;

  @override
  Stream<PortColorAssignments> watchAssignments() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<Either<Failure, PortColorAssignments>> assignSlot(
    int slot,
    String portCode,
  ) async {
    if (failNext != null) {
      final failure = failNext!;
      failNext = null;
      return Left(failure);
    }
    final error = _current.validateAssignment(slot, portCode);
    if (error != null) {
      return Left(ValidationFailure(field: 'portCode', message: error));
    }
    _current = _current.withSlot(slot, portCode, updatedBy: 'uid-oficina-t115');
    _changes.add(_current);
    return Right(_current);
  }

  @override
  Future<Either<Failure, PortColorAssignments>> clearSlot(int slot) async {
    if (failNext != null) {
      final failure = failNext!;
      failNext = null;
      return Left(failure);
    }
    _current = _current.withoutSlot(slot, updatedBy: 'uid-oficina-t115');
    _changes.add(_current);
    return Right(_current);
  }

  @override
  Future<void> dispose() async => _changes.close();
}

class _FixedThemeNotifier extends ThemePreferenceNotifier {
  _FixedThemeNotifier(this.preference);
  final AppThemePreference preference;

  @override
  Future<AppThemePreference> build() async => preference;
}

const _officeOperator = Operator(
  uid: 'uid-oficina-t115',
  name: 'Oficina Sintética',
  role: OperatorRole.office,
  authorized: true,
);

const _dockOperator = Operator(
  uid: 'uid-muelle-t115',
  name: 'Muelle Sintético',
  role: OperatorRole.dock,
  authorized: true,
);

Future<Uint8List> _capturarPng(WidgetTester tester, Key clave) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(clave));
  late Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
    image.dispose();
  });
  return bytes;
}

void _guardarCaptura(String nombre, Uint8List bytes) {
  expect(bytes.length, greaterThan(1000), reason: '$nombre debe tener imagen');
  if (_capturasDestino.isEmpty) return;
  File('$_capturasDestino/$nombre.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

void main() {
  group('validarPuertoAsignable (UN/LOCODE estricto)', () {
    test('acepta códigos válidos normalizando espacios y minúsculas', () {
      expect(validarPuertoAsignable('MXVER'), isNull);
      expect(validarPuertoAsignable('  mxver  '), isNull);
      expect(validarPuertoAsignable('PABLB'), isNull);
      expect(validarPuertoAsignable('NLRTM'), isNull);
      expect(validarPuertoAsignable('US234'), isNull);
      expect(validarPuertoAsignable('TWKHH'), isNull);
    });

    test('rechaza vacío, asteriscos, XX..., países inválidos y mala forma', () {
      expect(validarPuertoAsignable(''), isNotNull);
      expect(validarPuertoAsignable('   '), isNotNull);
      expect(validarPuertoAsignable('*****'), isNotNull);
      expect(validarPuertoAsignable('XXVSL'), contains('XX'));
      expect(validarPuertoAsignable('xxopt'), contains('XX'));
      expect(validarPuertoAsignable('ZZZZZ'), contains('ISO 3166-1'));
      expect(validarPuertoAsignable('ABC'), isNotNull);
      expect(validarPuertoAsignable('ABCDEF'), isNotNull);
      expect(validarPuertoAsignable('12ABC'), isNotNull);
      expect(validarPuertoAsignable('MX-VR'), isNotNull);
    });
  });

  group('Guardia de paridad de los 15 puertos fijos (10.181 a)', () {
    test('PortColorAssignments, tablaFijaDePuertos y T149 rules son idénticos', () {
      final rulesText =
          File('docs/T149-firestore.rules.propuesta').readAsStringSync();
      final match = RegExp(
        r'function\s+fixedPorts\s*\(\s*\)\s*\{\s*return\s*\[([^\]]+)\];',
        multiLine: true,
      ).firstMatch(rulesText);
      expect(match, isNotNull,
          reason: 'docs/T149-firestore.rules.propuesta debe declarar fixedPorts()');
      final rulesPorts = RegExp(r"'([A-Z]{2}[A-Z0-9]{3})'")
          .allMatches(match!.group(1)!)
          .map((m) => m.group(1)!)
          .toList();

      expect(PortColorAssignments.fixedPorts, hasLength(15));
      expect(tablaFijaDePuertos.keys.toList(), PortColorAssignments.fixedPorts);
      expect(rulesPorts, PortColorAssignments.fixedPorts);
      expect(PortColorAssignments.firstFreeSlot, primeraRanuraLibreDePuertos);
      expect(PortColorAssignments.lastFreeSlot, ranurasCategoricas - 1);
    });
  });

  group('PortColorAssignments (entidad y serialización)', () {
    test('valida ranuras 15..23, puertos fijos, duplicados y canonicalKey', () {
      final a = PortColorAssignments(slots: const {16: 'pablB', 15: ' mxver '});
      expect(a.slots, const {15: 'MXVER', 16: 'PABLB'});
      expect(a.canonicalKey, '15=MXVER;16=PABLB');
      expect(a.toPortSlotMap(), const {'MXVER': 15, 'PABLB': 16});

      expect(a.validateAssignment(14, 'NLRTM'), isNotNull);
      expect(a.validateAssignment(24, 'NLRTM'), isNotNull);
      expect(a.validateAssignment(17, 'GTSTC'), contains('color fijo'));
      expect(a.validateAssignment(17, 'MXVER'), contains('ranura 15'));
      // Reasignar el mismo código en la misma ranura es válido.
      expect(a.validateAssignment(15, 'MXVER'), isNull);
      expect(a.validateAssignment(17, 'NLRTM'), isNull);

      final b = a.withSlot(17, 'nlrtm');
      expect(b.portAt(17), 'NLRTM');
      expect(b.withoutSlot(16).slots, const {15: 'MXVER', 17: 'NLRTM'});

      expect(() => PortColorAssignments(slots: const {14: 'MXVER'}),
          throwsArgumentError);
      expect(() => PortColorAssignments(slots: const {15: 'GTSTC'}),
          throwsArgumentError);
      expect(
          () => PortColorAssignments(slots: const {15: 'MXVER', 16: 'MXVER'}),
          throwsArgumentError);
    });

    test('JSON ida y vuelta y tolerancia a entradas inválidas en tryFromJson', () {
      final original = PortColorAssignments(
        slots: const {15: 'MXVER', 23: 'NLRTM'},
        updatedAt: DateTime.utc(2026, 12, 2, 18, 30),
        updatedBy: 'uid-oficina-1',
      );
      final roundTrip = PortColorAssignments.fromJson(original.toJson());
      expect(roundTrip, original);

      final dirty = PortColorAssignments.tryFromJson(<String, dynamic>{
        'schema': 1,
        'slots': <String, dynamic>{
          '14': 'MXVER', // fuera de rango
          '15': 'GTSTC', // puerto fijo
          '16': 'XXVSL', // convenio XX
          '17': 'PABLB', // válido
          '18': 'PABLB', // duplicado
          '19': 'NLRTM', // válido
          '24': 'DEHAM', // fuera de rango
        },
      });
      expect(dirty.slots, const {17: 'PABLB', 19: 'NLRTM'});
      expect(PortColorAssignments.tryFromJson(null), PortColorAssignments.empty);
    });
  });

  group('Caché local en Hive (_settings)', () {
    late Directory dir;
    late String namespace;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('baystream_t115_hive_');
      namespace = 't115_${DateTime.now().microsecondsSinceEpoch}';
    });

    tearDown(() async {
      if (dir.existsSync()) {
        await dir.delete(recursive: true);
      }
    });

    test('persiste, relee tras reabrir y limpia cuando está vacío', () async {
      var repo = LocalVesselRepositoryImpl(
        await HiveVesselDataSource.open(directory: dir.path, namespace: namespace),
      );
      final initial = (await repo.getPortColorAssignments())
          .getOrElse(() => throw StateError('fallo'));
      expect(initial, PortColorAssignments.empty);

      final sample = PortColorAssignments(
        slots: const {15: 'MXVER', 18: 'PABLB'},
        updatedAt: DateTime.utc(2026, 12, 2, 19),
        updatedBy: 'uid-oficina-1',
      );
      expect((await repo.savePortColorAssignments(sample)).isRight(), isTrue);
      await repo.close();

      repo = LocalVesselRepositoryImpl(
        await HiveVesselDataSource.open(directory: dir.path, namespace: namespace),
      );
      final reloaded = (await repo.getPortColorAssignments())
          .getOrElse(() => throw StateError('fallo'));
      expect(reloaded, sample);

      expect(
        (await repo.savePortColorAssignments(PortColorAssignments.empty))
            .isRight(),
        isTrue,
      );
      final cleared = (await repo.getPortColorAssignments())
          .getOrElse(() => throw StateError('fallo'));
      expect(cleared, PortColorAssignments.empty);
      await repo.close();
    });
  });

  group('FirestorePortColorsRepository con T129FakeFirestore', () {
    test('primera escritura (!snap.exists), concurrencia en 2 ranuras y liberación a vacío',
        () async {
      final cloud = T129FakeFirestore();
      final db = cloud.instance;
      final session = _MemorySession(_officeOperator);
      final local = _MemoryLocalCache();
      final repo = FirestorePortColorsRepository(db, session, local);
      addTearDown(() async {
        await repo.dispose();
        await session.dispose();
      });

      final r1 = await repo.assignSlot(15, 'mxver');
      expect(r1.isRight(), isTrue);
      expect(r1.getOrElse(() => PortColorAssignments.empty).slots,
          const {15: 'MXVER'});
      expect(local.cached.slots, const {15: 'MXVER'});

      final docAfterFirst = cloud.server['config/port_colors'];
      expect(docAfterFirst, isNotNull);
      expect(docAfterFirst?['schema'], 1);
      expect(docAfterFirst?['updatedBy'], _officeOperator.uid);
      expect(docAfterFirst?['slots'], const {'15': 'MXVER'});

      // Dos escrituras concurrentes en ranuras distintas se conservan ambas.
      final concurrent = await Future.wait([
        repo.assignSlot(16, 'PABLB'),
        repo.assignSlot(17, 'NLRTM'),
      ]);
      expect(concurrent.every((r) => r.isRight()), isTrue);
      expect(
        cloud.server['config/port_colors']?['slots'],
        const {'15': 'MXVER', '16': 'PABLB', '17': 'NLRTM'},
      );

      // Duplicado en otra ranura se rechaza dentro de la transacción.
      final dup = await repo.assignSlot(18, 'MXVER');
      expect(dup.isLeft(), isTrue);

      // Error remoto de permisos devuelve Left con mensaje claro.
      cloud.failNextTransactionCode = 'permission-denied';
      final denied = await repo.assignSlot(19, 'DEHAM');
      expect(denied.isLeft(), isTrue);
      denied.fold(
        (f) => expect(f.code, 'permission-denied'),
        (_) => fail('debe propagar permission-denied'),
      );

      // Liberar todas las ranuras deja slots vacío y el documento sigue existiendo.
      expect((await repo.clearSlot(15)).isRight(), isTrue);
      expect((await repo.clearSlot(16)).isRight(), isTrue);
      final rClear = await repo.clearSlot(17);
      expect(rClear.isRight(), isTrue);
      expect(rClear.getOrElse(() => throw StateError('fail')).isEmpty, isTrue);
      expect(cloud.server['config/port_colors'], isNotNull);
      expect(cloud.server['config/port_colors']?['slots'], isEmpty);
    });

    test('rechaza escritura desde rol dock, sin sesión o sin autorizar', () async {
      final cloud = T129FakeFirestore();
      final db = cloud.instance;
      final session = _MemorySession(_dockOperator);
      final local = _MemoryLocalCache();
      final repo = FirestorePortColorsRepository(db, session, local);
      addTearDown(() async {
        await repo.dispose();
        await session.dispose();
      });

      final dockWrite = await repo.assignSlot(15, 'MXVER');
      expect(dockWrite.isLeft(), isTrue);
      dockWrite.fold(
        (f) => expect(f.code, 'not_office'),
        (_) => fail('muelle no debe escribir'),
      );

      session.setOperator(null);
      final signedOutWrite = await repo.clearSlot(15);
      expect(signedOutWrite.isLeft(), isTrue);
      signedOutWrite.fold(
        (f) => expect(f.code, 'no_session'),
        (_) => fail('sin sesión no debe escribir'),
      );
    });

    test('conserva caché local sin red (!exists && isFromCache) y vuelve a vacío al desautorizar',
        () async {
      final cloud = T129FakeFirestore()..initialFromCache = true;
      final db = cloud.instance;
      final cachedSample = PortColorAssignments(
        slots: const {15: 'MXVER', 19: 'NLRTM'},
      );
      final local = _MemoryLocalCache(cachedSample);
      final session = _MemorySession(_dockOperator);
      final repo = FirestorePortColorsRepository(db, session, local);
      addTearDown(() async {
        await repo.dispose();
        await session.dispose();
      });

      final emitted = <PortColorAssignments>[];
      final sub = repo.watchAssignments().listen(emitted.add);
      addTearDown(sub.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Sin red (!exists && isFromCache), se conserva y emite la caché local.
      expect(emitted.last.slots, const {15: 'MXVER', 19: 'NLRTM'});
      expect(local.cached.slots, const {15: 'MXVER', 19: 'NLRTM'});

      // Al llegar datos reales del servidor, el muelle los recibe en vivo.
      await db.collection('config').doc('port_colors').set(<String, dynamic>{
        'schema': 1,
        'slots': const <String, String>{'20': 'ESALG'},
        'updatedBy': _officeOperator.uid,
      });
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(emitted.last.slots, const {20: 'ESALG'});
      expect(local.cached.slots, const {20: 'ESALG'});

      // Al pasar a authorized: false, cancela escucha y vuelve a vacío (10.6).
      session.setOperator(const Operator(
        uid: 'uid-muelle-t115',
        name: 'Muelle Sintético',
        role: OperatorRole.dock,
        authorized: false,
      ));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(emitted.last, PortColorAssignments.empty);
      expect(cloud.document('config/port_colors').listeners, 0);

      // Un cambio remoto posterior no entra mientras sigue sin autorización.
      await db.collection('config').doc('port_colors').set(<String, dynamic>{
        'schema': 1,
        'slots': const <String, String>{'21': 'USSAV'},
        'updatedBy': _officeOperator.uid,
      });
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(emitted.last, PortColorAssignments.empty);

      // Al cerrar sesión también permanece vacío.
      session.setOperator(null);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(emitted.last, PortColorAssignments.empty);
    });
  });

  group('Caché de tema en app.dart y respaldo en BayStreamApp', () {
    test('sin asignaciones devuelve identical; con asignaciones cachea por firma', () {
      expect(
        identical(
          bayStreamTemaClaro(),
          bayStreamTemaClaro(asignacionesDePuertos: const <String, int>{}),
        ),
        isTrue,
      );
      expect(
        identical(
          bayStreamTemaOscuro(muelle: true),
          bayStreamTemaOscuro(
              muelle: true, asignacionesDePuertos: const <String, int>{}),
        ),
        isTrue,
      );

      final t1 = bayStreamTemaClaro(
        asignacionesDePuertos: const <String, int>{'MXVER': 15, 'PABLB': 16},
      );
      final t2 = bayStreamTemaClaro(
        asignacionesDePuertos: const <String, int>{'PABLB': 16, 'MXVER': 15},
      );
      expect(identical(t1, t2), isTrue,
          reason: 'misma firma canónica devuelve la misma instancia ThemeData');

      final sem = t1.extension<BsColoresSemanticos>()!;
      // Sin asignación, MXVER caía en ranura 21 (FNV-1a); ahora usa ranura 15.
      expect(ranuraCategorica('MXVER', tablaFija: tablaFijaConfirmada), 21);
      expect(sem.categorico('MXVER'), sem.categoricos[15]);
      expect(sem.categorico('PABLB'), sem.categoricos[16]);

      final t3 = bayStreamTemaClaro(
        asignacionesDePuertos: const <String, int>{'MXVER': 15, 'NLRTM': 17},
      );
      expect(identical(t1, t3), isFalse,
          reason: 'una firma distinta genera el ThemeData actualizado');
      expect(t3.extension<BsColoresSemanticos>()!.categorico('NLRTM'),
          t3.extension<BsColoresSemanticos>()!.categoricos[17]);
    });

    testWidgets('BayStreamApp respalda loading/error a vacío y refleja asignaciones',
        (tester) async {
      final errorStream = Stream<PortColorAssignments>.error(
        StateError('sin red'),
      );
      await tester.pumpWidget(ProviderScope(
        key: const ValueKey('scope-error'),
        overrides: [
          themePreferenceProvider
              .overrideWith(() => _FixedThemeNotifier(AppThemePreference.light)),
          portColorAssignmentsProvider.overrideWith((ref) => errorStream),
        ],
        child: const BayStreamApp(home: SizedBox(key: ValueKey('ok'))),
      ));
      await tester.pumpAndSettle();
      final temaEnError =
          tester.widget<MaterialApp>(find.byType(MaterialApp)).theme;
      expect(identical(temaEnError, bayStreamTemaClaro(muelle: bayStreamEsMuelle)),
          isTrue);
      expect(tester.takeException(), isNull);

      final asignadas = PortColorAssignments(slots: const {15: 'MXVER'});
      await tester.pumpWidget(ProviderScope(
        key: const ValueKey('scope-asignadas'),
        overrides: [
          themePreferenceProvider
              .overrideWith(() => _FixedThemeNotifier(AppThemePreference.dark)),
          portColorAssignmentsProvider
              .overrideWith((ref) => Stream.value(asignadas)),
        ],
        child: const BayStreamApp(home: SizedBox(key: ValueKey('ok-dark'))),
      ));
      await tester.pumpAndSettle();
      final temaOscuro =
          tester.widget<MaterialApp>(find.byType(MaterialApp)).darkTheme!;
      final sem = temaOscuro.extension<BsColoresSemanticos>()!;
      expect(sem.categorico('MXVER'), sem.categoricos[15]);
      expect(tester.takeException(), isNull);
    });
  });

  group('Interfaz ParametersPage / PortColorsSection', () {
    Widget wrapParameters({
      required SessionRepository session,
      required PortColorsRepository repo,
      required bool dark,
      required bool muelle,
      Key? scopeKey,
      GlobalKey? repaintKey,
    }) {
      return ProviderScope(
        key: scopeKey,
        overrides: [
          localVesselRepositoryProvider
              .overrideWith((ref) async => _MemoryLocalCache()),
          themePreferenceProvider.overrideWith(() => _FixedThemeNotifier(
              dark ? AppThemePreference.dark : AppThemePreference.light)),
          sessionRepositoryProvider.overrideWith((ref) async => session),
          portColorsRepositoryProvider.overrideWith((ref) async => repo),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: BayStreamTema.claro(muelle: muelle),
          darkTheme: BayStreamTema.oscuro(muelle: muelle),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          home: repaintKey == null
              ? const ParametersPage()
              : RepaintBoundary(key: repaintKey, child: const ParametersPage()),
        ),
      );
    }

    testWidgets('oficina asigna, valida errores, cambia y libera una ranura',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1366, 900);
      addTearDown(tester.view.reset);

      final session = _MemorySession(_officeOperator);
      final repo = _MemoryPortColorsRepo(
        PortColorAssignments(slots: const {16: 'PABLB'}),
      );
      addTearDown(() async {
        await repo.dispose();
        await session.dispose();
      });

      await tester.pumpWidget(wrapParameters(
        session: session,
        repo: repo,
        dark: false,
        muelle: false,
      ));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('port-slot-assign-15')),
        200,
      );
      await tester.tap(find.byKey(const ValueKey('port-slot-assign-15')));
      await tester.pumpAndSettle();

      // Entradas inválidas mantienen deshabilitado Guardar y muestran motivo.
      await tester.enterText(
          find.byKey(const ValueKey('port-assign-input')), 'XXVSL');
      await tester.pump();
      expect(find.textContaining('convenio'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('port-assign-save')))
            .onPressed,
        isNull,
      );

      await tester.enterText(
          find.byKey(const ValueKey('port-assign-input')), 'GTSTC');
      await tester.pump();
      expect(find.textContaining('ya tiene color fijo'), findsOneWidget);

      await tester.enterText(
          find.byKey(const ValueKey('port-assign-input')), 'PABLB');
      await tester.pump();
      expect(find.textContaining('ranura 16'), findsOneWidget);

      // Código válido: guarda MXVER en ranura 15.
      await tester.enterText(
          find.byKey(const ValueKey('port-assign-input')), 'mxver');
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('port-assign-preview')),
          matching: find.text('MXVER'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('port-assign-save')));
      await tester.pumpAndSettle();
      expect(repo.current.portAt(15), 'MXVER');
      expect(find.text('MXVER'), findsOneWidget);

      // Cambiar a NLRTM.
      await tester.tap(find.byKey(const ValueKey('port-slot-assign-15')));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const ValueKey('port-assign-input')), 'NLRTM');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('port-assign-save')));
      await tester.pumpAndSettle();
      expect(repo.current.portAt(15), 'NLRTM');

      // Liberar ranura 15.
      await tester.tap(find.byKey(const ValueKey('port-slot-clear-15')));
      await tester.pumpAndSettle();
      expect(repo.current.portAt(15), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('muelle ve las 9 ranuras en solo lectura sin botones de edición',
        (tester) async {
      await t117CargarFuentes();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);

      final session = _MemorySession(_dockOperator);
      final repo = _MemoryPortColorsRepo(
        PortColorAssignments(slots: const {15: 'MXVER', 16: 'PABLB'}),
      );
      addTearDown(() async {
        await repo.dispose();
        await session.dispose();
      });

      await tester.pumpWidget(wrapParameters(
        session: session,
        repo: repo,
        dark: false,
        muelle: true,
      ));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('port-slot-15')),
        200,
      );
      expect(find.byKey(const ValueKey('port-colors-dock-note')), findsOneWidget);
      expect(find.text('MXVER'), findsOneWidget);
      expect(find.byKey(const ValueKey('port-slot-assign-15')), findsNothing);
      expect(find.byKey(const ValueKey('port-slot-clear-15')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sin cuenta muestra nota informativa y los 15 puertos fijos',
        (tester) async {
      await t117CargarFuentes();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);

      final session = _MemorySession(null);
      final repo = _MemoryPortColorsRepo();
      addTearDown(() async {
        await repo.dispose();
        await session.dispose();
      });

      await tester.pumpWidget(wrapParameters(
        session: session,
        repo: repo,
        dark: false,
        muelle: true,
      ));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('fixed-ports-tile')),
        200,
      );
      expect(
        find.byKey(const ValueKey('port-colors-signed-out-note')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('port-slot-15')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('fixed-ports-tile')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('USMSY'), 120);
      expect(find.text('JMKIN'), findsOneWidget);
      expect(find.text('GTSTC'), findsOneWidget);
      expect(find.text('USMSY'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'sin desbordes en 360×800 y 1366×690, claro y oscuro, letra 1.0/1.45/2.0 + meetsGuideline',
        (tester) async {
      await t117CargarFuentes();
      final configs = <(Size, bool, double, bool)>[
        (const Size(360, 800), false, 1.0, true),
        (const Size(360, 800), true, 1.45, true),
        (const Size(360, 800), false, 2.0, true),
        (const Size(1366, 690), false, 1.0, false),
        (const Size(1366, 690), true, 1.45, false),
        (const Size(1366, 690), true, 2.0, false),
      ];
      for (final (size, dark, scale, muelle) in configs) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(() {
          tester.view.reset();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        final session = _MemorySession(_officeOperator);
        final repo = _MemoryPortColorsRepo(
          PortColorAssignments(slots: const {15: 'MXVER', 16: 'PABLB'}),
        );
        final semantics = tester.ensureSemantics();

        await tester.pumpWidget(ProviderScope(
          key: ValueKey('a11y-$size-$dark-$scale'),
          overrides: [
            sessionRepositoryProvider.overrideWith((ref) async => session),
            portColorsRepositoryProvider.overrideWith((ref) async => repo),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: BayStreamTema.claro(muelle: muelle),
            darkTheme: BayStreamTema.oscuro(muelle: muelle),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            home: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: PortColorsSection(),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull,
            reason: 'sin desbordes en $size dark=$dark scale=$scale');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        semantics.dispose();
        await repo.dispose();
        await session.dispose();
      }
    });

    testWidgets('capturas sintéticas de Parámetros → Colores de puertos',
        (tester) async {
      await t117CargarFuentes();
      final escenarios = <(String, Size, Operator, bool, bool)>[
        ('oficina-360x800-dia', const Size(360, 800), _officeOperator, false, true),
        ('oficina-360x800-noche', const Size(360, 800), _officeOperator, true, true),
        ('oficina-1366x690-dia', const Size(1366, 690), _officeOperator, false, false),
        ('oficina-1366x690-noche', const Size(1366, 690), _officeOperator, true, false),
        ('muelle-360x800-dia', const Size(360, 800), _dockOperator, false, true),
        ('muelle-360x800-noche', const Size(360, 800), _dockOperator, true, true),
      ];

      for (final (nombre, size, actor, dark, muelle) in escenarios) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);

        final session = _MemorySession(actor);
        final repo = _MemoryPortColorsRepo(
          PortColorAssignments(slots: const {15: 'MXVER', 16: 'PABLB'}),
        );
        final key = GlobalKey();
        await tester.pumpWidget(wrapParameters(
          session: session,
          repo: repo,
          dark: dark,
          muelle: muelle,
          scopeKey: ValueKey('cap-$nombre'),
          repaintKey: key,
        ));
        await tester.pumpAndSettle();

        // Desplazar hasta encuadrar el encabezado «Colores de puertos» arriba.
        final sectionBox = tester.getTopLeft(
          find.byKey(const ValueKey('port-colors-section')),
        );
        final listTop = tester.getTopLeft(find.byType(ListView)).dy;
        final delta = sectionBox.dy - listTop - 16;
        if (delta > 0) {
          await tester.drag(find.byType(ListView), Offset(0, -delta));
          await tester.pumpAndSettle();
        }
        if (actor.role == OperatorRole.dock) {
          expect(find.byKey(const ValueKey('port-slot-assign-15')), findsNothing);
        }

        expect(tester.takeException(), isNull, reason: nombre);
        _guardarCaptura(nombre, await _capturarPng(tester, key));

        await repo.dispose();
        await session.dispose();
      }

      // Captura del diálogo de asignación con vista previa BsCajaDeCodigo.
      for (final dark in const <bool>[false, true]) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 800);
        addTearDown(tester.view.reset);

        final session = _MemorySession(_officeOperator);
        final repo = _MemoryPortColorsRepo(
          PortColorAssignments(slots: const {15: 'MXVER', 16: 'PABLB'}),
        );
        final rootKey = GlobalKey();
        await tester.pumpWidget(ProviderScope(
          key: ValueKey('cap-dialog-$dark'),
          overrides: [
            localVesselRepositoryProvider
                .overrideWith((ref) async => _MemoryLocalCache()),
            themePreferenceProvider.overrideWith(() => _FixedThemeNotifier(
                dark ? AppThemePreference.dark : AppThemePreference.light)),
            sessionRepositoryProvider.overrideWith((ref) async => session),
            portColorsRepositoryProvider.overrideWith((ref) async => repo),
          ],
          child: RepaintBoundary(
            key: rootKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: BayStreamTema.claro(muelle: true),
              darkTheme: BayStreamTema.oscuro(muelle: true),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              home: const ParametersPage(),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('port-slot-assign-17')),
          250,
        );
        await tester.tap(find.byKey(const ValueKey('port-slot-assign-17')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('port-assign-input')),
          'NLRTM',
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        _guardarCaptura(
          'dialogo-asignar-360x800-${dark ? 'noche' : 'dia'}',
          await _capturarPng(tester, rootKey),
        );

        await repo.dispose();
        await session.dispose();
      }
    });
  });
}
