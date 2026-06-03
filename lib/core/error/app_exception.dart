sealed class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() {
    if (cause == null) {
      return message;
    }
    return '$message: $cause';
  }
}

final class StorageException extends AppException {
  const StorageException(super.message, [super.cause]);
}

final class EncryptionException extends AppException {
  const EncryptionException(super.message, [super.cause]);
}

final class NotificationException extends AppException {
  const NotificationException(super.message, [super.cause]);
}
