/// Base class for errors raised by the notification layer.
///
/// Carries a human-readable [message] that can be shown in the UI or the
/// history log, and an optional underlying [cause].
class NotificationException implements Exception {
  /// Creates an exception with a [message] and an optional [cause].
  const NotificationException(this.message, {this.cause});

  /// Description of what went wrong, suitable for the UI.
  final String message;

  /// The original error, when this wraps another exception.
  final Object? cause;

  @override
  String toString() => cause == null
      ? 'NotificationException: $message'
      : 'NotificationException: $message ($cause)';
}

/// Thrown when an operation requires a notification permission that the
/// user has not granted.
class PermissionDeniedException extends NotificationException {
  /// Creates a permission error with a [message].
  const PermissionDeniedException(super.message);
}
