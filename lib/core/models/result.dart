import 'dart:convert';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'result.freezed.dart';

@freezed
sealed class Result<T> with _$Result<T> {
  const factory Result.success(T data) = Success<T>;
  const factory Result.error(String message, [dynamic error]) = Error<T>;
  const factory Result.loading() = Loading<T>;

  const Result._();

  bool get isSuccess => this is Success<T>;
  bool get isError => this is Error<T>;
  bool get isLoading => this is Loading<T>;

  T? get data => isSuccess ? (this as Success<T>).data : null;
  String? get errorMessage => isError ? (this as Error<T>).message : null;
  dynamic get error => isError ? (this as Error<T>).error : null;

  R when<R>({
    required R Function(T data) success,
    required R Function(String message, dynamic error) error,
    required R Function() loading,
  }) {
    return map(
      success: (s) => success(s.data),
      error: (e) => error(e.message, e.error),
      loading: (_) => loading(),
    );
  }
} 