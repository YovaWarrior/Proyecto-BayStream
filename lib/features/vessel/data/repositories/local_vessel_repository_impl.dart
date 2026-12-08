import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/entities.dart';
import '../../domain/entities/app_theme_preference.dart';
import '../../domain/repositories/local_vessel_repository.dart';
import '../datasources/hive_vessel_data_source.dart';

/// Implementación de [LocalVesselRepository] sobre [HiveVesselDataSource].
///
/// Todos los métodos delegan en la fuente; salvo `saveProfile`, lo hacen
/// dentro de `_guard`: cualquier error del almacén se anota con `debugPrint` y
/// vuelve como `Left` de `CacheFailure` sin código, sin llegar como excepción.
///
/// `saveProfile` añade lo que el contrato no dice:
///
/// - Un perfil con un error de tapas se rechaza con `invalid_hatch_covers`.
/// - La comprobación de homónimos y la escritura van en una cola propia, para
///   que dos guardados a la vez no introduzcan un homónimo.
/// - Si ningún perfil guardado encaja por identidad pero otro tiene la misma
///   clave o el mismo nombre de buque, exige la confirmación del nombre: sin
///   ella devuelve `profile_confirmation_required`, sin tocar el almacén.
/// - Si falla la lectura de los perfiles guardados, vuelve un `CacheFailure`
///   sin código y con un mensaje propio.
///
/// `close` espera esa cola antes de cerrar el almacén.
class LocalVesselRepositoryImpl implements LocalVesselRepository {
  final HiveVesselDataSource _source;
  Future<void> _profileWrites = Future.value();

  LocalVesselRepositoryImpl(this._source);

  Future<Either<Failure, T>> _guard<T>(FutureOr<T> Function() operation) async {
    try {
      return Right(await operation());
    } catch (error, stack) {
      debugPrint('Error del almacén local: $error\n$stack');
      return const Left(CacheFailure(
          message: 'No se pudo acceder al almacén local. Inténtalo de nuevo.'));
    }
  }

  @override
  Future<Either<Failure, void>> saveVoyage(VesselVoyage voyage) =>
      _guard(() => _source.saveVoyage(voyage));

  @override
  Future<Either<Failure, VesselVoyage?>> getVoyageById(String id) =>
      _guard(() => _source.getVoyageById(id));

  @override
  Future<Either<Failure, List<VesselVoyage>>> getAllVoyages() =>
      _guard(_source.getAllVoyages);

  @override
  Future<Either<Failure, void>> deleteVoyage(String id) =>
      _guard(() => _source.deleteVoyage(id));

  @override
  Future<Either<Failure, String?>> getLastConfirmedPortOfCall() =>
      _guard(_source.getLastConfirmedPortOfCall);

  @override
  Future<Either<Failure, void>> setLastConfirmedPortOfCall(String? port) =>
      _guard(() => _source.setLastConfirmedPortOfCall(port));

  @override
  Future<Either<Failure, bool>> getPlanToolbarCollapsed() =>
      _guard(_source.getPlanToolbarCollapsed);

  @override
  Future<Either<Failure, void>> setPlanToolbarCollapsed(bool collapsed) =>
      _guard(() => _source.setPlanToolbarCollapsed(collapsed));

  @override
  Future<Either<Failure, AppThemePreference>> getThemePreference() =>
      _guard(_source.getThemePreference);

  @override
  Future<Either<Failure, void>> setThemePreference(AppThemePreference preference) =>
      _guard(() => _source.setThemePreference(preference));

  @override
  Future<Either<Failure, String?>> getUiPreference(UiPreference key) =>
      _guard(() => _source.getUiPreference(key));

  @override
  Future<Either<Failure, void>> setUiPreference(UiPreference key, String? value) =>
      _guard(() => _source.setUiPreference(key, value));

  @override
  Future<Either<Failure, CodeEquivalences>> getCodeEquivalences() =>
      _guard(_source.getCodeEquivalences);

  @override
  Future<Either<Failure, void>> saveCodeEquivalences(CodeEquivalences equivalences) =>
      _guard(() => _source.saveCodeEquivalences(equivalences));

  @override
  Future<Either<Failure, PortColorAssignments>> getPortColorAssignments() =>
      _guard(_source.getPortColorAssignments);

  @override
  Future<Either<Failure, void>> savePortColorAssignments(
    PortColorAssignments assignments,
  ) =>
      _guard(() => _source.savePortColorAssignments(assignments));

  @override
  Future<Either<Failure, List<VesselProfile>>> getAllProfiles() =>
      _guard(_source.getAllProfiles);

  @override
  Future<Either<Failure, VesselProfileLookup>> findProfileFor(Vessel vessel) =>
      _guard(() {
        final profiles = _source.getAllProfiles();
        for (final profile in profiles) {
          if (profile.identity.matchesAutomatically(vessel.profileIdentity)) {
            return VesselProfileLookup(automaticMatch: profile);
          }
        }
        return VesselProfileLookup(
            nameCandidates: profiles
                .where((profile) =>
                    VesselIdentity.normalizeName(profile.vesselName) ==
                    VesselIdentity.normalizeName(vessel.name))
                .toList());
      });

  @override
  Future<Either<Failure, void>> saveProfile(
    VesselProfile profile, {
    bool nameMatchConfirmed = false,
  }) async {
    if (profile.hatchCoverError != null) {
      return Left(CacheFailure(message: profile.hatchCoverError!, code: 'invalid_hatch_covers'));
    }
    // Serializa comprobación + escritura para que dos cargas simultáneas no
    // introduzcan homónimos antes de que la otra escritura sea visible.
    final previous = _profileWrites;
    final completion = Completer<void>();
    _profileWrites = completion.future;
    await previous;
    try {
      final profiles = _source.getAllProfiles();
      final exact = profiles.any(
          (saved) => saved.identity.matchesAutomatically(profile.identity));
      final ambiguous = !exact &&
          profiles.any((saved) =>
              saved.key == profile.key ||
              VesselIdentity.normalizeName(saved.vesselName) ==
                  VesselIdentity.normalizeName(profile.vesselName));
      if (ambiguous && !nameMatchConfirmed) {
        return const Left(CacheFailure(
          code: 'profile_confirmation_required',
          message:
              'Hay un perfil con el mismo nombre. Confirma la identidad del buque antes de guardar.',
        ));
      }
      return await _guard(() => _source.saveProfile(profile));
    } catch (error, stack) {
      debugPrint('Error al guardar el perfil local: $error\n$stack');
      return const Left(CacheFailure(
          message: 'No se pudo guardar el perfil local. Inténtalo de nuevo.'));
    } finally {
      completion.complete();
    }
  }

  @override
  Future<Either<Failure, void>> close() async {
    await _profileWrites;
    return _guard(_source.close);
  }
}
