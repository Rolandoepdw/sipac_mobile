import 'dart:convert';

import 'package:sipac_mobile_4/core/data/data_source/http_provider.dart';
import 'package:sipac_mobile_4/core/data/entities/activity.dart';
import 'package:sipac_mobile_4/core/data/entities/credential.dart';
import 'package:sipac_mobile_4/core/data/entities/internal_leader.dart';
import 'package:sipac_mobile_4/core/data/entities/strategy.dart';
import 'package:sipac_mobile_4/core/data/user_preferences.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/utils/date_utils.dart';
import 'package:sipac_mobile_4/core/utils/utils.dart';

class UseCase {
  static Future<int> login(
    String server,
    String user,
    String password,
  ) async {
    try {
      final normalizedServer = HttpProvider.normalizeServer(server);
      final response = await HttpProvider(server: normalizedServer).login(
        user,
        password,
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final token = body['token'] as String?;
        if (token == null) return 0;

        final credential = Credential(
          token: token,
          server: normalizedServer,
          name: user,
          // La contraseña no se persiste en el dispositivo.
          password: '',
        );

        UserPreferences().userData = credentialToJson(credential);
        UserPreferences().server = normalizedServer;
      }

      return response.statusCode;
    } catch (_) {
      return 0;
    }
  }

  static Future<int> logout(String server, String token) async {
    try {
      final response = await HttpProvider(server: server).logout(token);
      if (response.statusCode == 200) {
        await UserPreferences().removeUserPreferencesData();
      }
      return response.statusCode;
    } catch (_) {
      return 0;
    }
  }

  static Future<List<Activity>> getAllActivity(
    String server,
    String token,
  ) async {
    final response = await HttpProvider(server: server).getAllActivities(
      token,
      firstDayOfTheYear,
      lastDayOfTheYear,
    );

    if (response.statusCode != 200) {
      throw Exception('SIPAC respondió ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body);
    final list = decoded['results'];
    if (list is! List) {
      throw Exception('Respuesta inesperada de SIPAC.');
    }

    final activities = <Activity>[];

    for (final raw in list) {
      try {
        final item = Map<String, dynamic>.from(raw as Map);

        activities.add(Activity(
          activityId: item['id'] as int,
          generalActivityId: item['id'] as int,
          activityColor: primaryColor,
          denomination: item['title'] as String? ?? '',
          startDate: DateTime.parse(item['start'] as String),
          endDate: DateTime.parse(item['end'] as String),
          place: item['lugar'] as String? ?? '',
          strategy: _strategyFrom(item['strategy_info']),
          internalLeader: _leaderFrom(item['leader_info']),
          externalLeader: item['external_leader_info']?.toString() ?? '',
          punctuated: boolToInt(item['puntualizada_x_mod'] == true),
          controlActivity: 1,
          extraPlan: 0,
          meeting: 1,
          videoConference: 0,
          externalParticipants: const [],
          objectives: const [],
          participants: const [],
          processes: const [],
        ));
      } catch (_) {
        // Ignora una actividad malformada y sigue con las demás.
      }
    }

    return activities;
  }

  static Strategy? _strategyFrom(dynamic value) {
    if (value is! Map) return null;
    final map = Map<String, dynamic>.from(value);
    final id = map['strategyId'] ?? map['id'];
    if (id is! int) return null;
    return Strategy(
      strategyId: id,
      name: map['name']?.toString() ?? 'Estrategia',
    );
  }

  static InternalLeader? _leaderFrom(dynamic value) {
    if (value is! Map) return null;
    final map = Map<String, dynamic>.from(value);
    final id = map['internalLeaderId'] ?? map['id'];
    if (id is! int) return null;
    return InternalLeader(
      internalLeaderId: id,
      name: map['name']?.toString() ?? 'Líder',
    );
  }
}
