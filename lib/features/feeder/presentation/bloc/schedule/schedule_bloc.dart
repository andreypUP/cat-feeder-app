import 'dart:async';

import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/add_schedule.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/delete_schedule.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/toggle_schedule.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/watch_schedules.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final WatchSchedules _watch;
  final AddSchedule _add;
  final ToggleSchedule _toggle;
  final DeleteSchedule _delete;
  StreamSubscription<List<Schedule>>? _sub;

  ScheduleBloc(this._watch, this._add, this._toggle, this._delete)
      : super(const ScheduleState()) {
    on<ScheduleSubscriptionRequested>(_onSubscribe);
    on<SchedulesUpdated>(_onUpdated);
    on<ScheduleAdded>((e, _) => _add(e.schedule));
    on<ScheduleToggled>((e, _) => _toggle(ToggleScheduleParams(e.id, e.isEnabled)));
    on<ScheduleDeleted>((e, _) => _delete(e.id));
  }

  void _onSubscribe(
      ScheduleSubscriptionRequested event, Emitter<ScheduleState> emit) {
    _sub?.cancel();
    _sub = _watch(const NoParams()).listen(
      (list) => add(SchedulesUpdated(list)),
    );
  }

  void _onUpdated(SchedulesUpdated event, Emitter<ScheduleState> emit) {
    final sorted = [...event.schedules]
      ..sort((a, b) => a.time.compareTo(b.time));
    emit(state.copyWith(status: ScheduleStatus.loaded, schedules: sorted));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
