import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/appointment_details.dart';
import '../../../domain/usecases/get_appointment_details.dart';

enum DetailsStatus { loading, success, error }

class DetailsState {
  const DetailsState({
    this.status = DetailsStatus.loading,
    this.details,
    this.errorMessage,
  });

  final DetailsStatus status;
  final AppointmentDetails? details;
  final String? errorMessage;
}

/// Încarcă din API (GET /feed/details) datele paginii de detalii.
class DetailsCubit extends Cubit<DetailsState> {
  DetailsCubit(this._getDetails) : super(const DetailsState());

  final GetAppointmentDetails _getDetails;

  Future<void> load() async {
    emit(const DetailsState(status: DetailsStatus.loading));
    final result = await _getDetails();
    if (isClosed) return;
    emit(
      result.when(
        success: (d) => DetailsState(status: DetailsStatus.success, details: d),
        failure: (f) =>
            DetailsState(status: DetailsStatus.error, errorMessage: f.message),
      ),
    );
  }
}
