import '../../core/error/result.dart';
import '../entities/appointment_details.dart';
import '../entities/home_feed.dart';

/// Contractul (interfața) definit în Domain.
/// Implementarea concretă se află în stratul Data ([ClinicRepositoryImpl]),
/// deci Domain nu depinde de HTTP sau JSON.
abstract interface class ClinicRepository {
  Future<Result<HomeFeed>> getHomeFeed();

  Future<Result<AppointmentDetails>> getAppointmentDetails();
}
