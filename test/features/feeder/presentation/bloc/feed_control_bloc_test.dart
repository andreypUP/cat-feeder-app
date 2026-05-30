import 'package:bloc_test/bloc_test.dart';
import 'package:cat_feeder/core/error/failures.dart';
import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/feed_now.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFeedNow extends Mock implements FeedNow {}

void main() {
  late _MockFeedNow feedNow;

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() => feedNow = _MockFeedNow());

  blocTest<FeedControlBloc, FeedControlState>(
    'disables and starts countdown at 5 on success',
    build: () {
      when(() => feedNow(any())).thenAnswer((_) async => const Success(null));
      return FeedControlBloc(feedNow);
    },
    act: (b) => b.add(const FeedNowPressed()),
    expect: () => [
      const FeedControlState(isDisabled: true, countdown: 5),
    ],
  );

  blocTest<FeedControlBloc, FeedControlState>(
    'surfaces error and stays enabled on failure',
    build: () {
      when(() => feedNow(any()))
          .thenAnswer((_) async => const FailureResult(ServerFailure('boom')));
      return FeedControlBloc(feedNow);
    },
    act: (b) => b.add(const FeedNowPressed()),
    expect: () => [
      const FeedControlState(isDisabled: true, countdown: 5),
      const FeedControlState(
          isDisabled: false, countdown: 0, errorMessage: 'boom'),
    ],
  );
}
