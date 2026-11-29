import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/presentation/components/table_calendar/calendar_item.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';

class CalendarList extends StatelessWidget {
  final List<Activity> calendarData;

  const CalendarList({Key? key, required this.calendarData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("🔥 Eventos del día", style: TextStyle(fontSize: 16)),
        const SizedBox(
          height: lowPadding,
        ),
        buildListData(context),
        // Wrapper(
        //   child: ListCalendarData(calendarData: data),
        // ),
      ],
    );
  }

  Widget buildListData(BuildContext context) {
    return ListView(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        children: calendarData
            .asMap()
            .entries
            .map((data) => CalendarItem(activity: data.value,
            ))
            .toList());
  }
}
