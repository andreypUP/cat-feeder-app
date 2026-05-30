import 'package:bloc_test/bloc_test.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/entities/feed_event.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/watch_history.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatch extends Mock implements WatchHistory {}

void main() {
  late _MockWatch watch;
  const older = FeedEvent(id: '1', timestamp: '2026-05-30 08:00', action: 'Manual', status: 'Success', label: null);
  const newer = FeedEvent(id: '2', timestamp: '2026-05-31 08:00', action: 'Manual', status: 'Success', label: null);

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() => watch = _MockWatch());

  blocTest<HistoryBloc, HistoryState>(
    'emits events sorted by timestamp descending',
    build: () {
      when(() => watch(any())).thenAnswer((_) => Stream.value([older, newer]));
      return HistoryBloc(watch);
    },
    act: (b) => b.add(const HistorySubscriptionRequested()),
    expect: () => [
      const HistoryState(status: HistoryStatus.loaded, events: [newer, older]),
    ],
  );
}
