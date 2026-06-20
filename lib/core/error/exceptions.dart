class ServerException implements Exception {
  const ServerException([this.message = 'Erreur serveur.']);

  final String message;
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'Réseau indisponible.']);

  final String message;
}

class ValidationException implements Exception {
  const ValidationException([this.message = 'Données invalides.']);

  final String message;
}

class AuthException implements Exception {
  const AuthException([this.message = 'Erreur d\'authentification.']);

  final String message;
}
