import '../../core/error/result.dart';
import '../entities/appointment_details.dart';
import '../repositories/clinic_repository.dart';

/// Use case: obține detaliile programării (pagina de detalii).
class GetAppointmentDetails {
  const GetAppointmentDetails(this._repository);

  final ClinicRepository _repository;

  Future<Result<AppointmentDetails>> call() =>
      _repository.getAppointmentDetails();
}
