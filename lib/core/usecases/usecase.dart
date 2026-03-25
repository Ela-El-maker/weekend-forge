import '../utils/result.dart';

/// Base interface for all use cases.
/// [T] is the return type of the use case.
/// [Params] is the input of the use case.
abstract class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

class NoParams {
  const NoParams();
}
