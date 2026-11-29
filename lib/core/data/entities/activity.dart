import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/data/entities/external_participant.dart';
import 'package:sipac_mobile_4/core/data/entities/internal_leader.dart';
import 'package:sipac_mobile_4/core/data/entities/objective.dart';
import 'package:sipac_mobile_4/core/data/entities/participant.dart';
import 'package:sipac_mobile_4/core/data/entities/process.dart';
import 'package:sipac_mobile_4/core/data/entities/strategy.dart';

Activity activityFromJson(String str) => Activity.fromJson(json.decode(str));

String activityToJson(Activity data) => json.encode(data.toJson());

class Activity {
  int activityId;
  Color activityColor;
  int generalActivityId;
  String denomination;
  DateTime startDate;
  DateTime endDate;
  String place;
  Strategy? strategy;
  InternalLeader? internalLeader;
  String externalLeader;
  int videoConference;
  int controlActivity;
  int punctuated;
  int extraPlan;
  int meeting;
  List<Objective> objectives;
  List<Process> processes;
  List<Participant> participants;
  List<ExternalParticipant> externalParticipants;

  Activity({
    required this.activityId,
    required this.activityColor,
    required this.generalActivityId,
    required this.denomination,
    required this.startDate,
    required this.endDate,
    required this.place,
    required this.strategy,
    required this.internalLeader,
    required this.externalLeader,
    required this.videoConference,
    required this.controlActivity,
    required this.punctuated,
    required this.extraPlan,
    required this.meeting,
    required this.objectives,
    required this.processes,
    required this.participants,
    required this.externalParticipants,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    final strategyJson = json["strategy"];
    final leaderJson = json["internalLeader"];

    return Activity(
      activityId: json["activityId"] as int,
      activityColor: Color((json["activityColor"] as int?) ?? 0xFF6C3FB5),
      generalActivityId: json["generalActivityId"] as int,
      denomination: json["denomination"] as String? ?? '',
      startDate: json["startDate"] is DateTime
          ? json["startDate"] as DateTime
          : DateTime.parse(json["startDate"] as String),
      endDate: json["endDate"] is DateTime
          ? json["endDate"] as DateTime
          : DateTime.parse(json["endDate"] as String),
      place: json["place"] as String? ?? '',
      strategy: strategyJson is Map
          ? Strategy.fromJson(Map<String, dynamic>.from(strategyJson))
          : null,
      internalLeader: leaderJson is Map
          ? InternalLeader.fromJson(Map<String, dynamic>.from(leaderJson))
          : null,
      externalLeader: json["externalLeader"] as String? ?? '',
      videoConference: json["videoConference"] as int? ?? 0,
      controlActivity: json["controlActivity"] as int? ?? 0,
      punctuated: json["punctuated"] as int? ?? 0,
      extraPlan: json["extraPlan"] as int? ?? 0,
      meeting: json["meeting"] as int? ?? 0,
      objectives: (json["objectives"] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((item) => Objective.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      processes: (json["processes"] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((item) => Process.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      participants: (json["participants"] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((item) => Participant.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      externalParticipants:
          (json["externalParticipants"] as List<dynamic>? ?? const [])
              .whereType<Map>()
              .map((item) => ExternalParticipant.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        // "activityId": activityId,
        "activityColor": activityColor.value,
        "generalActivityId": generalActivityId,
        "denomination": denomination,
        "startDate": startDate.toIso8601String(),
        "endDate": endDate.toIso8601String(),
        "place": place,
        "strategy": strategy?.strategyId,
        "internalLeader": internalLeader?.internalLeaderId,
        "externalLeader": externalLeader,
        "videoConference": videoConference,
        "controlActivity": controlActivity,
        "punctuated": punctuated,
        "extraPlan": extraPlan,
        "meeting": meeting,
      };

  @override
  String toString() {
    return denomination;
  }

  @override
  bool operator ==(Object other) =>
      activityId == (other as Activity).activityId;
}
