import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../doctor_shell.dart';

class DoctorDashboardScreen extends ConsumerWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dashboard = ref.watch(doctorDashboardProvider);

    return dashboard.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.dashboard)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.dashboard)),
        body: Center(child: Text(l10n.noDataAvailable)),
      ),
      data: (data) {
        final width = MediaQuery.sizeOf(context).width;
        final crossAxisCount = width > 900 ? 3 : (width > 600 ? 2 : 1);
        final adherence = _medAdherence(data['medication_overview'], l10n);

        return Scaffold(
          appBar: AppBar(title: Text(l10n.dashboard)),
          body: RefreshIndicator(
            onRefresh: () async => ref.invalidate(doctorDashboardProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.dashboard,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.8,
                  children: [
                    _StatCard(
                      title: l10n.totalPatients,
                      value: '${data['total_patients'] ?? 0}',
                      icon: Icons.people,
                      color: Colors.teal,
                    ),
                    _StatCard(
                      title: l10n.pendingEmergencies,
                      value: '${data['pending_emergencies'] ?? 0}',
                      icon: Icons.emergency,
                      color: Colors.red,
                    ),
                    _StatCard(
                      title: l10n.medicationAdherence,
                      value: adherence,
                      icon: Icons.medication,
                      color: Colors.blue,
                    ),
                    _StatCard(
                      title: l10n.pendingActivities,
                      value: '${data['pending_activities'] ?? 0}',
                      icon: Icons.task_alt,
                      color: Colors.indigo,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if ((data['patients_needing_attention'] as List?)?.isNotEmpty ==
                    true) ...[
                  Text(
                    l10n.patientsNeedingAttention,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ...(data['patients_needing_attention'] as List).map(
                    (p) => Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.warning_amber,
                          color: Colors.orange,
                        ),
                        title: Text(p['name'] ?? ''),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  l10n.recentlyCompletedGames,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if ((data['recent_updates'] as List?)?.isEmpty ?? true)
                  Text(l10n.noDataAvailable)
                else
                  ...(data['recent_updates'] as List).map(
                    (u) => Card(
                      child: ListTile(
                        title: Text(u['patient_name'] ?? ''),
                        subtitle: Text('${u['detail'] ?? ''}'),
                        trailing: Text(_shortTime(u['time'] as String?)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _medAdherence(dynamic overview, AppLocalizations l10n) {
    if (overview == null) return l10n.insufficientData;
    final taken = (overview['taken'] ?? 0) as num;
    final skipped = (overview['skipped'] ?? 0) as num;
    final missed = (overview['missed'] ?? 0) as num;
    final total = taken + skipped + missed;
    if (total == 0) return l10n.insufficientData;
    return '${((taken / total) * 100).round()}%';
  }

  String _shortTime(String? time) {
    if (time == null) return '';
    try {
      final dt = DateTime.parse(time);
      return '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return time;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
