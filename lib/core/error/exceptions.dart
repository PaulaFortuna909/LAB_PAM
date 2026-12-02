/// Excepții aruncate în stratul Data (DataSource / ApiClient).
/// Repository-ul le prinde și le transformă în [Failure].
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Fără internet / serverul nu poate fi contactat.
class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.']);
}

/// Serverul nu a răspuns în timpul alocat.
class TimeoutException extends AppException {
  const TimeoutException([super.message = 'The server took too long.']);
}

/// Serverul a răspuns cu un cod HTTP diferit de 2xx.
class ServerException extends AppException {
  const ServerException(this.statusCode, [String? message])
    : super(message ?? 'Server error ($statusCode).');
  final int statusCode;
}

/// Răspunsul nu are formatul JSON așteptat.
class ParsingException extends AppException {
  const ParsingException([super.message = 'Invalid data received.']);
}
