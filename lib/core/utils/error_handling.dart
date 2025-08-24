/// Custom error types for Upbet app
enum ErrorType {
  validation,
  network,
  permission,
  state,
  notFound,
  unknown,
}

/// Custom app error class
class AppError implements Exception {
  final String message;
  final ErrorType type;
  final String? code;
  final dynamic originalError;

  const AppError({
    required this.message,
    required this.type,
    this.code,
    this.originalError,
  });

  /// Create a validation error
  factory AppError.validation(String message) {
    return AppError(
      message: message,
      type: ErrorType.validation,
    );
  }

  /// Create a network error
  factory AppError.network(String message, {dynamic originalError}) {
    return AppError(
      message: message,
      type: ErrorType.network,
      originalError: originalError,
    );
  }

  /// Create a permission error
  factory AppError.permission(String message) {
    return AppError(
      message: message,
      type: ErrorType.permission,
    );
  }

  /// Create a state error
  factory AppError.state(String message) {
    return AppError(
      message: message,
      type: ErrorType.state,
    );
  }

  /// Create a not found error
  factory AppError.notFound(String message) {
    return AppError(
      message: message,
      type: ErrorType.notFound,
    );
  }

  /// Create an unknown error
  factory AppError.unknown(String message, {dynamic originalError}) {
    return AppError(
      message: message,
      type: ErrorType.unknown,
      originalError: originalError,
    );
  }

  @override
  String toString() {
    return 'AppError($type): $message${code != null ? ' (Code: $code)' : ''}';
  }
}

/// Error handling utilities
class ErrorHandler {
  /// Handle errors and return user-friendly messages
  static String getUserFriendlyMessage(AppError error) {
    switch (error.type) {
      case ErrorType.validation:
        return error.message;
      case ErrorType.network:
        return 'Network error: ${error.message}';
      case ErrorType.permission:
        return 'Access denied: ${error.message}';
      case ErrorType.state:
        return 'Invalid operation: ${error.message}';
      case ErrorType.notFound:
        return 'Not found: ${error.message}';
      case ErrorType.unknown:
        return 'An unexpected error occurred: ${error.message}';
    }
  }

  /// Check if error is retryable
  static bool isRetryable(AppError error) {
    return error.type == ErrorType.network || error.type == ErrorType.unknown;
  }

  /// Log error with context
  static void logError(AppError error, {String? context}) {
    final contextInfo = context != null ? ' [$context]' : '';
    // TODO: Integrate with AppLogger when available
    print('ERROR$contextInfo: ${error.toString()}');
    if (error.originalError != null) {
      print('Original error: ${error.originalError}');
    }
  }
} 