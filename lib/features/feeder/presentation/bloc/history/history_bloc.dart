import 'dart:async';

import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/entities/feed_event.dart';
import 'package:cat_feeder/features/feeder/domain/usecases/watch_history.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final WatchHistory _watch;
  StreamSubscription<List<FeedEvent>>? _sub;

  HistoryBloc(this._watch) : super(const HistoryState()) {
    on<HistorySubscriptionRequested>(_onSubscribe);
    on<HistoryUpdated>(_onUpdated);
  }

  void _onSubscribe(
      HistorySubscriptionRequested event, Emitter<HistoryState> emit) {
    _sub?.cancel();
    _sub = _watch(const NoParams()).listen((list) => add(HistoryUpdated(list)));
  }

  void _onUpdated(HistoryUpdated event, Emitter<HistoryState> emit) {
    final sorted = [...event.events]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    emit(state.copyWith(status: HistoryStatus.loaded, events: sorted));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
