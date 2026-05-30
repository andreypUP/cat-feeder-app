import 'package:equatable/equatable.dart';

class FeedEvent extends Equatable {
  final String id;
  final String timestamp;
  final String action;
  final String status;
  final String? label;

  const FeedEvent({
    required this.id,
    required this.timestamp,
    required this.action,
    required this.status,
    required this.label,
  });

  @override
  List<Object?> get props => [id, timestamp, action, status, label];
}
