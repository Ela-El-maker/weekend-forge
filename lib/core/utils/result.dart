import '../error/failures.dart';

/// A simple Result wrapper for Domain layer operations
class Result<T> {
  final T? _data;
  final Failure? _failure;
  final bool isSuccess;

  const Result._({T? data, Failure? failure, required this.isSuccess})
      : _data = data,
        _failure = failure;

  factory Result.success(T data) =>
      Result._(data: data, isSuccess: true);

  factory Result.failure(Failure failure) =>
      Result._(failure: failure, isSuccess: false);

  bool get isFailure => !isSuccess;

  T get data {
    if (isFailure) throw Exception('Cannot get data from a failed Result');
    return _data as T;
  }

  Failure get failure {
    if (isSuccess) throw Exception('Cannot get failure from a successful Result');
    return _failure!;
  }

  /// Fold is a functional way to handle both success and failure cases safely
  R fold<R>(R Function(Failure l) ifLeft, R Function(T r) ifRight) {
    if (isFailure) {
      return ifLeft(failure);
    } else {
      return ifRight(data);
    }
  }
}
