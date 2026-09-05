import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../core/providers/providers.dart';
import '../../domain/models/models.dart';
import '../../data/api/api_client.dart';

class SyncStatusBanner extends ConsumerWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncAsync = ref.watch(syncMetadataProvider);
    final l10n = AppLocalizations.of(context)!;

    return syncAsync.when(
      data: (meta) {
        String text;
        Color color;
        switch (meta.status) {
          case SyncStatus.offline:
            text = l10n.offlineMode;
            color = Colors.orange.shade100;
          case SyncStatus.syncing:
            text = l10n.syncing;
            color = Colors.blue.shade100;
          case SyncStatus.synchronized:
            text = meta.lastSyncTime != null
                ? l10n.synchronized(_formatTime(meta.lastSyncTime!))
                : l10n.notSynchronizedYet;
            color = Colors.green.shade100;
          case SyncStatus.online:
            if (meta.pendingUploadCount > 0) {
              text = l10n.pendingData(meta.pendingUploadCount);
              color = Colors.blue.shade100;
            } else {
              return const SizedBox.shrink();
            }
        }
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: color,
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }

  String _formatTime(DateTime time) {
    final h = time.hour > 12
        ? time.hour - 12
        : (time.hour == 0 ? 12 : time.hour);
    final ampm = time.hour >= 12 ? 'PM' : 'AM';
    return '$h:${time.minute.toString().padLeft(2, '0')} $ampm';
  }
}

class AuthRepository {
  final ApiClient _api;
  AuthRepository(this._api);

  Future<Session> loginDoctor({
    String? email,
    String? phone,
    required String password,
  }) async {
    final data = await _api.post('/auth/login', {
      'email': ?email,
      'phone': ?phone,
      'password': password,
    });
    return Session.fromJson(data, UserRole.doctor);
  }

  Future<Session> registerDoctor({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    final data = await _api.post('/auth/register', {
      'email': email,
      'password': password,
      'name': name,
      'phone': ?phone,
    });
    return Session.fromJson(data, UserRole.doctor);
  }

  Future<Session> pairPatient({
    required String pairingCode,
    required String deviceId,
  }) async {
    final data = await _api.post('/auth/pair', {
      'pairing_code': pairingCode,
      'device_id': deviceId,
    });
    return Session.fromJson(data, UserRole.patient);
  }
}

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.read(apiClientProvider)),
);
