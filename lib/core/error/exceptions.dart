/// Data-layer exceptions. Caught in repositories and mapped to Failures.
class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
}
