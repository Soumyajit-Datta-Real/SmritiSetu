import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/providers/providers.dart';

final patientsListProvider = FutureProvider<List<dynamic>>((ref) async {
  final data = await ref.read(apiClientProvider).get('/patients');
  return data['patients'] as List? ?? [];
});

class DoctorPatientsScreen extends ConsumerStatefulWidget {
  const DoctorPatientsScreen({super.key});

  @override
  ConsumerState<DoctorPatientsScreen> createState() =>
      _DoctorPatientsScreenState();
}

class _DoctorPatientsScreenState extends ConsumerState<DoctorPatientsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final patients = ref.watch(patientsListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.patients)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddPatient(context),
        icon: const Icon(Icons.person_add),
        label: Text(l10n.addPatient),
      ),
      body: patients.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.noDataAvailable)),
        data: (list) {
          if (list.isEmpty) return Center(child: Text(l10n.noDataAvailable));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final p = list[i] as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text((p['name'] as String).substring(0, 1)),
                  ),
                  title: Text(p['name'] as String),
                  subtitle: Text(
                    p['is_paired'] == 1 ? l10n.paired : l10n.notPaired,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showPatientDetail(p),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddPatient(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addPatient),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(labelText: l10n.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, nameController.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    try {
      final data = await ref.read(apiClientProvider).post('/patients', {
        'name': result,
      });
      if (!context.mounted) return;
      final code = data['patient']?['pairing_code'] as String? ?? '';
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.pairingCode),
          content: SelectableText(
            code,
            style: const TextStyle(fontSize: 28, letterSpacing: 4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.save),
            ),
          ],
        ),
      );
      ref.invalidate(patientsListProvider);
    } catch (_) {}
  }

  Future<void> _showPatientDetail(Map<String, dynamic> p) async {
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              p['name'] as String,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                try {
                  final data = await ref
                      .read(apiClientProvider)
                      .post('/patients/${p['id']}/regenerate-code', {});
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  if (!mounted) return;
                  await showDialog(
                    context: context,
                    builder: (d) => AlertDialog(
                      title: Text(l10n.pairingCode),
                      content: SelectableText(
                        data['pairing_code'] as String? ?? '',
                        style: const TextStyle(fontSize: 28, letterSpacing: 4),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(d),
                          child: Text(l10n.save),
                        ),
                      ],
                    ),
                  );
                } catch (_) {}
              },
              child: Text(l10n.pairingCode),
            ),
          ],
        ),
      ),
    );
  }
}
