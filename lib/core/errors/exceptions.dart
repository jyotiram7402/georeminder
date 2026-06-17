class AppException implements Exception {
  final String message;
  final Object? cause;

  const AppException(this.message, [this.cause]);

  @override
  String toString() => 'AppException: $message';
}

class AuthException extends AppException {
  const AuthException(super.message, [super.cause]);
}

class NetworkException extends AppException {
  const NetworkException(super.message, [super.cause]);
}

class CacheException extends AppException {
  const CacheException(super.message, [super.cause]);
}

class PermissionException extends AppException {
  const PermissionException(super.message, [super.cause]);
}

class LocationException extends AppException {
  const LocationException(super.message, [super.cause]);
}

class NotFoundException extends AppException {
  const NotFoundException(super.message, [super.cause]);
}

class ValidationException extends AppException {
  const ValidationException(super.message, [super.cause]);
}
