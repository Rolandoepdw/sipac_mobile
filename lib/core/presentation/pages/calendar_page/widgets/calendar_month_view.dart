import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';
import 'package:sipac_mobile_4/core/utils/date_utils.dart';

class CalendarMonthView extends StatelessWidget {
  const CalendarMonthView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MonthView<Activity>(
      controller: CalendarControllerProvider.of<Activity>(context).controller,
      monthViewStyle: MonthViewStyle(
        useAvailableVerticalSpace: true,
        minMonth: DateTime(now.year, 1, 1),
        maxMonth: DateTime(now.year, 12, 31),
        initialMonth: now,
        startDay: WeekDays.monday,
      ),
      monthViewBuilders: MonthViewBuilders<Activity>(
        headerStringBuilder: (DateTime date, {DateTime? secondaryDate}) {
          if (secondaryDate != null && date.month != secondaryDate.month) {
            return '${date.month}/${date.year} - '
                '${secondaryDate.month}/${secondaryDate.year}';
          }
          return '${date.month}/${date.year}';
        },
      ),
      monthViewThemeSettings: MonthViewThemeSettings(
        headerStyle: HeaderStyle(
          headerMargin: const EdgeInsets.all(lowPadding),
          decoration: BoxDecoration(
            color: secondaryColor,
            borderRadius: BorderRadius.circular(highRadius),
          ),
        ),
      ),
    );
  }
}
