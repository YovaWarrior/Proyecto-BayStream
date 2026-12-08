import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/entities.dart';
import '../entities/app_theme_preference.dart';

/// Resultado de identidad: solo un identificador permite resolución automática.
class VesselProfileLookup {
  final VesselProfile? automaticMatch;
  final List<VesselProfile> nameCandidates;

  VesselProfileLookup(
      {this.automaticMatch, List<VesselProfile> nameCandidates = const []})
      : nameCandidates = List.unmodifiable(nameCandidates);

  bool get requiresConfirmation => nameCandidates.isNotEmpty;
}

/// T-117 · Preferencias de la interfaz de este equipo (`DESIGN.md` 14.4): el
/// alto del panel del buque, si el panel lateral se ve y si sale al pasar el
/// mouse por el borde. El almacén las guarda como texto; qué valores admiten
/// lo decide la presentación.
enum UiPreference { bridgeHeight, sidePanel, sidePanelOnHover }

/// Almacén propio, independiente de Firestore y sin tipos de Hive en el dominio.
abstract class LocalVesselRepository {
  /// Presupuesto de retención acordado en T-35. Los perfiles no tienen este límite.
  static const recentVoyageLimit = 5;

  /// Guarda por id; al añadir el sexto descarta el primero guardado.
  /// Actualizar un id existente no lo convierte en un viaje nuevo.
  Future<Either<Failure, void>> saveVoyage(VesselVoyage voyage);
  /// Devuelve el viaje guardado con ese id, o `null` si ya no está, por
  /// ejemplo porque la retención de recientes lo descartó.
  Future<Either<Failure, VesselVoyage?>> getVoyageById(String id);
  /// Del último viaje incorporado al más antiguo, no por fecha del BAPLIE.
  Future<Either<Failure, List<VesselVoyage>>> getAllVoyages();
  /// Borra de este dispositivo el viaje con ese id; no toca la nube. Si el
  /// id no existe, no cambia nada.
  Future<Either<Failure, void>> deleteVoyage(String id);

  /// Preferencia del dispositivo, independiente del buque y de la retención
  /// de viajes. Solo se escribe al confirmar una escala; null la borra.
  Future<Either<Failure, String?>> getLastConfirmedPortOfCall();
  /// Guarda el último puerto de escala que el operador confirmó; con `null`
  /// borra la preferencia.
  Future<Either<Failure, void>> setLastConfirmedPortOfCall(String? port);

  /// T-91 · Barra del plano plegada por dispositivo. Sin ajuste previo se
  /// pliega; no depende del viaje ni se sincroniza con otros dispositivos.
  Future<Either<Failure, bool>> getPlanToolbarCollapsed();
  /// Guarda si la barra de herramientas del plano queda plegada. Es un ajuste
  /// del dispositivo: no depende del viaje ni viaja a otros equipos.
  Future<Either<Failure, void>> setPlanToolbarCollapsed(bool collapsed);

  /// T-90 · Sin elección previa, el tema sigue al sistema.
  Future<Either<Failure, AppThemePreference>> getThemePreference();
  /// Guarda el tema elegido en este dispositivo.
  Future<Either<Failure, void>> setThemePreference(AppThemePreference preference);

  /// T-117 · Sin valor guardado devuelve null y la interfaz usa el suyo;
  /// guardar null la borra. Del equipo: no depende del viaje ni se sincroniza.
  Future<Either<Failure, String?>> getUiPreference(UiPreference key);
  /// Guarda el valor de una preferencia de la interfaz; con `null` la borra.
  Future<Either<Failure, void>> setUiPreference(UiPreference key, String? value);

  /// T-73 · Tabla de equivalencias del listado de la agencia (tipos, puertos
  /// y líneas). Es del dispositivo, como el último puerto confirmado.
  Future<Either<Failure, CodeEquivalences>> getCodeEquivalences();
  /// Guarda la tabla de equivalencias del listado, reemplazando la anterior.
  Future<Either<Failure, void>> saveCodeEquivalences(CodeEquivalences equivalences);

  /// T-115 · Copia local de las 9 ranuras de colores de puerto sincronizadas
  /// desde la nube (`config/port_colors`), para arrancar sin red.
  Future<Either<Failure, PortColorAssignments>> getPortColorAssignments();
  /// Reemplaza la copia local de los colores de puerto, para que el equipo
  /// arranque sin red con lo último que vio en la nube.
  Future<Either<Failure, void>> savePortColorAssignments(
    PortColorAssignments assignments,
  );

  /// Busca el perfil que corresponde a un buque, para abrir un BAPLIE sin
  /// preguntar cuando hay una sola identidad que encaja.
  ///
  /// `automaticMatch` es el perfil cuya identidad coincide sin ambigüedad;
  /// `nameCandidates` son los que solo coinciden por nombre de buque y
  /// necesitan que el operador confirme. Leer no crea perfiles.
  Future<Either<Failure, VesselProfileLookup>> findProfileFor(Vessel vessel);
  /// Fuentes disponibles para edición o clonación. Leer no crea perfiles;
  /// un clon es un borrador hasta que el usuario confirma `saveProfile`.
  Future<Either<Failure, List<VesselProfile>>> getAllProfiles();

  /// La interfaz debe resolver cualquier homónimo antes de confirmar esta opción.
  /// Confirmar conserva la clave recibida; nunca fusiona ni cambia otros perfiles.
  Future<Either<Failure, void>> saveProfile(
    VesselProfile profile, {
    bool nameMatchConfirmed = false,
  });

  /// Cierra el almacén local, esperando antes las escrituras en curso.
  Future<Either<Failure, void>> close();
}
