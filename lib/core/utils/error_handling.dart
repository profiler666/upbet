import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

/// Error types for [AppError]
enum ErrorType {
  /// Input validation failed
  validation,

  /// User not authorized
  permission,

  /// Resource not found
  notFound,

  /// Network/API error
  network,

  /// Invalid state transition
  state,

  /// Unexpected error
  unknown,
}

/// Custom error class for app-wide error handling
class AppError implements Exception {
  /// Error message
  final String message;

  /// Type of error
  final ErrorType type;

  /// Original error if any
  final dynamic originalError;

  /// Create a new [AppError]
  const AppError({
    required this.message,
    required this.type,
    this.originalError,
  });

  /// Create a validation error
  factory AppError.validation(String message) {
    return AppError(
      message: message,
      type: ErrorType.validation,
    );
  }

  /// Create a permission error
  factory AppError.permission(String message) {
    return AppError(
      message: message,
      type: ErrorType.permission,
    );
  }

  /// Create a not found error
  factory AppError.notFound(String message) {
    return AppError(
      message: message,
      type: ErrorType.notFound,
    );
  }

  /// Create a network error
  factory AppError.network(String message, [dynamic originalError]) {
    return AppError(
      message: message,
      type: ErrorType.network,
      originalError: originalError,
    );
  }

  /// Create a state error
  factory AppError.state(String message) {
    return AppError(
      message: message,
      type: ErrorType.state,
    );
  }

  /// Create an unknown error
  factory AppError.unknown(String message, [dynamic originalError]) {
    return AppError(
      message: message,
      type: ErrorType.unknown,
      originalError: originalError,
    );
  }

  /// Handle Firebase errors
  static AppError handleFirebaseError(dynamic error) {
    if (error is FirebaseException) {
      return AppError.network(
        error.message ?? 'A Firebase error occurred',
        error,
      );
    }
    return AppError.unknown(
      error.toString(),
      error,
    );
  }

  @override
  String toString() {
    final buffer = StringBuffer('AppError: $message (${type.name})');
    if (originalError != null) {
      buffer.write('\nOriginal error: $originalError');
    }
    return buffer.toString();
  }
}

/// Utility class for handling errors in Futures and Streams
class ErrorHandling {
  /// Private constructor to prevent instantiation
  ErrorHandling._();

  /// Handle errors in a Future
  static Future<T> handleFuture<T>(Future<T> future) {
    return future.catchError((error, stackTrace) {
      throw AppError.handleFirebaseError(error);
    });
  }

  /// Handle errors in a Stream
  static Stream<T> handleStream<T>(Stream<T> stream) {
    return stream.handleError((error, stackTrace) {
      throw AppError.handleFirebaseError(error);
    });
  }
}

/// Extension on Future to handle errors
extension FutureErrorHandling<T> on Future<T> {
  /// Handle errors in this Future
  Future<T> handleErrors() => ErrorHandling.handleFuture(this);
}

/// Extension on Stream to handle errors
extension StreamErrorHandling<T> on Stream<T> {
  /// Handle errors in this Stream
  Stream<T> handleErrors() => ErrorHandling.handleStream(this);
}

/// Validation utilities
class ValidationUtils {
  /// Validate username
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) return 'Username is required';
    if (value.length < 3) return 'Username must be at least 3 characters';
    if (value.length > 20) return 'Username must be at most 20 characters';
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    return null;
  }

  /// Validate display name
  static String? validateDisplayName(String? value) {
    if (value == null || value.isEmpty) return null;  // Optional
    if (value.length < 3) return 'Display name must be at least 3 characters';
    if (value.length > 20) return 'Display name must be at most 20 characters';
    return null;
  }

  /// Validate challenge text
  static String? validateChallengeText(String? value) {
    if (value == null || value.isEmpty) return 'Challenge text is required';
    if (value.length < 3) return 'Challenge text must be at least 3 characters';
    if (value.length > 100) return 'Challenge text must be at most 100 characters';
    if (value.split('\n').length > 2) return 'Challenge text must be at most 2 lines';
    return null;
  }

  /// Validate reward title
  static String? validateRewardTitle(String? value) {
    if (value == null || value.isEmpty) return 'Reward title is required';
    if (value.length < 3) return 'Reward title must be at least 3 characters';
    if (value.length > 100) return 'Reward title must be at most 100 characters';
    if (value.split('\n').length > 2) return 'Reward title must be at most 2 lines';
    return null;
  }

  /// Validate invite code
  static String? validateInviteCode(String? value) {
    if (value == null || value.isEmpty) return 'Invite code is required';
    final parts = value.split('-');
    if (parts.length != 3) return 'Invalid invite code format';
    if (!RegExp(r'^[A-Z]+$').hasMatch(parts[0])) return 'Invalid adjective';
    if (!RegExp(r'^[A-Z]+$').hasMatch(parts[1])) return 'Invalid noun';
    if (!RegExp(r'^\d{3}$').hasMatch(parts[2])) return 'Invalid number';
    return null;
  }

  /// Validate duration
  static String? validateDuration(int? value) {
    if (value == null) return 'Duration is required';
    if (value < 1 || value > 7) return 'Duration must be between 1 and 7 weeks';
    return null;
  }
} 