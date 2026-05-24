/// Base class for all app-specific exceptions.
abstract class AppException implements Exception {
  final String message;
  final String? details;

  const AppException({required this.message, this.details});

  @override
  String toString() => 'AppException($message)';
}

/// Thrown when there is no internet connection.
class NetworkException extends AppException {
  const NetworkException({
    super.message = 'No internet connection. Please check your network.',
    super.details,
  });
}

/// Thrown when the server responds with a 5xx status.
class ServerException extends AppException {
  final int? statusCode;
  const ServerException({
    super.message = 'Something went wrong on our end. Please try again.',
    this.statusCode,
    super.details,
  });
}

/// Thrown when a resource is not found (404).
class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'The requested resource was not found.',
    super.details,
  });
}

/// Thrown when a request times out.
class RequestTimeoutException extends AppException {
  const RequestTimeoutException({
    super.message = 'The request timed out. Please try again.',
    super.details,
  });
}

/// Thrown for any other unexpected error.
class UnknownException extends AppException {
  const UnknownException({
    super.message = 'An unexpected error occurred. Please try again.',
    super.details,
  });
}
