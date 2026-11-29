import 'package:sipac_mobile_4/core/data/entities/credential.dart';
import 'package:sipac_mobile_4/core/data/entities/internal_leader.dart';
import 'package:sipac_mobile_4/core/data/entities/strategy.dart';
import 'package:sipac_mobile_4/core/data/repositories/activity_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/internal_leader_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/strategy_repository.dart';
import 'package:sipac_mobile_4/core/data/user_preferences.dart';
import 'package:sipac_mobile_4/core/domain/use_case.dart';

class ActivitySyncService {
  static final Strategy _fallbackStrategy =
      Strategy(strategyId: 0, name: 'Sin estrategia');
  static final InternalLeader _fallbackLeader =
      InternalLeader(internalLeaderId: 0, name: 'Sin líder');

  final ActivityRepository _activityRepository;
  final StrategyRepository _strategyRepository;
  final InternalLeaderRepository _leaderRepository;

  ActivitySyncService({
    required ActivityRepository activityRepository,
    required StrategyRepository strategyRepository,
    required InternalLeaderRepository leaderRepository,
  })  : _activityRepository = activityRepository,
        _strategyRepository = strategyRepository,
        _leaderRepository = leaderRepository;

  Future<int> sync() async {
    final credential = tryCredentialFromJson(UserPreferences().userData);
    if (credential == null) {
      throw StateError('Inicia sesión con SIPAC para sincronizar.');
    }

    final remote = await UseCase.getAllActivity(
      credential.server,
      credential.token,
    );

    if (remote.isEmpty) {
      throw StateError('SIPAC no devolvió actividades para sincronizar.');
    }

    await _ensureFallbackEntities();

    for (final activity in remote) {
      activity.strategy ??= _fallbackStrategy;
      activity.internalLeader ??= _fallbackLeader;
      await _activityRepository.upsert(activity);
    }

    return remote.length;
  }

  Future<void> _ensureFallbackEntities() async {
    try {
      await _strategyRepository.insert(_fallbackStrategy);
    } catch (_) {
      // Ya existe.
    }
    try {
      await _leaderRepository.insert(_fallbackLeader);
    } catch (_) {
      // Ya existe.
    }
  }
}
