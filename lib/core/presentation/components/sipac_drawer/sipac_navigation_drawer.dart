import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/presentation/pages/activities_page/activities_page.dart';
import 'package:sipac_mobile_4/core/presentation/pages/calendar_page/calendar_page.dart';
import 'package:sipac_mobile_4/core/presentation/pages/home/home_page.dart';

/// Flutter code sample for [NavigationDrawer].

class SIPACDestination {
  const SIPACDestination(this.label, this.icon, this.selectedIcon);

  final String label;
  final Widget icon;
  final Widget selectedIcon;
}

const List<SIPACDestination> destinations = <SIPACDestination>[
  SIPACDestination('Inicio', Icon(Icons.home_outlined), Icon(Icons.home)),
  SIPACDestination('Calendario', Icon(Icons.calendar_month_outlined),
      Icon(Icons.calendar_month)),
  SIPACDestination('Actividades', Icon(Icons.checklist_outlined),
      Icon(Icons.checklist)),
];

class SIPACNavigationDrawer extends StatefulWidget {
  const SIPACNavigationDrawer({super.key});

  @override
  State<SIPACNavigationDrawer> createState() =>
      _SIPACNavigationDrawerState();
}

class _SIPACNavigationDrawerState extends State<SIPACNavigationDrawer> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  int screenIndex = 0;

  List<Widget> pages = [
    const HomePage(),
    const CalendarPage(),
    const ActivitiesPage(),
  ];

  void handleScreenChanged(int selectedScreen) {
    setState(() {
      screenIndex = selectedScreen;
    });
  }

  void openDrawer() {
    scaffoldKey.currentState!.openEndDrawer();
  }

  Widget buildDrawerScaffold(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(title: const Text('SIPAC Mobile')),
      drawer: NavigationDrawer(
        onDestinationSelected: handleScreenChanged,
        selectedIndex: screenIndex,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
            child: Text(
              'Navegación',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          ...destinations.map(
            (SIPACDestination destination) {
              return NavigationDrawerDestination(
                label: Text(destination.label),
                icon: destination.icon,
                selectedIcon: destination.selectedIcon,
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(28, 16, 28, 10),
            child: Divider(),
          ),
        ],
      ),
      body: pages[screenIndex],
    );
  }

  @override
  Widget build(BuildContext context) {
    return buildDrawerScaffold(context);
  }
}
