import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';

class ScheduleModel extends Schedule {
  const ScheduleModel({
    required super.id,
    required super.time,
    required super.isEnabled,
    required super.label,
    required super.createdAt,
  });

  factory ScheduleModel.fromRtdb(String id, Map<dynamic, dynamic> data) {
    return ScheduleModel(
      id: id,
      time: data['time'] as String,
      isEnabled: data['isEnabled'] as bool,
      label: data['label'] as String,
      createdAt: (data['created_at'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toRtdb() => {
        'time': time,
        'isEnabled': isEnabled,
        'label': label,
        'created_at': createdAt,
      };
}
