import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';
import 'package:sipac_mobile_4/core/utils/date_utils.dart';

class CalendarWeekView extends StatelessWidget {
  const CalendarWeekView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WeekView<Activity>(
      controller: CalendarControllerProvider.of<Activity>(context).controller,
      backgroundColor: secondaryColor,
      hourIndicatorSettings:
          HourIndicatorSettings(color: primaryColor.withValues(alpha: 0.2)),
      minuteSlotSize: MinuteSlotSize.minutes30,
      liveTimeIndicatorSettings:
          LiveTimeIndicatorSettings(color: primaryColor),
      timeLineWidth: 52,
      headerStyle: HeaderStyle(
        headerMargin: const EdgeInsets.all(lowPadding),
        decoration: BoxDecoration(
          color: secondaryColor,
          borderRadius: BorderRadius.circular(highRadius),
        ),
      ),
      headerStringBuilder: (DateTime date, {DateTime? secondaryDate}) {
        if (secondaryDate != null && date.month != secondaryDate.month) {
          return '${date.day}/${date.month}/${date.year} - '
              '${secondaryDate.day}/${secondaryDate.month}/${secondaryDate.year}';
        }
        return '${date.day}/${date.month}/${date.year}';
      },
      eventTileBuilder: (date, events, boundary, start, end) {
        return Container(
            decoration: BoxDecoration(
                color: events.first.color,
                borderRadius: BorderRadius.circular(lowRadius)),
            child: Padding(
                padding: const EdgeInsets.all(lowPadding),
                child: Text(events.first.title,
                    style: const TextStyle(fontSize: 14, color: textColorWhite))));
      },
      showLiveTimeLineInAllDays: true,
      initialDay: now,
      minDay: DateTime(now.year, 1, 1),
      maxDay: DateTime(now.year, 12, 31),
      heightPerMinute: 1.1,
      eventArranger: const SideEventArranger(),
      onEventTap: (events, date) {},
      onDateLongPress: (date) {},
    );
  }
}
