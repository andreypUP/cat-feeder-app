import 'package:equatable/equatable.dart';

class Schedule extends Equatable {
  final String id;
  final String time;       // "yyyy-MM-dd HH:mm" — kept as stored for the device
  final bool isEnabled;
  final String label;
  final String createdAt;  // "yyyy-MM-dd HH:mm"

  const Schedule({
    required this.id,
    required this.time,
    required this.isEnabled,
    required this.label,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, time, isEnabled, label, createdAt];
}
