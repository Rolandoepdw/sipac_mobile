import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';
import 'package:sipac_mobile_4/core/utils/date_utils.dart';

import '../../pages/activity_detail_page/activity_detail_page.dart';

class CalendarItem extends StatelessWidget {
  final Activity activity;

  const CalendarItem({Key? key, required this.activity}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(activity.denomination),
      leading: CircleAvatar(
          radius: 24,
          backgroundColor: activity.activityColor,
          foregroundColor: Colors.white,
          child: Text(activity.denomination.substring(0, 2))),
      trailing: SizedBox(
        width: 90,
        child: Row(children: [
          _Date(date: shortTime(activity.startDate)),
          const SizedBox(width: lowPadding),
          _Date(date: shortTime(activity.endDate)),
        ]),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ActivityDetailPage(activity),
          ),
        );
      },
    );
  }
}

class _Date extends StatelessWidget {
  final String date;

  const _Date({Key? key, required this.date}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: primaryColor,
        ),
      ),
      child: Text(
        date,
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
