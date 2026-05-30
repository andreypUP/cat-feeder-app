import 'package:cat_feeder/core/error/failures.dart';

/// A success-or-failure wrapper so layers never throw across boundaries.
sealed class Result<T> {
  const Result();

  R fold<R>(R Function(Failure failure) onFailure, R Function(T value) onSuccess);
}

class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);

  @override
  R fold<R>(R Function(Failure) onFailure, R Function(T) onSuccess) =>
      onSuccess(value);
}

class FailureResult<T> extends Result<T> {
  final Failure failure;
  const FailureResult(this.failure);

  @override
  R fold<R>(R Function(Failure) onFailure, R Function(T) onSuccess) =>
      onFailure(failure);
}
