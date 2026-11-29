import 'dart:ui';

import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/data/entities/external_participant.dart';
import 'package:sipac_mobile_4/core/data/entities/objective.dart';
import 'package:sipac_mobile_4/core/data/entities/participant.dart';
import 'package:sipac_mobile_4/core/data/entities/process.dart';
import 'package:sipac_mobile_4/core/data/repositories/internal_leader_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/strategy_repository.dart';
import 'package:sqflite/sqflite.dart';

class ActivityRepository {
  final Database _database;

  ActivityRepository(this._database);

  //------------------------------- Select query -------------------------------

  Future<Activity?> getById(int activityId) async {
    final result = await _database.query(
      'Activity',
      where: 'activityId = ?',
      whereArgs: [activityId],
    );

    if (result.isEmpty) return null;
    return _activityFromRow(result.first);
  }

  Future<List<Activity>> getAll() async {
    final result = await _database.query('Activity');
    return Future.wait(result.map(_activityFromRow));
  }

  Future<Activity> _activityFromRow(Map<String, dynamic> activityData) async {
    final activityId = activityData['activityId'] as int;
    final strategyId = activityData['strategy'] as int?;
    final internalLeaderId = activityData['internalLeader'] as int?;

    final strategy = strategyId == null
        ? null
        : await StrategyRepository(_database).getById(strategyId);
    final internalLeader = internalLeaderId == null
        ? null
        : await InternalLeaderRepository(_database).getById(internalLeaderId);

    final objectives = await getObjectivesByActivity(activityId);
    final processes = await getProcessesByActivity(activityId);
    final participants = await getParticipantsByActivity(activityId);
    final externalParticipants =
        await getExternalParticipantsByActivity(activityId);

    return Activity(
      activityId: activityId,
      activityColor:
          Color((activityData['activityColor'] as int?) ?? 0xFF6C3FB5),
      generalActivityId:
          (activityData['generalActivityId'] as int?) ?? activityId,
      denomination: activityData['denomination'] as String? ?? '',
      startDate: DateTime.parse(activityData['startDate'] as String),
      endDate: DateTime.parse(activityData['endDate'] as String),
      place: activityData['place'] as String? ?? '',
      strategy: strategy,
      internalLeader: internalLeader,
      externalLeader: activityData['externalLeader'] as String? ?? '',
      videoConference: activityData['videoConference'] as int? ?? 0,
      controlActivity: activityData['controlActivity'] as int? ?? 0,
      punctuated: activityData['punctuated'] as int? ?? 0,
      extraPlan: activityData['extraPlan'] as int? ?? 0,
      meeting: activityData['meeting'] as int? ?? 0,
      objectives: objectives,
      processes: processes,
      participants: participants,
      externalParticipants: externalParticipants,
    );
  }

  //------------------------------- Insert query -------------------------------

  Future<int> insert(Activity activity) async {
    final result = await _database.insert('Activity', activity.toJson());

    if (activity.objectives.isNotEmpty) {
      for (Objective objective in activity.objectives) {
        await _database.insert('ActivityObjective',
            {'ActivityId': result, 'ObjectiveId': objective.objectiveId});
      }
    }
    if (activity.processes.isNotEmpty) {
      for (Process process in activity.processes) {
        await _database.insert('ActivityProcess',
            {'ActivityId': result, 'ProcessId': process.processId});
      }
    }

    if (activity.participants.isNotEmpty) {
      for (Participant participant in activity.participants) {
        await _database.insert('ActivityParticipant',
            {'ActivityId': result, 'ParticipantId': participant.participantId});
      }
    }

    if (activity.externalParticipants.isNotEmpty) {
      for (ExternalParticipant externalParticipant
          in activity.externalParticipants) {
        await _database.insert('ActivityExternalParticipant', {
          'ActivityId': result,
          'ExternalParticipantId': externalParticipant.externalParticipantId
        });
      }
    }
    return result;
  }

  //------------------------------- Upsert query -------------------------------

  Future<int> upsert(Activity activity) async {
    final existing = await _database.query(
      'Activity',
      columns: ['activityId'],
      where: 'generalActivityId = ?',
      whereArgs: [activity.generalActivityId],
      limit: 1,
    );

    if (existing.isEmpty) {
      return insert(activity);
    }

    final localId = existing.first['activityId'] as int;
    final local = await getById(localId);
    if (local == null) {
      return insert(activity);
    }

    activity.activityId = localId;
    if (activity.strategy == null || activity.strategy!.strategyId == 0) {
      activity.strategy = local.strategy ?? activity.strategy;
    }
    if (activity.internalLeader == null ||
        activity.internalLeader!.internalLeaderId == 0) {
      activity.internalLeader = local.internalLeader ?? activity.internalLeader;
    }
    if (activity.externalLeader.isEmpty) {
      activity.externalLeader = local.externalLeader;
    }
    if (activity.objectives.isEmpty) {
      activity.objectives = local.objectives;
    }
    if (activity.processes.isEmpty) {
      activity.processes = local.processes;
    }
    if (activity.participants.isEmpty) {
      activity.participants = local.participants;
    }
    if (activity.externalParticipants.isEmpty) {
      activity.externalParticipants = local.externalParticipants;
    }

    return update(activity);
  }

  //------------------------------- Update query -------------------------------

  Future<int> update(Activity activity) async {
    // Delete old relationships in ActivityObjective table
    await _database.delete(
      'ActivityObjective',
      where: 'activityId = ?',
      whereArgs: [activity.activityId],
    );

    // Insert the new relationships into the ActivityObjective table
    for (Objective objective in activity.objectives) {
      await _database.insert('ActivityObjective', {
        'activityId': activity.activityId,
        'objectiveId': objective.objectiveId,
      });
    }

    // Delete old relationships in ActivityProcess table
    await _database.delete(
      'ActivityProcess',
      where: 'activityId = ?',
      whereArgs: [activity.activityId],
    );

    // Insert the new relationships into the ActivityObjective table
    for (Process process in activity.processes) {
      await _database.insert('ActivityProcess', {
        'activityId': activity.activityId,
        'processId': process.processId,
      });
    }

    // Delete old relationships in ActivityParticipant table
    await _database.delete(
      'ActivityParticipant',
      where: 'activityId = ?',
      whereArgs: [activity.activityId],
    );

    // Insert the new relationships into the ActivityParticipant table
    for (Participant participant in activity.participants) {
      await _database.insert('ActivityParticipant', {
        'activityId': activity.activityId,
        'participantId': participant.participantId,
      });
    }

    // Delete old relationships in ActivityExternalParticipant table
    await _database.delete(
      'ActivityExternalParticipant',
      where: 'activityId = ?',
      whereArgs: [activity.activityId],
    );

    // Insert the new relationships into the ActivityExternalParticipant table
    for (ExternalParticipant externalParticipant
        in activity.externalParticipants) {
      await _database.insert('ActivityExternalParticipant', {
        'activityId': activity.activityId,
        'externalParticipantId': externalParticipant.externalParticipantId,
      });
    }

    return _database.update(
      'Activity',
      activity.toJson(),
      where: 'activityId = ?',
      whereArgs: [activity.activityId],
    );
  }

  //------------------------------- Delete query -------------------------------

  Future<int> delete(Activity activity) async {
    if (activity.objectives.isNotEmpty) {
      await _database.delete('ActivityObjective',
          where: 'activityId = ?', whereArgs: [activity.activityId]);
    }

    if (activity.processes.isNotEmpty) {
      await _database.delete('ActivityProcess',
          where: 'activityId = ?', whereArgs: [activity.activityId]);
    }

    if (activity.participants.isNotEmpty) {
      await _database.delete('ActivityParticipant',
          where: 'activityId = ?', whereArgs: [activity.activityId]);
    }

    if (activity.externalParticipants.isNotEmpty) {
      await _database.delete('ActivityExternalParticipant',
          where: 'activityId = ?', whereArgs: [activity.activityId]);
    }

    return await _database.delete('Activity',
        where: 'activityId = ?', whereArgs: [activity.activityId]);
  }

  //--------------------------------- m-m query --------------------------------

  Future<List<Objective>> getObjectivesByActivity(int activityId) async {
    final result = await _database.rawQuery(
        'SELECT Objective.* FROM Objective INNER JOIN ActivityObjective ON '
        'ActivityObjective.objectiveId = Objective.objectiveId INNER JOIN '
        'Activity ON ActivityObjective.activityId = Activity.activityId '
        'WHERE Activity.activityId = ?',
        [activityId]);
    List<Objective> list = result.isNotEmpty
        ? result.map((e) => Objective.fromJson(e)).toList()
        : [];
    return list;
  }

  Future<List<Process>> getProcessesByActivity(int activityId) async {
    final result = await _database
        .rawQuery('SELECT Process.* FROM Process INNER JOIN ActivityProcess ON '
            'ActivityProcess.processId = Process.processId INNER JOIN '
            'Activity ON ActivityProcess.activityId = Activity.activityId '
            'WHERE Activity.activityId = ?',
        [activityId]);
    List<Process> list = result.isNotEmpty
        ? result.map((e) => Process.fromJson(e)).toList()
        : [];
    return list;
  }

  Future<List<Participant>> getParticipantsByActivity(int activityId) async {
    final result = await _database.rawQuery(
        'SELECT Participant.* FROM Participant INNER JOIN ActivityParticipant ON '
        'ActivityParticipant.participantId = Participant.participantId INNER JOIN '
        'Activity ON ActivityParticipant.activityId = Activity.activityId '
        'WHERE Activity.activityId = ?',
        [activityId]);
    List<Participant> list = result.isNotEmpty
        ? result.map((e) => Participant.fromJson(e)).toList()
        : [];
    return list;
  }

  Future<List<ExternalParticipant>> getExternalParticipantsByActivity(
      int activityId) async {
    final result = await _database.rawQuery(
        'SELECT ExternalParticipant.* FROM ExternalParticipant INNER JOIN ActivityExternalParticipant ON '
        'ActivityExternalParticipant.externalParticipantId = ExternalParticipant.externalParticipantId INNER JOIN '
        'Activity ON ActivityExternalParticipant.activityId = Activity.activityId '
        'WHERE Activity.activityId = ?',
        [activityId]);
    List<ExternalParticipant> list = result.isNotEmpty
        ? result.map((e) => ExternalParticipant.fromJson(e)).toList()
        : [];
    return list;
  }
}
