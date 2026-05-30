import 'package:cat_feeder/core/result/result.dart';
import 'package:equatable/equatable.dart';

/// One-shot use case returning a Result.
abstract class UseCase<Out, Params> {
  Future<Result<Out>> call(Params params);
}

/// Continuous use case returning a domain stream.
abstract class StreamUseCase<Out, Params> {
  Stream<Out> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();
  @override
  List<Object?> get props => [];
}
