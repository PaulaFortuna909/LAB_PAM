import '../../data/datasources/clinic_remote_data_source.dart';
import '../../data/repositories/clinic_repository_impl.dart';
import '../../domain/repositories/clinic_repository.dart';
import '../../domain/usecases/get_appointment_details.dart';
import '../../domain/usecases/get_home_feed.dart';
import '../network/api_client.dart';

/// Composition root: aici se leagă straturile între ele
/// (Data -> Domain -> Presentation). E singurul loc care cunoaște
/// implementările concrete.
class AppDependencies {
  AppDependencies._(this.repository)
    : getHomeFeed = GetHomeFeed(repository),
      getAppointmentDetails = GetAppointmentDetails(repository);

  /// Dependențele reale (HTTP).
  factory AppDependencies.remote() {
    final api = ApiClient();
    final remote = ClinicRemoteDataSourceImpl(api);
    return AppDependencies._(ClinicRepositoryImpl(remote));
  }

  /// Pentru teste: orice implementare a [ClinicRepository].
  factory AppDependencies.withRepository(ClinicRepository repository) =>
      AppDependencies._(repository);

  final ClinicRepository repository;
  final GetHomeFeed getHomeFeed;
  final GetAppointmentDetails getAppointmentDetails;
}
