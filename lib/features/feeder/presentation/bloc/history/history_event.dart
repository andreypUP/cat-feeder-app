import 'package:cat_feeder/features/feeder/domain/entities/feed_event.dart';
import 'package:equatable/equatable.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();
  @override
  List<Object?> get props => [];
}

class HistorySubscriptionRequested extends HistoryEvent {
  const HistorySubscriptionRequested();
}

class HistoryUpdated extends HistoryEvent {
  final List<FeedEvent> events;
  const HistoryUpdated(this.events);
  @override
  List<Object?> get props => [events];
}
