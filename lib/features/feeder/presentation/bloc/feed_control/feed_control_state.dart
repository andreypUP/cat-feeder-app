import 'package:equatable/equatable.dart';

class FeedControlState extends Equatable {
  final bool isDisabled;
  final int countdown;
  final String? errorMessage;

  const FeedControlState({
    this.isDisabled = false,
    this.countdown = 0,
    this.errorMessage,
  });

  FeedControlState copyWith({
    bool? isDisabled,
    int? countdown,
    String? errorMessage,
  }) {
    return FeedControlState(
      isDisabled: isDisabled ?? this.isDisabled,
      countdown: countdown ?? this.countdown,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [isDisabled, countdown, errorMessage];
}
