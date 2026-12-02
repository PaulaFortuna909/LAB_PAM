import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../models/appointment_details_model.dart';
import '../models/home_feed_model.dart';

/// Sursa de date la distanță (REST API).
/// Returnează modele Data sau aruncă [AppException].
abstract interface class ClinicRemoteDataSource {
  Future<HomeFeedModel> fetchHomeFeed();

  Future<AppointmentDetailsModel> fetchAppointmentDetails();
}

class ClinicRemoteDataSourceImpl implements ClinicRemoteDataSource {
  const ClinicRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<HomeFeedModel> fetchHomeFeed() async {
    final json = await _api.getJson(ApiConfig.feed);
    return HomeFeedModel.fromJson(json);
  }

  @override
  Future<AppointmentDetailsModel> fetchAppointmentDetails() async {
    final json = await _api.getJson(ApiConfig.feedDetails);
    return AppointmentDetailsModel.fromJson(json);
  }
}
