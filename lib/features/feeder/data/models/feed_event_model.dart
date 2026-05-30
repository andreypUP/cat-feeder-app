import 'package:cat_feeder/features/feeder/domain/entities/feed_event.dart';

class FeedEventModel extends FeedEvent {
  const FeedEventModel({
    required super.id,
    required super.timestamp,
    required super.action,
    required super.status,
    required super.label,
  });

  factory FeedEventModel.fromRtdb(String id, Map<dynamic, dynamic> data) {
    return FeedEventModel(
      id: id,
      timestamp: data['timestamp'] as String,
      action: data['action'] as String,
      status: data['status'] as String,
      label: data['label'] as String?,
    );
  }
}
