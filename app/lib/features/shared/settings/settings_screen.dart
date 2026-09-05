import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/providers/providers.dart';
import '../../shared/widgets/sync_status_banner.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    final settings = ref.watch(settingsProvider);
    final sync = ref.watch(syncMetadataProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          const SyncStatusBanner(),
          ListTile(
            title: Text(
              l10n.account,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(session?.name ?? ''),
            subtitle: Text(session?.email ?? session?.role.name ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.logout),
            onTap: () async {
              await ref.read(sessionProvider.notifier).logout();
              if (context.mounted) context.go('/');
            },
          ),
          const Divider(),
          ListTile(
            title: Text(
              l10n.language,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          RadioListTile<String>(
            title: Text(l10n.english),
            value: 'en',
            groupValue: settings.locale,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(locale: v)),
          ),
          RadioListTile<String>(
            title: Text(l10n.hindi),
            value: 'hi',
            groupValue: settings.locale,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(locale: v)),
          ),
          RadioListTile<String>(
            title: Text(l10n.bengali),
            value: 'bn',
            groupValue: settings.locale,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(locale: v)),
          ),
          const Divider(),
          ListTile(
            title: Text(
              l10n.notifications,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          SwitchListTile(
            title: Text(l10n.medicine),
            value: settings.medicineReminders,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(medicineReminders: v)),
          ),
          SwitchListTile(
            title: Text(l10n.activities),
            value: settings.gameReminders,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(gameReminders: v)),
          ),
          SwitchListTile(
            title: Text(l10n.messages),
            value: settings.messageNotifications,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(messageNotifications: v)),
          ),
          SwitchListTile(
            title: Text(l10n.emergency),
            value: settings.emergencyNotifications,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(emergencyNotifications: v)),
          ),
          const Divider(),
          ListTile(
            title: Text(
              l10n.accessibility,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            title: Text(l10n.textSize),
            subtitle: Slider(
              value: settings.textScale,
              min: 0.9,
              max: 1.4,
              divisions: 5,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .update(settings.copyWith(textScale: v)),
            ),
          ),
          SwitchListTile(
            title: Text(l10n.highReadability),
            value: settings.highReadability,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(highReadability: v)),
          ),
          SwitchListTile(
            title: Text(l10n.reducedAnimation),
            value: settings.reducedAnimation,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(reducedAnimation: v)),
          ),
          SwitchListTile(
            title: Text(l10n.soundPreferences),
            value: settings.soundEnabled,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(soundEnabled: v)),
          ),
          const Divider(),
          ListTile(
            title: Text(
              l10n.connectivity,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          sync.when(
            data: (m) => Column(
              children: [
                ListTile(
                  title: Text(
                    m.status.name == 'offline' ? l10n.offline : l10n.online,
                  ),
                  subtitle: Text(
                    m.lastSyncTime != null
                        ? l10n.synchronized(
                            m.lastSyncTime!.toLocal().toString(),
                          )
                        : l10n.notSynchronizedYet,
                  ),
                ),
                ListTile(title: Text(l10n.pendingData(m.pendingUploadCount))),
                TextButton(
                  onPressed: () async {
                    await ref.read(syncEngineProvider).synchronize();
                    ref.invalidate(syncMetadataProvider);
                  },
                  child: Text(l10n.syncing),
                ),
              ],
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => ListTile(title: Text(l10n.notSynchronizedYet)),
          ),
        ],
      ),
    );
  }
}
