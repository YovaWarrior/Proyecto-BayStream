// T-152 (RNF-005) · Composición de la función de buque.
//
// El único archivo fuera de `data/` que construye implementaciones. Aquí se
// cablea cada contrato del dominio con su adaptador: el almacén local de Hive,
// la sesión y la sincronización con Firebase, el lector BAPLIE y los
// exportadores. La presentación pide siempre el contrato y reexporta estos
// proveedores con su nombre y su ruta de siempre (`presentation/providers/`),
// así que las pruebas que los sobrescriben no cambian.
//
// Regla 3 de capas (la mide `tool/t99_capas.dart`): este archivo importa de
// `domain/`, de `data/` y de Riverpod, y nunca de `presentation/`. Un proveedor
// que necesite estado de la interfaz se queda en `presentation/` y solo lee
// de aquí.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/departure_export_repository_impl.dart';
import '../data/repositories/export_list_repository_impl.dart';
import '../data/repositories/firestore_account_admin_repository.dart';
import '../data/repositories/firestore_port_colors_repository.dart';
import '../data/repositories/local_vessel_repository_factory.dart';
import '../data/repositories/operation_sync_factory.dart';
import '../data/repositories/vessel_repository_impl.dart';
import '../data/services/baplie_parser_service.dart';
import '../data/services/browser_voice_support.dart';
import '../data/services/export_service.dart';
import '../data/services/pdf_report_service.dart';
import '../data/services/speech_to_text_recognizer.dart';
import '../domain/repositories/account_admin_repository.dart';
import '../domain/repositories/departure_export_repository.dart';
import '../domain/repositories/export_list_repository.dart';
import '../domain/repositories/local_vessel_repository.dart';
import '../domain/repositories/movement_log_repository.dart';
import '../domain/repositories/operation_sync_repository.dart';
import '../domain/repositories/port_colors_repository.dart';
import '../domain/repositories/session_repository.dart';
import '../domain/repositories/vessel_repository.dart';
import '../domain/repositories/voice_recognizer.dart';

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

/// Provider del servicio de parsing BAPLIE
final baplieParserServiceProvider = Provider<BaplieParserService>((ref) {
  return BaplieParserService();
});

/// Provider del repositorio de buques
final vesselRepositoryProvider = Provider<VesselRepository>((ref) {
  final parserService = ref.watch(baplieParserServiceProvider);
  return VesselRepositoryImpl(parserService: parserService);
});

/// Almacén de T-72 compartido por las fuentes, el listado y el plano.
final movementLogRepositoryProvider =
    FutureProvider<MovementLogRepository>((ref) async {
  var disposed = false;
  MovementLogRepository? repository;
  ref.onDispose(() {
    disposed = true;
    if (repository != null) unawaited(repository.close());
  });
  repository = await openMovementLogRepository();
  if (disposed) await repository.close();
  return repository;
});

/// T-79 · La sesión y la sincronización, por sus contratos (T-79a 3.3). Sin
/// Firebase inicializado no abren nada: la app sigue en un solo dispositivo.
final sessionRepositoryProvider = FutureProvider<SessionRepository>((ref) async {
  final session = await openSessionRepository();
  ref.onDispose(() => unawaited(session.dispose()));
  return session;
});

/// Si este equipo tiene Firebase inicializado, y con él la nube.
///
/// Es `false` en las pruebas de widget y en las compilaciones sin opciones:
/// ahí ningún proveedor abre la nube y la app trabaja en el modo de un solo
/// dispositivo. Se resuelve al instante, así que quien solo necesita saber si
/// hay nube no espera a que se abra la sesión.
final cloudAvailableProvider = Provider<bool>((ref) => cloudAvailable);

final operationSyncProvider = FutureProvider<OperationSyncRepository>((ref) async {
  final log = await ref.watch(movementLogRepositoryProvider.future);
  final session = await ref.watch(sessionRepositoryProvider.future);
  final sync = openOperationSync(log, session);
  ref.onDispose(() => unawaited(sync.dispose()));
  return sync;
});

/// T-149 · Repositorio de la lista de autorizados (`authorized/`).
///
/// Comprueba primero si la nube y las cuentas están activas antes de abrir
/// nada, como los colores de puerto (guardia b de `10.181`): en una
/// compilación sin Firebase la lista está vacía y las escrituras se rechazan.
final accountAdminRepositoryProvider =
    FutureProvider<AccountAdminRepository>((ref) async {
  if (!cloudAvailable) return const LocalOnlyAccountAdminRepository();
  final session = await ref.watch(sessionRepositoryProvider.future);
  if (!session.supportsAccounts) return const LocalOnlyAccountAdminRepository();
  final repo = openAccountAdminRepository(session);
  ref.onDispose(() => unawaited(repo.dispose()));
  return repo;
});

/// T-115 · Repositorio de colores de puerto (`config/port_colors`).
///
/// Comprueba primero si la nube y las cuentas están activas antes de abrir el
/// almacén local, de modo que las pruebas de widget sin Firebase no tocan Hive
/// ni `path_provider` (guardia b de `10.181`).
final portColorsRepositoryProvider =
    FutureProvider<PortColorsRepository>((ref) async {
  if (!cloudAvailable) return const LocalOnlyPortColorsRepository();
  final session = await ref.watch(sessionRepositoryProvider.future);
  if (!session.supportsAccounts) return const LocalOnlyPortColorsRepository();
  final local = await ref.watch(localVesselRepositoryProvider.future);
  final repo = openPortColorsRepository(session, local);
  ref.onDispose(() => unawaited(repo.dispose()));
  return repo;
});

final exportListRepositoryProvider =
    Provider<ExportListRepository>((ref) => const ExportListRepositoryImpl());

final departureExportRepositoryProvider = Provider<DepartureExportRepository>(
    (ref) => const DepartureExportRepositoryImpl());

// No inicializa el micrófono al construir la pantalla; solo tras el toque.
final voiceRecognizerProvider = Provider<VoiceRecognizer>((ref) =>
    SpeechToTextRecognizer(
        // Web Speech no enumera idiomas: se solicita español explícitamente.
        requestedLocale: kIsWeb ? 'es-GT' : null,
        supported: kIsWeb
            ? browserVoiceSupported
            : defaultTargetPlatform == TargetPlatform.android));

/// Escribe el viaje en PDF, CSV o JSON donde el usuario elija (o descarga en
/// la Web).
///
/// Sin estado y `const`: no guarda nada entre llamadas. Va por proveedor para
/// que la pantalla no construya la implementación y una prueba pueda cambiar
/// cómo se escribe el archivo.
final exportServiceProvider = Provider<ExportService>((ref) => const ExportService());

/// Genera el PDF del viaje a partir del plan y de la geometría del buque.
///
/// Carga las fuentes del paquete de assets, así que la primera llamada tarda y
/// conviene avisar antes (la pantalla muestra un aviso mientras genera). Sin
/// estado y `const`, como el exportador.
final pdfReportServiceProvider = Provider<PdfReportService>((ref) => const PdfReportService());
