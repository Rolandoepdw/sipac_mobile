import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sipac_mobile_4/core/data/entities/credential.dart';
import 'package:sipac_mobile_4/core/data/repositories/activity_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/internal_leader_repository.dart';
import 'package:sipac_mobile_4/core/data/repositories/strategy_repository.dart';
import 'package:sipac_mobile_4/core/data/sync/activity_sync_service.dart';
import 'package:sipac_mobile_4/core/data/user_preferences.dart';
import 'package:sipac_mobile_4/core/domain/activity_cubit/activity_cubit.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';

class SyncPage extends StatefulWidget {
  const SyncPage({Key? key}) : super(key: key);

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  bool _loading = false;
  bool _error = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    final credential = tryCredentialFromJson(UserPreferences().userData);
    final isDemo = credential == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sincronizar'),
        centerTitle: true,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(highPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(highPadding),
                child: Column(
                  children: [
                    Icon(Icons.cloud_sync_outlined,
                        size: 56, color: primaryColor),
                    const SizedBox(height: mediumPadding),
                    Text(
                      isDemo ? 'Modo demo' : 'Sesión SIPAC',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: lowPadding),
                    Text(
                      isDemo
                          ? 'Estás viendo actividades locales de ejemplo. '
                              'Para sincronizar con SIPAC, inicia sesión con '
                              'un servidor y credenciales válidas.'
                          : 'Servidor: ${credential?.server ?? ''}\n'
                              'Usuario: ${credential?.name ?? ''}',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: highPadding),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('sync_now_button'),
                        onPressed: isDemo || _loading ? null : _sync,
                        icon: _loading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.sync),
                        label: Text(
                          isDemo
                              ? 'Inicia sesión para sincronizar'
                              : (_loading
                                  ? 'Sincronizando...'
                                  : 'Sincronizar ahora'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_message != null) ...[
              const SizedBox(height: mediumPadding),
              Container(
                padding: const EdgeInsets.all(mediumPadding),
                decoration: BoxDecoration(
                  color: _error
                      ? Colors.red.withValues(alpha: 0.08)
                      : Colors.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(mediumRadius),
                  border: Border.all(
                    color: _error
                        ? Colors.red.withValues(alpha: 0.35)
                        : Colors.green.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  _message!,
                  style: TextStyle(
                    color: _error ? Colors.red.shade700 : Colors.green.shade800,
                  ),
                ),
              ),
            ],
            const SizedBox(height: highPadding),
            Text(
              'La sincronización actualiza las actividades que ya existen '
              'por su ID de SIPAC y conserva los datos locales que el '
              'servidor no envía.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sync() async {
    setState(() {
      _loading = true;
      _error = false;
      _message = null;
    });

    try {
      final service = ActivitySyncService(
        activityRepository: context.read<ActivityRepository>(),
        strategyRepository: context.read<StrategyRepository>(),
        leaderRepository: context.read<InternalLeaderRepository>(),
      );
      final count = await service.sync();
      await context.read<ActivityCubit>().loadActivities();

      if (!mounted) return;
      setState(() {
        _message = 'Se sincronizaron $count actividades.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _message = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }
}
