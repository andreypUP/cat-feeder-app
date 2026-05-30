import 'dart:async';

import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/feed_now.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class FeedControlBloc extends Bloc<FeedControlEvent, FeedControlState> {
  final FeedNow _feedNow;
  Timer? _timer;

  FeedControlBloc(this._feedNow) : super(const FeedControlState()) {
    on<FeedNowPressed>(_onPressed);
    on<FeedCooldownTicked>(_onTick);
  }

  Future<void> _onPressed(
      FeedNowPressed event, Emitter<FeedControlState> emit) async {
    if (state.isDisabled) return;
    emit(state.copyWith(isDisabled: true, countdown: 5, errorMessage: null));

    final result = await _feedNow(const NoParams());
    result.fold(
      (f) => emit(state.copyWith(
          isDisabled: false, countdown: 0, errorMessage: f.message)),
      (_) => _startCountdown(),
    );
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final next = state.countdown - 1;
      add(FeedCooldownTicked(next));
      if (next <= 0) t.cancel();
    });
  }

  void _onTick(FeedCooldownTicked event, Emitter<FeedControlState> emit) {
    if (event.remaining <= 0) {
      emit(state.copyWith(isDisabled: false, countdown: 0));
    } else {
      emit(state.copyWith(countdown: event.remaining));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
