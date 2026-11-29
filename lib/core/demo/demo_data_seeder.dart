import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/data/entities/external_participant.dart';
import 'package:sipac_mobile_4/core/data/entities/internal_leader.dart';
import 'package:sipac_mobile_4/core/data/entities/objective.dart';
import 'package:sipac_mobile_4/core/data/entities/participant.dart';
import 'package:sipac_mobile_4/core/data/entities/process.dart';
import 'package:sipac_mobile_4/core/data/entities/strategy.dart';
import 'package:sipac_mobile_4/core/data/repositories/activity_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/external_participant_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/internal_leader_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/objective_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/participant_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/process_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/strategy_repository.dart';
import 'package:sipac_mobile_4/core/domain/activity_cubit/activity_cubit.dart';

/// Datos de ejemplo para que cualquier persona pueda probar la app sin
/// credenciales ni acceso al servidor SIPAC.
class DemoDataSeeder {
  static const String _seedMarker = 'Planificación anual 2026';

  static Future<void> seed(BuildContext context) async {
    final activityCubit = context.read<ActivityCubit>();
    final activityRepository = context.read<ActivityRepository>();
    final strategyRepository = context.read<StrategyRepository>();
    final leaderRepository = context.read<InternalLeaderRepository>();
    final objectiveRepository = context.read<ObjectiveRepository>();
    final processRepository = context.read<ProcessRepository>();
    final participantRepository = context.read<ParticipantRepository>();
    final externalParticipantRepository =
        context.read<ExternalParticipantRepository>();

    var alreadySeeded = false;
    try {
      final existing = await activityRepository.getAll();
      alreadySeeded =
          existing.any((activity) => activity.denomination == _seedMarker);
    } catch (_) {
      // Si la base local tiene datos viejos o incompletos, seguimos con la demo.
    }

    if (alreadySeeded) {
      await activityCubit.loadActivities();
      return;
    }

    final strategies = [
      Strategy(strategyId: 9101, name: 'Fortalecimiento institucional'),
      Strategy(strategyId: 9102, name: 'Transformación digital'),
      Strategy(strategyId: 9103, name: 'Calidad y excelencia'),
    ];
    final leaders = [
      InternalLeader(internalLeaderId: 9101, name: 'Ana Pérez'),
      InternalLeader(internalLeaderId: 9102, name: 'Luis Fernández'),
      InternalLeader(internalLeaderId: 9103, name: 'Marta Rodríguez'),
    ];
    final objectives = [
      Objective(
          objectiveId: 9101,
          name: 'Fortalecer la planificación institucional'),
      Objective(objectiveId: 9102, name: 'Mejorar la transformación digital'),
      Objective(objectiveId: 9103, name: 'Elevar la calidad de los procesos'),
      Objective(objectiveId: 9104, name: 'Desarrollar competencias del claustro'),
    ];
    final processes = [
      Process(processId: 9101, name: 'Gestión académica'),
      Process(processId: 9102, name: 'Gestión de proyectos'),
      Process(processId: 9103, name: 'Innovación y desarrollo'),
      Process(processId: 9104, name: 'Aseguramiento de la calidad'),
    ];
    final participants = [
      Participant(participantId: 9101, name: 'Laura Díaz'),
      Participant(participantId: 9102, name: 'Carlos Gómez'),
      Participant(participantId: 9103, name: 'María López'),
      Participant(participantId: 9104, name: 'Jorge Ramírez'),
      Participant(participantId: 9105, name: 'Elena Torres'),
      Participant(participantId: 9106, name: 'Daniel Herrera'),
    ];
    final externalParticipants = [
      ExternalParticipant(
          externalParticipantId: 9101, name: 'Patricia Núñez'),
      ExternalParticipant(
          externalParticipantId: 9102, name: 'Roberto Salas'),
      ExternalParticipant(
          externalParticipantId: 9103, name: 'Yamila Castro'),
      ExternalParticipant(
          externalParticipantId: 9104, name: 'Miguel Ángel Ruiz'),
    ];

    for (final strategy in strategies) {
      await _ignoreDuplicate(() => strategyRepository.insert(strategy));
    }
    for (final leader in leaders) {
      await _ignoreDuplicate(() => leaderRepository.insert(leader));
    }
    for (final objective in objectives) {
      await _ignoreDuplicate(() => objectiveRepository.insert(objective));
    }
    for (final process in processes) {
      await _ignoreDuplicate(() => processRepository.insert(process));
    }
    for (final participant in participants) {
      await _ignoreDuplicate(() => participantRepository.insertParticipant(participant));
    }
    for (final external in externalParticipants) {
      await _ignoreDuplicate(
          () => externalParticipantRepository.insert(external));
    }

    final today = DateTime.now();
    final day = DateTime(today.year, today.month, today.day);
    DateTime at(int days, int hour, [int minute = 0]) =>
        day.add(Duration(days: days, hours: hour, minutes: minute));

    final activities = [
      _activity(
        generalId: 9101,
        title: _seedMarker,
        start: at(0, 8),
        end: at(0, 10),
        color: const Color(0xFF00897B),
        place: 'Sala de reuniones 1',
        strategy: strategies[0],
        leader: leaders[0],
        objectives: [objectives[0]],
        processes: [processes[0]],
        participants: [participants[0], participants[1]],
        externalParticipants: [externalParticipants[0]],
        meeting: 1,
      ),
      _activity(
        generalId: 9102,
        title: 'Revisión de objetivos del trimestre',
        start: at(0, 11),
        end: at(0, 12, 30),
        color: const Color(0xFF1E88E5),
        place: 'Despacho de dirección',
        strategy: strategies[0],
        leader: leaders[1],
        objectives: [objectives[1]],
        processes: [processes[1]],
        participants: [participants[1], participants[2]],
      ),
      _activity(
        generalId: 9103,
        title: 'Taller de indicadores',
        start: at(0, 14),
        end: at(0, 16),
        color: const Color(0xFFFF8F00),
        place: 'Laboratorio 2',
        strategy: strategies[1],
        leader: leaders[0],
        objectives: [objectives[2]],
        processes: [processes[2]],
        participants: [participants[0], participants[2], participants[3]],
        externalParticipants: [externalParticipants[1]],
      ),
      _activity(
        generalId: 9104,
        title: 'Reunión con decanos',
        start: at(1, 9),
        end: at(1, 10),
        color: const Color(0xFF8E24AA),
        place: 'Sala del consejo',
        strategy: strategies[1],
        leader: leaders[2],
        objectives: [objectives[3]],
        processes: [processes[3]],
        participants: [participants[3], participants[4]],
        externalParticipants: [externalParticipants[2]],
        meeting: 1,
      ),
      _activity(
        generalId: 9105,
        title: 'Seguimiento de proyectos',
        start: at(1, 11),
        end: at(1, 12),
        color: const Color(0xFF43A047),
        place: 'Videoconferencia',
        strategy: strategies[2],
        leader: leaders[1],
        objectives: [objectives[0], objectives[2]],
        processes: [processes[1], processes[2]],
        participants: [participants[1], participants[5]],
        videoConference: 1,
      ),
      _activity(
        generalId: 9106,
        title: 'Feria de innovación',
        start: at(2, 10),
        end: at(2, 16),
        color: const Color(0xFFE53935),
        place: 'Patio central',
        strategy: strategies[2],
        leader: leaders[0],
        objectives: [objectives[1], objectives[3]],
        processes: [processes[2], processes[3]],
        participants: [
          participants[0],
          participants[1],
          participants[2],
          participants[4],
        ],
        externalParticipants: [
          externalParticipants[0],
          externalParticipants[3],
        ],
        extraPlan: 1,
      ),
      _activity(
        generalId: 9107,
        title: 'Comité de calidad',
        start: at(3, 9),
        end: at(3, 11),
        color: const Color(0xFF5E35B1),
        place: 'Sala de calidad',
        strategy: strategies[0],
        leader: leaders[2],
        objectives: [objectives[2]],
        processes: [processes[3]],
        participants: [participants[2], participants[5]],
        controlActivity: 1,
      ),
      _activity(
        generalId: 9108,
        title: 'Capacitación docente',
        start: at(4, 13),
        end: at(4, 15, 30),
        color: const Color(0xFF00ACC1),
        place: 'Aula 12',
        strategy: strategies[1],
        leader: leaders[1],
        objectives: [objectives[3]],
        processes: [processes[0]],
        participants: [
          participants[0],
          participants[3],
          participants[4],
          participants[5],
        ],
        externalParticipants: [externalParticipants[1]],
      ),
      _activity(
        generalId: 9109,
        title: 'Entrega de informe mensual',
        start: at(5, 16),
        end: at(5, 17),
        color: const Color(0xFFFDD835),
        place: 'Secretaría',
        strategy: strategies[2],
        leader: leaders[2],
        objectives: [objectives[0]],
        processes: [processes[1]],
        participants: [participants[1]],
        punctuated: 1,
      ),
      _activity(
        generalId: 9110,
        title: 'Reunión de estrategia',
        start: at(7, 9),
        end: at(7, 10, 30),
        color: const Color(0xFF3949AB),
        place: 'Sala de reuniones 2',
        strategy: strategies[0],
        leader: leaders[0],
        objectives: [objectives[1]],
        processes: [processes[2]],
        participants: [participants[0], participants[2], participants[4]],
        meeting: 1,
      ),
      _activity(
        generalId: 9111,
        title: 'Auditoría interna',
        start: at(10, 8, 30),
        end: at(10, 12),
        color: const Color(0xFF6D4C41),
        place: 'Oficina de auditoría',
        strategy: strategies[1],
        leader: leaders[1],
        objectives: [objectives[2]],
        processes: [processes[3]],
        participants: [participants[3], participants[5]],
        externalParticipants: [externalParticipants[3]],
      ),
      _activity(
        generalId: 9112,
        title: 'Presentación de resultados',
        start: at(14, 15),
        end: at(14, 16, 30),
        color: const Color(0xFFD81B60),
        place: 'Auditorio principal',
        strategy: strategies[2],
        leader: leaders[0],
        objectives: [objectives[3]],
        processes: [processes[0]],
        participants: [
          participants[0],
          participants[1],
          participants[2],
          participants[3],
          participants[4],
        ],
        externalParticipants: [
          externalParticipants[0],
          externalParticipants[1],
          externalParticipants[2],
        ],
      ),
    ];

    for (final activity in activities) {
      await activityRepository.insert(activity);
    }

    await activityCubit.loadActivities();
  }

  static Activity _activity({
    required int generalId,
    required String title,
    required DateTime start,
    required DateTime end,
    required Color color,
    required String place,
    required Strategy strategy,
    required InternalLeader leader,
    required List<Objective> objectives,
    required List<Process> processes,
    required List<Participant> participants,
    List<ExternalParticipant> externalParticipants = const [],
    String externalLeader = '',
    int videoConference = 0,
    int controlActivity = 0,
    int punctuated = 0,
    int extraPlan = 0,
    int meeting = 0,
  }) {
    return Activity(
      activityId: 0,
      activityColor: color,
      generalActivityId: generalId,
      denomination: title,
      startDate: start,
      endDate: end,
      place: place,
      strategy: strategy,
      internalLeader: leader,
      externalLeader: externalLeader,
      videoConference: videoConference,
      controlActivity: controlActivity,
      punctuated: punctuated,
      extraPlan: extraPlan,
      meeting: meeting,
      objectives: objectives,
      processes: processes,
      participants: participants,
      externalParticipants: externalParticipants,
    );
  }

  static Future<void> _ignoreDuplicate(Future<int> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Si el dato demo ya existía, seguimos con el resto.
    }
  }
}
