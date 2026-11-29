import 'dart:io';

import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rive/rive.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sipac_mobile_4/core/data/data_source/db.dart';
import 'package:sipac_mobile_4/core/data/data_source/dev_http_overrides.dart';
import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/data/repositories/activity_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/external_participant_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/internal_leader_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/objective_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/participant_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/process_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/strategy_repository.dart';
import 'package:sipac_mobile_4/core/data/user_preferences.dart';
import 'package:sipac_mobile_4/core/domain/activity_cubit/activity_cubit.dart';
import 'package:sipac_mobile_4/core/domain/external_participant_cubit/external_participant_cubit.dart';
import 'package:sipac_mobile_4/core/domain/internal_leader_cubit/internal_leader_cubit.dart';
import 'package:sipac_mobile_4/core/domain/objective_cubit/objective_cubit.dart';
import 'package:sipac_mobile_4/core/domain/participant_cubit/participant_cubit.dart';
import 'package:sipac_mobile_4/core/domain/process_cubit/process_cubit.dart';
import 'package:sipac_mobile_4/core/domain/strategy_cubit/strategy_cubit.dart';
import 'package:sipac_mobile_4/core/presentation/components/sipac_drawer/sipac_navigation_drawer.dart';
import 'package:sipac_mobile_4/core/presentation/pages/activities_page/activities_page.dart';
import 'package:sipac_mobile_4/core/presentation/pages/entry_point/entry_point.dart';
import 'package:sipac_mobile_4/core/presentation/pages/home/home_page.dart';
import 'package:sipac_mobile_4/core/presentation/pages/login/login_page.dart';
import 'package:sipac_mobile_4/core/presentation/pages/new_activity_form/new_activity_form.dart';
import 'package:sipac_mobile_4/core/styles/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RiveNative.init();

  final userPreferences = UserPreferences();
  await userPreferences.initUserPreferences();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ActivityRepository _activityRepository;
  late final ExternalParticipantRepository _externalParticipantRepository;
  late final InternalLeaderRepository _internalLeaderRepository;
  late final ObjectiveRepository _objectiveRepository;
  late final ParticipantRepository _participantRepository;
  late final ProcessRepository _processRepository;
  late final StrategyRepository _strategyRepository;

  late final Future<void> _bootstrap;

  @override
  void initState() {
    super.initState();
    _bootstrap = _initialize();
  }

  Future<void> _initialize() async {
    if (kDebugMode && const bool.fromEnvironment('ALLOW_BAD_CERTIFICATES')) {
      HttpOverrides.global = DevHttpOverrides();
    }

    final Database? database = await DB.db.database;
    if (database == null) {
      throw StateError('No se pudo abrir la base de datos local.');
    }

    _activityRepository = ActivityRepository(database);
    _externalParticipantRepository = ExternalParticipantRepository(database);
    _internalLeaderRepository = InternalLeaderRepository(database);
    _objectiveRepository = ObjectiveRepository(database);
    _participantRepository = ParticipantRepository(database);
    _processRepository = ProcessRepository(database);
    _strategyRepository = StrategyRepository(database);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _bootstrap,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'No se pudo iniciar SIPAC Mobile.\n\n${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }

        final app = MultiBlocProvider(
          providers: [
            BlocProvider<ActivityCubit>(
              create: (context) => ActivityCubit(_activityRepository),
            ),
            BlocProvider<ExternalParticipantCubit>(
              create: (context) =>
                  ExternalParticipantCubit(_externalParticipantRepository),
            ),
            BlocProvider<InternalLeaderCubit>(
              create: (context) =>
                  InternalLeaderCubit(_internalLeaderRepository),
            ),
            BlocProvider<ObjectiveCubit>(
              create: (context) => ObjectiveCubit(_objectiveRepository),
            ),
            BlocProvider<ParticipantCubit>(
              create: (context) => ParticipantCubit(_participantRepository),
            ),
            BlocProvider<ProcessCubit>(
              create: (context) => ProcessCubit(_processRepository),
            ),
            BlocProvider<StrategyCubit>(
              create: (context) => StrategyCubit(_strategyRepository),
            ),
          ],
          child: CalendarControllerProvider<Activity>(
            controller: EventController<Activity>(),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'SIPACMobile',
              routes: {
                'login': (context) => const LoginPage(),
                'home': (context) => const HomePage(),
                'entryPoint': (context) => const EntryPoint(),
                'newActivityForm': (context) => const NewActivityForm(),
                'activitiesPage': (context) => const ActivitiesPage(),
                'drawer': (context) => const SIPACNavigationDrawer(),
              },
              initialRoute: 'login',
              theme: light,
              locale: const Locale('es'),
              supportedLocales: const [Locale('es'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            ),
          ),
        );

        return MultiRepositoryProvider(
          providers: [
            RepositoryProvider<ActivityRepository>.value(
              value: _activityRepository,
            ),
            RepositoryProvider<ExternalParticipantRepository>.value(
              value: _externalParticipantRepository,
            ),
            RepositoryProvider<InternalLeaderRepository>.value(
              value: _internalLeaderRepository,
            ),
            RepositoryProvider<ObjectiveRepository>.value(
              value: _objectiveRepository,
            ),
            RepositoryProvider<ParticipantRepository>.value(
              value: _participantRepository,
            ),
            RepositoryProvider<ProcessRepository>.value(
              value: _processRepository,
            ),
            RepositoryProvider<StrategyRepository>.value(
              value: _strategyRepository,
            ),
          ],
          child: app,
        );
      },
    );
  }
}
