import 'package:flutter/foundation.dart';

import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../core/error/result.dart';
import '../../domain/entities/appointment_details.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/repositories/clinic_repository.dart';
import '../datasources/clinic_remote_data_source.dart';

/// Implementarea contractului din Domain.
/// Apelează DataSource-ul, transformă modelele în entități și
/// excepțiile în [Failure].
class ClinicRepositoryImpl implements ClinicRepository {
  const ClinicRepositoryImpl(this._remote);

  final ClinicRemoteDataSource _remote;

  @override
  Future<Result<HomeFeed>> getHomeFeed() =>
      _guard(() async => (await _remote.fetchHomeFeed()).toEntity());

  @override
  Future<Result<AppointmentDetails>> getAppointmentDetails() =>
      _guard(() async => (await _remote.fetchAppointmentDetails()).toEntity());

  /// Execută [action] și convertește orice eroare într-un [Failure].
  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on NetworkException {
      return const Err(NetworkFailure());
    } on TimeoutException {
      return const Err(TimeoutFailure());
    } on ServerException catch (e) {
      return Err(ServerFailure(e.statusCode));
    } on ParsingException {
      return const Err(ParsingFailure());
    } on TypeError catch (e) {
      // Un câmp lipsă / tip greșit în JSON la fromJson.
      debugPrint('JSON parsing error: $e');
      return const Err(ParsingFailure());
    } catch (e) {
      debugPrint('Unexpected error: $e');
      return const Err(UnknownFailure());
    }
  }
}
