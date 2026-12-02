/// Configurația serviciului Web (REST API).
class ApiConfig {
  const ApiConfig._();

  static const baseUrl = 'https://test-api-jlbn.onrender.com/lab2026/v2';

  /// GET -> datele pentru ecranul principal.
  static const feed = '/feed';

  /// GET -> datele pentru pagina de detalii / programare.
  static const feedDetails = '/feed/details';

  /// Serverul (Render, plan gratuit) poate „adormi”; prima cerere
  /// poate dura ~30-60s, de aceea timeout-ul e generos.
  static const timeout = Duration(seconds: 60);
}
