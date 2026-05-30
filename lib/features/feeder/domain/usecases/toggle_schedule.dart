import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/repositories/feeder_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ToggleScheduleParams extends Equatable {
  final String id;
  final bool isEnabled;
  const ToggleScheduleParams(this.id, this.isEnabled);
  @override
  List<Object?> get props => [id, isEnabled];
}

@injectable
class ToggleSchedule implements UseCase<void, ToggleScheduleParams> {
  final FeederRepository _repo;
  ToggleSchedule(this._repo);
  @override
  Future<Result<void>> call(ToggleScheduleParams params) =>
      _repo.toggleSchedule(params.id, params.isEnabled);
}
