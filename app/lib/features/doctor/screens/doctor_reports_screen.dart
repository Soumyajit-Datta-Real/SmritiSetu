import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/providers/providers.dart';
import 'doctor_patients_screen.dart';

class DoctorReportsScreen extends ConsumerStatefulWidget {
  const DoctorReportsScreen({super.key});

  @override
  ConsumerState<DoctorReportsScreen> createState() =>
      _DoctorReportsScreenState();
}

class _DoctorReportsScreenState extends ConsumerState<DoctorReportsScreen> {
  String? _selectedPatientId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final patients = ref.watch(patientsListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reports)),
      body: patients.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.noDataAvailable)),
        data: (list) {
          if (list.isEmpty) return Center(child: Text(l10n.noDataAvailable));
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedPatientId,
                  decoration: InputDecoration(labelText: l10n.patients),
                  items: list.map((p) {
                    final m = p as Map<String, dynamic>;
                    return DropdownMenuItem(
                      value: m['id'] as String,
                      child: Text(m['name'] as String),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedPatientId = v),
                ),
              ),
              if (_selectedPatientId != null)
                Expanded(child: _ReportView(patientId: _selectedPatientId!)),
            ],
          );
        },
      ),
    );
  }
}

class _ReportView extends ConsumerWidget {
  final String patientId;
  const _ReportView({required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: ref.read(apiClientProvider).get('/dashboard/reports/$patientId'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || snapshot.data == null) {
          return Center(child: Text(l10n.noDataAvailable));
        }
        final reports =
            (snapshot.data!['reports'] as Map<String, dynamic>?) ?? {};
        final dims = {
          'memory': l10n.memory,
          'attention': l10n.attention,
          'reaction': l10n.reaction,
          'pattern': l10n.pattern,
          'visual': l10n.visual,
          'language': l10n.language_dim,
          'executive': l10n.executive,
        };
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...dims.entries.map((e) {
              final report = reports[e.key] as Map<String, dynamic>?;
              final status = report?['status'] as String?;
              final weeks = report?['weeks'] as List? ?? [];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.value,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (status != 'available' || weeks.isEmpty)
                        Text(l10n.insufficientData)
                      else
                        ...weeks.map(
                          (w) => Text(
                            '${l10n.weekLabel((w['week'] as num).toInt())}: ${w['score']}',
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
            Card(
              child: ListTile(
                title: Text(l10n.activityAdherence),
                subtitle: Text(
                  (reports['activity_adherence'] as Map?)?['status'] ==
                          'available'
                      ? '${(reports['activity_adherence'] as Map)['rate']}%'
                      : l10n.insufficientData,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
