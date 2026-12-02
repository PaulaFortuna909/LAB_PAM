import '../../core/error/result.dart';
import '../entities/home_feed.dart';
import '../repositories/clinic_repository.dart';

/// Use case: obține datele pentru ecranul principal.
class GetHomeFeed {
  const GetHomeFeed(this._repository);

  final ClinicRepository _repository;

  Future<Result<HomeFeed>> call() => _repository.getHomeFeed();
}
