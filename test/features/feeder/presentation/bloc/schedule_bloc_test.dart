import 'package:bloc_test/bloc_test.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/add_schedule.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/delete_schedule.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/toggle_schedule.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/watch_schedules.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatch extends Mock implements WatchSchedules {}
class _MockAdd extends Mock implements AddSchedule {}
class _MockToggle extends Mock implements ToggleSchedule {}
class _MockDelete extends Mock implements DeleteSchedule {}

void main() {
  late _MockWatch watch;
  late _MockAdd add;
  late _MockToggle toggle;
  late _MockDelete del;

  const a = Schedule(id: 'a', time: '09:00', isEnabled: true, label: 'Late', createdAt: '');
  const b = Schedule(id: 'b', time: '07:00', isEnabled: true, label: 'Early', createdAt: '');

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    watch = _MockWatch();
    add = _MockAdd();
    toggle = _MockToggle();
    del = _MockDelete();
  });

  blocTest<ScheduleBloc, ScheduleState>(
    'emits schedules sorted by time ascending',
    build: () {
      when(() => watch(any())).thenAnswer((_) => Stream.value([a, b]));
      return ScheduleBloc(watch, add, toggle, del);
    },
    act: (bloc) => bloc.add(const ScheduleSubscriptionRequested()),
    expect: () => [
      const ScheduleState(status: ScheduleStatus.loaded, schedules: [b, a]),
    ],
  );
}
