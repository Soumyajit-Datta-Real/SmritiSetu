import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/breakpoints.dart';
import '../../core/providers/providers.dart';
import '../../data/local/local_database.dart';
import '../../data/notifications/notification_service.dart';
import '../../domain/models/models.dart';
import '../games/game_registry.dart';
import '../shared/widgets/sync_status_banner.dart';

class PatientShell extends ConsumerWidget {
  final Widget child;
  const PatientShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final location = GoRouterState.of(context).uri.path;
    int index = 0;
    if (location.startsWith('/patient/messages')) index = 1;
    if (location.startsWith('/patient/settings')) index = 2;
    final width = MediaQuery.sizeOf(context).width;
    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home),
        label: l10n.dashboard,
      ),
      NavigationDestination(
        icon: const Icon(Icons.message_outlined),
        selectedIcon: const Icon(Icons.message),
        label: l10n.messages,
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings),
        label: l10n.settings,
      ),
    ];
    final routes = ['/patient', '/patient/messages', '/patient/settings'];

    if (Breakpoints.isDesktop(width)) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: width > 1200,
              selectedIndex: index,
              onDestinationSelected: (i) => context.go(routes[i]),
              destinations: destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: d.icon,
                      selectedIcon: d.selectedIcon,
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  const SyncStatusBanner(),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          const SyncStatusBanner(),
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go('/patient');
            case 1:
              context.go('/patient/messages');
            case 2:
              context.go('/patient/settings');
          }
        },
        destinations: destinations,
      ),
    );
  }
}

class PatientDashboardScreen extends ConsumerStatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  ConsumerState<PatientDashboardScreen> createState() =>
      _PatientDashboardScreenState();
}

class _PatientDashboardScreenState
    extends ConsumerState<PatientDashboardScreen> {
  List<Map<String, dynamic>> _medications = [];
  List<Map<String, dynamic>> _assignments = [];
  List<Map<String, dynamic>> _medLogs = [];
  List<Map<String, dynamic>> _gameResults = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = await LocalDatabase.instance;
    final meds = await db.query('medications', where: 'is_active = 1');
    final assignments = await db.query(
      'game_assignments',
      where: 'is_active = 1',
    );
    final logs = await db.query('medication_logs');
    final results = await db.query('game_results');
    if (!mounted) return;
    setState(() {
      _medications = meds;
      _assignments = assignments;
      _medLogs = logs;
      _gameResults = results;
      _loading = false;
    });
    final settings = ref.read(settingsProvider);
    if (settings.medicineReminders) {
      try {
        for (var i = 0; i < meds.length; i++) {
          final time = (meds[i]['time_of_day'] as String?) ?? '08:00';
          final parts = time.split(':');
          final hour = int.tryParse(parts.first) ?? 8;
          final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
          await NotificationService.scheduleMedicineReminder(
            id: i + 1,
            title: meds[i]['name'] as String? ?? '',
            body: meds[i]['dosage'] as String? ?? '',
            time: TimeOfDayLike(hour, minute),
          );
        }
      } catch (_) {}
    }
    _refreshFromNetwork();
  }

  Future<void> _refreshFromNetwork() async {
    try {
      final sync = ref.read(syncEngineProvider);
      if (await sync.isOnline()) {
        await sync.synchronize();
        final api = ref.read(apiClientProvider);
        final meds = await api.get('/medications');
        final games = await api.get('/games/assignments');
        final db = await LocalDatabase.instance;
        for (final m in (meds['medications'] as List? ?? [])) {
          final map = m as Map<String, dynamic>;
          await db.insert('medications', {
            'id': map['id'],
            'patient_id': map['patient_id'],
            'name': map['name'],
            'dosage': map['dosage'],
            'time_of_day': map['time_of_day'],
            'frequency': map['frequency'],
            'start_date': map['start_date'],
            'end_date': map['end_date'],
            'is_active': map['is_active'] ?? 1,
          });
        }
        for (final a in (games['assignments'] as List? ?? [])) {
          final map = a as Map<String, dynamic>;
          await db.insert('game_assignments', {
            'id': map['id'],
            'patient_id': map['patient_id'],
            'game_id': map['game_id'],
            'name_key': map['name_key'] ?? map['game_id'],
            'category': map['category'] ?? 'memory',
            'difficulty': map['difficulty'] ?? 1,
            'is_active': map['is_active'] ?? 1,
          });
        }
        await _load();
      }
    } catch (_) {}
  }

  String _greeting(AppLocalizations l10n, String name) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.goodMorning(name);
    if (hour < 17) return l10n.goodAfternoon(name);
    return l10n.goodEvening(name);
  }

  ScheduleItemStatus _medStatus(Map<String, dynamic> med) {
    final today = DateTime.now().toIso8601String().split('T').first;
    final logs = _medLogs.where(
      (l) =>
          l['medication_id'] == med['id'] &&
          (l['scheduled_time'] as String).startsWith(today),
    );
    if (logs.any((l) => l['status'] == 'taken')) {
      return ScheduleItemStatus.completed;
    }
    if (logs.any((l) => l['status'] == 'skipped' || l['status'] == 'missed')) {
      return ScheduleItemStatus.missed;
    }
    return ScheduleItemStatus.upcoming;
  }

  ScheduleItemStatus _gameStatus(Map<String, dynamic> assignment) {
    final today = DateTime.now().toIso8601String().split('T').first;
    final done = _gameResults.any(
      (r) =>
          r['game_id'] == assignment['game_id'] &&
          (r['timestamp'] as String).startsWith(today),
    );
    return done ? ScheduleItemStatus.completed : ScheduleItemStatus.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    if (_loading) return const Center(child: CircularProgressIndicator());

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            _greeting(l10n, session?.name ?? ''),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                minimumSize: const Size(160, 56),
              ),
              onPressed: () => context.push('/patient/sos'),
              icon: const Icon(Icons.emergency),
              label: Text(l10n.sosButton, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.todaySchedule,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          ..._medications.map(
            (m) => _ScheduleCard(
              emoji: '💊',
              title: '${l10n.medicine}: ${m['name']}',
              subtitle: '${m['dosage']} · ${m['time_of_day']}',
              status: _medStatus(m),
              l10n: l10n,
              onTap: () => _logMed(m),
            ),
          ),
          ..._assignments.map(
            (a) => _ScheduleCard(
              emoji: _emojiFor(a['category'] as String?),
              title: localizedGameName(l10n, a['game_id'] as String),
              subtitle: a['category'] as String? ?? '',
              status: _gameStatus(a),
              l10n: l10n,
              onTap: () => context.push(
                '/patient/game/${a['game_id']}?assignment=${a['id']}&difficulty=${a['difficulty']}',
              ),
            ),
          ),
          if (_medications.isEmpty && _assignments.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(l10n.noDataAvailable),
            ),
        ],
      ),
    );
  }

  String _emojiFor(String? cat) {
    switch (cat) {
      case 'memory':
        return '🧠';
      case 'attention':
        return '🎯';
      case 'visual':
        return '👁';
      case 'reaction':
        return '⚡';
      case 'pattern':
        return '🔷';
      case 'language':
        return '🗣';
      case 'executive':
        return '📋';
      default:
        return '🎮';
    }
  }

  Future<void> _logMed(Map<String, dynamic> med) async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(med['name'] as String),
        content: Text(med['dosage'] as String),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'skipped'),
            child: Text(l10n.medicineSkipped),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, 'taken'),
            child: Text(l10n.medicineTaken),
          ),
        ],
      ),
    );
    if (choice == null) return;
    final session = ref.read(sessionProvider);
    await ref
        .read(syncEngineProvider)
        .logMedication(
          medicationId: med['id'] as String,
          patientId: session!.userId,
          status: choice,
          scheduledTime: DateTime.now().toIso8601String(),
        );
    await _load();
  }
}

class _ScheduleCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final ScheduleItemStatus status;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const _ScheduleCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.l10n,
    required this.onTap,
  });

  String _statusLabel() {
    switch (status) {
      case ScheduleItemStatus.upcoming:
        return l10n.statusUpcoming;
      case ScheduleItemStatus.completed:
        return l10n.statusCompleted;
      case ScheduleItemStatus.missed:
        return l10n.statusMissed;
      case ScheduleItemStatus.inProgress:
        return l10n.statusInProgress;
    }
  }

  Color _statusColor() {
    switch (status) {
      case ScheduleItemStatus.upcoming:
        return Colors.blue.shade50;
      case ScheduleItemStatus.completed:
        return Colors.green.shade50;
      case ScheduleItemStatus.missed:
        return Colors.red.shade50;
      case ScheduleItemStatus.inProgress:
        return Colors.orange.shade50;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _statusColor(),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    Text(subtitle),
                    Text(
                      _statusLabel(),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends ConsumerState<SosScreen> {
  bool _sent = false;
  bool _offline = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.emergency)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_sent) ...[
              const Icon(Icons.emergency, size: 80, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                l10n.emergencyConfirmTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(l10n.emergencyConfirmMessage, textAlign: TextAlign.center),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () async {
                  final session = ref.read(sessionProvider);
                  final sync = ref.read(syncEngineProvider);
                  await sync.triggerEmergency(session!.userId);
                  final online = await sync.isOnline();
                  setState(() {
                    _sent = true;
                    _offline = !online;
                  });
                },
                child: Text(l10n.emergencyConfirm),
              ),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(l10n.emergencyCancel),
              ),
              if (ref.read(sessionProvider)?.doctorPhone != null)
                TextButton(
                  onPressed: () async {
                    final phone = ref.read(sessionProvider)?.doctorPhone;
                    if (phone == null || phone.isEmpty) return;
                    final uri = Uri(scheme: 'tel', path: phone);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                  child: Text(l10n.callCaretaker),
                ),
            ] else
              Text(
                _offline ? l10n.emergencySavedOffline : l10n.emergencySent,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
          ],
        ),
      ),
    );
  }
}

class PatientMessagesScreen extends ConsumerStatefulWidget {
  const PatientMessagesScreen({super.key});

  @override
  ConsumerState<PatientMessagesScreen> createState() =>
      _PatientMessagesScreenState();
}

class _PatientMessagesScreenState extends ConsumerState<PatientMessagesScreen> {
  final _controller = TextEditingController();
  List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final db = await LocalDatabase.instance;
    final rows = await db.query('messages', orderBy: 'created_at ASC');
    if (!mounted) return;
    setState(() => _messages = rows);
    try {
      final api = ref.read(apiClientProvider);
      final data = await api.get('/messages');
      for (final m in (data['messages'] as List? ?? [])) {
        final map = m as Map<String, dynamic>;
        await db.insert('messages', {
          'id': map['id'],
          'patient_id': map['patient_id'],
          'sender_role': map['sender_role'],
          'sender_id': map['sender_id'],
          'content': map['content'],
          'message_type': map['message_type'] ?? 'message',
          'is_read': map['is_read'] ?? 0,
          'created_at': map['created_at'],
          'sync_status': 'synced',
        });
      }
      final refreshed = await db.query('messages', orderBy: 'created_at ASC');
      if (mounted) setState(() => _messages = refreshed);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.messages)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final mine = m['sender_role'] == 'patient';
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
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(hintText: l10n.typeMessage),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () async {
                    if (_controller.text.trim().isEmpty) return;
                    final session = ref.read(sessionProvider)!;
                    final id = const Uuid().v4();
                    final now = DateTime.now().toIso8601String();
                    final db = await LocalDatabase.instance;
                    await db.insert('messages', {
                      'id': id,
                      'patient_id': session.userId,
                      'sender_role': 'patient',
                      'sender_id': session.userId,
                      'content': _controller.text.trim(),
                      'message_type': 'message',
                      'is_read': 0,
                      'created_at': now,
                      'sync_status': 'pending',
                    });
                    await ref.read(syncEngineProvider).enqueue('message', {
                      'id': id,
                      'patient_id': session.userId,
                      'sender_role': 'patient',
                      'sender_id': session.userId,
                      'content': _controller.text.trim(),
                      'created_at': now,
                    });
                    _controller.clear();
                    await ref.read(syncEngineProvider).synchronize();
                    await _load();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
