import 'failures.dart';

/// Rezultatul unei operații: fie succes cu date, fie eșec cu [Failure].
/// Astfel stratul Presentation nu lucrează cu excepții.
sealed class Result<T> {
  const Result();

  /// Tratează ambele cazuri.
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) => switch (this) {
    Ok<T>(:final data) => success(data),
    Err<T>(failure: final f) => failure(f),
  };
}

class Ok<T> extends Result<T> {
  const Ok(this.data);
  final T data;
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
