/// Exception terstruktur dengan pesan Bahasa Indonesia yang teduh dan jelas.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

final class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}

final class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code});
}

final class DataSyncException extends AppException {
  const DataSyncException(super.message, {super.code});
}
