import 'package:kidiimobile/features/children/data/models/child.dart';

class HomeSummary {
  const HomeSummary({
    required this.status,
    this.arrivalTime,
    this.departureTime,
    this.pickedUpBy,
    this.meal,
  });

  final ChildAttendanceStatus status;
  final String? arrivalTime;
  final String? departureTime;
  final String? pickedUpBy;
  final String? meal;

  factory HomeSummary.fromJson(Map<String, dynamic> json) {
    final attendance = json['attendance'] is Map<String, dynamic>
        ? json['attendance'] as Map<String, dynamic>
        : json;
    final mealValue = json['meal'];
    final meal = mealValue is Map<String, dynamic>
        ? mealValue['name'] ?? mealValue['description'] ?? mealValue['meal']
        : mealValue;
    return HomeSummary(
      status: switch ((attendance['status'] ??
              attendance['attendance_status'] ??
              '')
          .toString()) {
        'present' => ChildAttendanceStatus.present,
        'absent' => ChildAttendanceStatus.absent,
        _ => ChildAttendanceStatus.notMarked,
      },
      arrivalTime: _time(
        attendance['arrival_time'] ?? attendance['arrived_at'],
      ),
      departureTime: _time(
        attendance['departure_time'] ?? attendance['departed_at'],
      ),
      pickedUpBy: attendance['picked_up_by']?.toString(),
      meal: meal?.toString(),
    );
  }

  static String? _time(Object? value) {
    if (value == null) return null;
    final text = value.toString();
    if (text.isEmpty) return null;
    if (text.contains('T')) {
      final parsed = DateTime.tryParse(text);
      if (parsed != null) {
        final hour = parsed.hour.toString().padLeft(2, '0');
        final minute = parsed.minute.toString().padLeft(2, '0');
        return '$hour:$minute';
      }
    }
    return text;
  }
}
