/// Erori „curate”, fără detalii tehnice, transmise din Domain către UI.
sealed class Failure {
  const Failure(this.message);

  /// Mesaj prietenos, afișat utilizatorului.
  final String message;

  @override
  String toString() => message;
}

class NetworkFailure extends Failure {
  const NetworkFailure()
    : super('No internet connection.\nCheck your network and try again.');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure()
    : super('The server is taking too long to respond.\nPlease try again.');
}

class ServerFailure extends Failure {
  const ServerFailure(this.statusCode)
    : super('The server returned an error ($statusCode).');
  final int statusCode;
}

class ParsingFailure extends Failure {
  const ParsingFailure() : super('Received data has an unexpected format.');
}

class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something unexpected happened.');
}
