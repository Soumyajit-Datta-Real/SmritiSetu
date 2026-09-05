import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/providers/providers.dart';
import '../../games/core/cognitive_game.dart';
import '../../games/game_registry.dart';
import 'doctor_patients_screen.dart';

class DoctorActivitiesScreen extends ConsumerStatefulWidget {
  const DoctorActivitiesScreen({super.key});

  @override
  ConsumerState<DoctorActivitiesScreen> createState() =>
      _DoctorActivitiesScreenState();
}

class _DoctorActivitiesScreenState
    extends ConsumerState<DoctorActivitiesScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final patients = ref.watch(patientsListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.activities)),
      body: patients.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.noDataAvailable)),
        data: (list) {
          if (list.isEmpty) return Center(child: Text(l10n.noDataAvailable));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.assignGame,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              ...list.map((p) {
                final m = p as Map<String, dynamic>;
                return Card(
                  child: ListTile(
                    title: Text(m['name'] as String),
                    trailing: IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => _assign(m['id'] as String),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Future<void> _assign(String patientId) async {
    final l10n = AppLocalizations.of(context)!;
    final games = GameRegistry.allIds;
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.assignGame),
        children: games
            .map(
              (id) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, id),
                child: Text(localizedGameName(l10n, id)),
              ),
            )
            .toList(),
      ),
    );
    if (selected == null) return;
    try {
      await ref.read(apiClientProvider).post('/games/assignments', {
        'patient_id': patientId,
        'game_id': selected,
        'frequency': 'daily',
        'difficulty': 1,
      });
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.save)));
      }
    } catch (_) {}
  }
}

class DoctorMedicationsScreen extends ConsumerStatefulWidget {
  const DoctorMedicationsScreen({super.key});

  @override
  ConsumerState<DoctorMedicationsScreen> createState() =>
      _DoctorMedicationsScreenState();
}

class _DoctorMedicationsScreenState
    extends ConsumerState<DoctorMedicationsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final patients = ref.watch(patientsListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.medications)),
      body: patients.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.noDataAvailable)),
        data: (list) {
          if (list.isEmpty) return Center(child: Text(l10n.noDataAvailable));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: list.map((p) {
              final m = p as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text(m['name'] as String),
                  trailing: IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _addMed(m['id'] as String),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Future<void> _addMed(String patientId) async {
    final l10n = AppLocalizations.of(context)!;
    final name = TextEditingController();
    final dosage = TextEditingController();
    final time = TextEditingController(text: '08:00');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addMedication),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: l10n.name),
            ),
            TextField(
              controller: dosage,
              decoration: InputDecoration(labelText: l10n.dosage),
            ),
            TextField(
              controller: time,
              decoration: InputDecoration(labelText: l10n.time),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    try {
      await ref.read(apiClientProvider).post('/medications', {
        'patient_id': patientId,
        'name': name.text.trim(),
        'dosage': dosage.text.trim(),
        'time_of_day': time.text.trim(),
        'frequency': 'daily',
        'start_date': DateTime.now().toIso8601String().split('T').first,
      });
    } catch (_) {}
  }
}

class DoctorMessagesScreen extends ConsumerStatefulWidget {
  const DoctorMessagesScreen({super.key});

  @override
  ConsumerState<DoctorMessagesScreen> createState() =>
      _DoctorMessagesScreenState();
}

class _DoctorMessagesScreenState extends ConsumerState<DoctorMessagesScreen> {
  String? _patientId;
  final _messageController = TextEditingController();
  List<dynamic> _messages = [];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final patients = ref.watch(patientsListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.messages)),
      body: patients.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.noDataAvailable)),
        data: (list) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: DropdownButtonFormField<String>(
                  initialValue: _patientId,
                  items: list.map((p) {
                    final m = p as Map<String, dynamic>;
                    return DropdownMenuItem(
                      value: m['id'] as String,
                      child: Text(m['name'] as String),
                    );
                  }).toList(),
                  onChanged: (v) async {
                    setState(() => _patientId = v);
                    if (v != null) {
                      final data = await ref.read(apiClientProvider).get(
                        '/messages',
                        {'patient_id': v},
                      );
                      setState(
                        () => _messages = data['messages'] as List? ?? [],
                      );
                    }
                  },
                  decoration: InputDecoration(labelText: l10n.patients),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) {
                    final m = _messages[i] as Map<String, dynamic>;
                    final mine = m['sender_role'] == 'doctor';
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: mine
                              ? Theme.of(context).colorScheme.primary
                                    .withValues(alpha: 0.15)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(m['content'] as String),
                      ),
                    );
                  },
                ),
              ),
              if (_patientId != null)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            hintText: l10n.typeMessage,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () async {
                          if (_messageController.text.trim().isEmpty) return;
                          await ref.read(apiClientProvider).post('/messages', {
                            'patient_id': _patientId,
                            'content': _messageController.text.trim(),
                          });
                          _messageController.clear();
                          final data = await ref.read(apiClientProvider).get(
                            '/messages',
                            {'patient_id': _patientId!},
                          );
                          setState(
                            () => _messages = data['messages'] as List? ?? [],
                          );
                        },
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class DoctorEmergenciesScreen extends ConsumerWidget {
  const DoctorEmergenciesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.emergencies)),
      body: FutureBuilder(
        future: ref.read(apiClientProvider).get('/emergencies'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = (snapshot.data?['events'] as List?) ?? [];
          if (events.isEmpty) return Center(child: Text(l10n.noDataAvailable));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (_, i) {
              final e = events[i] as Map<String, dynamic>;
              return Card(
                color: e['status'] == 'pending' ? Colors.red.shade50 : null,
                child: ListTile(
                  leading: const Icon(Icons.emergency, color: Colors.red),
                  title: Text(e['patient_name'] as String? ?? ''),
                  subtitle: Text('${e['triggered_at']}\n${e['status']}'),
                  isThreeLine: true,
                  trailing: e['status'] == 'pending'
                      ? TextButton(
                          onPressed: () async {
                            await ref
                                .read(apiClientProvider)
                                .patch('/emergencies/${e['id']}/acknowledge');
                            (context as Element).markNeedsBuild();
                          },
                          child: Text(l10n.acknowledge),
                        )
                      : const Icon(Icons.check, color: Colors.green),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
