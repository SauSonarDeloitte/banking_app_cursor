import 'package:equatable/equatable.dart';

/// Result type for API/repository operations: success with data or failure with error.
sealed class ApiResult<T> extends Equatable {
  const ApiResult();

  R when<R>({
    required R Function(T data) success,
    required R Function(Object error, [String? message]) failure,
  }) {
    return switch (this) {
      ApiSuccess<T>(:final data) => success(data),
      ApiFailure<T>(:final error, :final message) => failure(error, message),
    };
  }
}

class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.error, [this.message]);

  final Object error;
  final String? message;

  @override
  List<Object?> get props => [error, message];
}
