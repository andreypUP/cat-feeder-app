import 'package:equatable/equatable.dart';

sealed class FeedControlEvent extends Equatable {
  const FeedControlEvent();
  @override
  List<Object?> get props => [];
}

class FeedNowPressed extends FeedControlEvent {
  const FeedNowPressed();
}

class FeedCooldownTicked extends FeedControlEvent {
  final int remaining;
  const FeedCooldownTicked(this.remaining);
  @override
  List<Object?> get props => [remaining];
}
