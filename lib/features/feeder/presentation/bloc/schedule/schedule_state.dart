import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';
import 'package:equatable/equatable.dart';

enum ScheduleStatus { loading, loaded, error }

class ScheduleState extends Equatable {
  final ScheduleStatus status;
  final List<Schedule> schedules;
  final String? errorMessage;

  const ScheduleState({
    this.status = ScheduleStatus.loading,
    this.schedules = const [],
    this.errorMessage,
  });

  ScheduleState copyWith({
    ScheduleStatus? status,
    List<Schedule>? schedules,
    String? errorMessage,
  }) {
    return ScheduleState(
      status: status ?? this.status,
      schedules: schedules ?? this.schedules,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, schedules, errorMessage];
}
