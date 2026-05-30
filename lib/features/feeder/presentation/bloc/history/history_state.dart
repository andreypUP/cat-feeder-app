import 'package:cat_feeder/features/feeder/domain/entities/feed_event.dart';
import 'package:equatable/equatable.dart';

enum HistoryStatus { loading, loaded }

class HistoryState extends Equatable {
  final HistoryStatus status;
  final List<FeedEvent> events;

  const HistoryState({
    this.status = HistoryStatus.loading,
    this.events = const [],
  });

  HistoryState copyWith({HistoryStatus? status, List<FeedEvent>? events}) {
    return HistoryState(
      status: status ?? this.status,
      events: events ?? this.events,
    );
  }

  @override
  List<Object?> get props => [status, events];
}
