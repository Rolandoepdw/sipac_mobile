import 'dart:ui';
import 'package:intl/intl.dart';

class TableCalendarData {
  String eventName;
  String description;
  DateTime startDate;
  DateTime endDate;
  Color color;

  TableCalendarData(
      {required this.eventName,
      required this.description,
      required this.startDate,
      required this.endDate,
      required this.color});

  factory TableCalendarData.fromJson(Map<String, dynamic> json) => TableCalendarData(
    eventName: json["eventName"],
    description: json["description"],
    startDate: DateTime.parse(json["startDate"]),
    endDate: DateTime.parse(json["endDate"]),
    color: Color(json["color"])
  );

  String getStartTime() {
    final formatter = DateFormat('kk:mm');
    return formatter.format(startDate);
  }

  String getEndTime() {
    final formatter = DateFormat('kk:mm');
    return formatter.format(endDate);
  }
}
