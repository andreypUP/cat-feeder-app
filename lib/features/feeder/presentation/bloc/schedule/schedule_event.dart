import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';
import 'package:equatable/equatable.dart';

sealed class ScheduleEvent extends Equatable {
  const ScheduleEvent();
  @override
  List<Object?> get props => [];
}

class ScheduleSubscriptionRequested extends ScheduleEvent {
  const ScheduleSubscriptionRequested();
}

/// Internal event: the schedules stream pushed a new list into the bloc.
/// Public (not `_`-prefixed) because the bloc lives in a separate library file.
class SchedulesUpdated extends ScheduleEvent {
  final List<Schedule> schedules;
  const SchedulesUpdated(this.schedules);
  @override
  List<Object?> get props => [schedules];
}

class ScheduleAdded extends ScheduleEvent {
  final Schedule schedule;
  const ScheduleAdded(this.schedule);
  @override
  List<Object?> get props => [schedule];
}

class ScheduleToggled extends ScheduleEvent {
  final String id;
  final bool isEnabled;
  const ScheduleToggled(this.id, this.isEnabled);
  @override
  List<Object?> get props => [id, isEnabled];
}

class ScheduleDeleted extends ScheduleEvent {
  final String id;
  const ScheduleDeleted(this.id);
  @override
  List<Object?> get props => [id];
}
