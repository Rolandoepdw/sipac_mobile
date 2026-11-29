import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/domain/activity_cubit/activity_cubit.dart';
import 'package:sipac_mobile_4/core/presentation/pages/calendar_page/widgets/calendar_day_view.dart';
import 'package:sipac_mobile_4/core/presentation/pages/calendar_page/widgets/calendar_month_view.dart';
import 'package:sipac_mobile_4/core/presentation/pages/calendar_page/widgets/calendar_week_view.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';
import 'package:sipac_mobile_4/core/utils/activity_to_calendar_event.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({Key? key}) : super(key: key);

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activityCubit = BlocProvider.of<ActivityCubit>(context);
    if (activityCubit.state is! ActivitiesLoaded) {
      activityCubit.loadActivities();
    }

    return Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: AppBar(
            title: const Text('Calendario'),
            centerTitle: true,
            elevation: 0,
            automaticallyImplyLeading: false,
            bottom: TabBar(
                controller: _tabController,
                labelStyle:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                splashBorderRadius: BorderRadius.circular(lowRadius),
                indicatorColor: secondaryColor,
                tabs: const [
                  Text('Diario'),
                  Text('Semanal'),
                  Text('Mensual'),
                ]),
          ),
        ),
        body: BlocBuilder<ActivityCubit, ActivityState>(
          bloc: activityCubit,
          builder: (context, state) {
            final controller =
                CalendarControllerProvider.of<Activity>(context).controller;

            if (state is ActivitiesLoaded) {
              final expectedEvents =
                  convertAllActivityToCalendarEvent(state.activities);
              if (controller.allEvents.length != expectedEvents.length) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  if (controller.allEvents.length != expectedEvents.length) {
                    controller.clear();
                    controller.addAll(expectedEvents);
                  }
                });
              }
              return TabBarView(
                controller: _tabController,
                children: const [
                  CalendarDayView(),
                  CalendarWeekView(),
                  CalendarMonthView(),
                ],
              );
            }

            return Stack(children: [
              TabBarView(
                controller: _tabController,
                children: const [
                  CalendarDayView(),
                  CalendarWeekView(),
                  CalendarMonthView(),
                ],
              ),
              const Center(child: CircularProgressIndicator(strokeWidth: 6))
            ]);
          },
        ));
  }
}
