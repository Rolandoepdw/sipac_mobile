import 'package:intl/intl.dart';

DateTime get now => DateTime.now();

DateTime firstDayOfTheYear = DateTime(now.year, 1, 1);
DateTime lastDayOfTheYear = DateTime(now.year, 12, 31);

String shortDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

String longDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
}

String shortTime(DateTime date) {
  final formatter = DateFormat('kk:mm');
  return formatter.format(date);
}
