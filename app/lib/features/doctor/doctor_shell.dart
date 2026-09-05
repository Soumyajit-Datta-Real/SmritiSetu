import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/breakpoints.dart';
import '../../core/providers/providers.dart';
import '../shared/widgets/sync_status_banner.dart';

final doctorDashboardProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final api = ref.read(apiClientProvider);
  return api.get('/dashboard');
});

class DoctorShell extends ConsumerStatefulWidget {
  final Widget child;
  const DoctorShell({super.key, required this.child});

  @override
  ConsumerState<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends ConsumerState<DoctorShell> {
  int _selectedIndex = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _routes = [
    '/doctor',
    '/doctor/patients',
    '/doctor/reports',
    '/doctor/activities',
    '/doctor/medications',
    '/doctor/messages',
    '/doctor/emergencies',
    '/doctor/settings',
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = Breakpoints.isDesktop(width);
    final location = GoRouterState.of(context).uri.path;
    _selectedIndex = 0;
    for (var i = _routes.length - 1; i >= 0; i--) {
      final r = _routes[i];
      if (location == r || location.startsWith('$r/')) {
        _selectedIndex = i;
        break;
      }
    }

    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard),
        label: l10n.dashboard,
      ),
      NavigationDestination(
        icon: const Icon(Icons.people_outline),
        selectedIcon: const Icon(Icons.people),
        label: l10n.patients,
      ),
      NavigationDestination(
        icon: const Icon(Icons.analytics_outlined),
        selectedIcon: const Icon(Icons.analytics),
        label: l10n.reports,
      ),
      NavigationDestination(
        icon: const Icon(Icons.games_outlined),
        selectedIcon: const Icon(Icons.games),
        label: l10n.activities,
      ),
      NavigationDestination(
        icon: const Icon(Icons.medication_outlined),
        selectedIcon: const Icon(Icons.medication),
        label: l10n.medications,
      ),
      NavigationDestination(
        icon: const Icon(Icons.message_outlined),
        selectedIcon: const Icon(Icons.message),
        label: l10n.messages,
      ),
      NavigationDestination(
        icon: const Icon(Icons.emergency_outlined),
        selectedIcon: const Icon(Icons.emergency),
        label: l10n.emergencies,
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings),
        label: l10n.settings,
      ),
    ];

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: width > 1200,
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => context.go(_routes[i]),
              labelType: width > 1200
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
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
                  Expanded(child: widget.child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      body: Column(
        children: [
          const SyncStatusBanner(),
          Expanded(child: widget.child),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex > 4 ? 4 : _selectedIndex,
        onDestinationSelected: (i) {
          if (i == 4) {
            _scaffoldKey.currentState?.openDrawer();
            return;
          }
          context.go(_routes[i]);
        },
        destinations: [
          ...destinations.take(4),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz),
            selectedIcon: const Icon(Icons.more_horiz),
            label: l10n.more,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Text(
                l10n.appTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            for (var i = 4; i < destinations.length; i++)
              ListTile(
                leading: destinations[i].icon,
                title: Text(destinations[i].label),
                onTap: () {
                  Navigator.pop(context);
                  context.go(_routes[i]);
                },
              ),
          ],
        ),
      ),
    );
  }
}
