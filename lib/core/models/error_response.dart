import 'dart:convert';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'error_response.freezed.dart';
part 'error_response.g.dart';

@freezed
sealed class ErrorResponse with _$ErrorResponse {
  const factory ErrorResponse({
    required String code,
    required String message,
    String? details,
    @Default({}) Map<String, dynamic> data,
  }) = _ErrorResponse;

  factory ErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$ErrorResponseFromJson(json);

  const ErrorResponse._();

  static ErrorResponse fromException(dynamic error) {
    if (error is ErrorResponse) return error;

    return ErrorResponse(
      code: 'UNKNOWN_ERROR',
      message: error.toString(),
      details: error is Exception ? error.toString() : null,
    );
  }

  static ErrorResponse networkError() => const ErrorResponse(
        code: 'NETWORK_ERROR',
        message: 'Unable to connect to the server. Please check your internet connection.',
      );

  static ErrorResponse unauthorized() => const ErrorResponse(
        code: 'UNAUTHORIZED',
        message: 'You are not authorized to perform this action.',
      );

  static ErrorResponse notFound() => const ErrorResponse(
        code: 'NOT_FOUND',
        message: 'The requested resource was not found.',
      );

  static ErrorResponse validationError(String message) => ErrorResponse(
        code: 'VALIDATION_ERROR',
        message: message,
      );

  static ErrorResponse serverError() => const ErrorResponse(
        code: 'SERVER_ERROR',
        message: 'An unexpected error occurred. Please try again later.',
      );
} 