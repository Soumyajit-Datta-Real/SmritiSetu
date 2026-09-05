import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/providers.dart';
import '../../domain/models/models.dart';
import '../../features/auth/screens/auth_screens.dart';
import '../../features/doctor/doctor_shell.dart';
import '../../features/doctor/screens/doctor_dashboard_screen.dart';
import '../../features/doctor/screens/doctor_patients_screen.dart';
import '../../features/doctor/screens/doctor_reports_screen.dart';
import '../../features/doctor/screens/doctor_activities_screen.dart';
import '../../features/patient/patient_screens.dart';
import '../../features/games/screens/game_play_screen.dart';
import '../../features/shared/settings/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final loc = state.uri.path;
      if (session == null) {
        if (loc == '/' ||
            loc.startsWith('/doctor/login') ||
            loc.startsWith('/patient/pair')) {
          return null;
        }
        if (loc.startsWith('/doctor') || loc.startsWith('/patient')) return '/';
        return null;
      }
      if (loc == '/' ||
          loc.startsWith('/doctor/login') ||
          loc.startsWith('/patient/pair')) {
        return session.role == UserRole.doctor ? '/doctor' : '/patient';
      }
      if (session.role == UserRole.doctor && loc.startsWith('/patient')) {
        return '/doctor';
      }
      if (session.role == UserRole.patient && loc.startsWith('/doctor')) {
        return '/patient';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/doctor/login',
        builder: (_, _) => const DoctorLoginScreen(),
      ),
      GoRoute(
        path: '/patient/pair',
        builder: (_, _) => const PatientPairScreen(),
      ),
      ShellRoute(
        builder: (_, _, child) => DoctorShell(child: child),
        routes: [
          GoRoute(
            path: '/doctor',
            builder: (_, _) => const DoctorDashboardScreen(),
          ),
          GoRoute(
            path: '/doctor/patients',
            builder: (_, _) => const DoctorPatientsScreen(),
          ),
          GoRoute(
            path: '/doctor/reports',
            builder: (_, _) => const DoctorReportsScreen(),
          ),
          GoRoute(
            path: '/doctor/activities',
            builder: (_, _) => const DoctorActivitiesScreen(),
          ),
          GoRoute(
            path: '/doctor/medications',
            builder: (_, _) => const DoctorMedicationsScreen(),
          ),
          GoRoute(
            path: '/doctor/messages',
            builder: (_, _) => const DoctorMessagesScreen(),
          ),
          GoRoute(
            path: '/doctor/emergencies',
            builder: (_, _) => const DoctorEmergenciesScreen(),
          ),
          GoRoute(
            path: '/doctor/settings',
            builder: (_, _) => const SettingsScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, _, child) => PatientShell(child: child),
        routes: [
          GoRoute(
            path: '/patient',
            builder: (_, _) => const PatientDashboardScreen(),
          ),
          GoRoute(
            path: '/patient/messages',
            builder: (_, _) => const PatientMessagesScreen(),
          ),
          GoRoute(
            path: '/patient/settings',
            builder: (_, _) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(path: '/patient/sos', builder: (_, _) => const SosScreen()),
      GoRoute(
        path: '/patient/game/:gameId',
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return GamePlayScreen(
            gameId: state.pathParameters['gameId']!,
            assignmentId: q['assignment'],
            difficulty: int.tryParse(q['difficulty'] ?? '1') ?? 1,
          );
        },
      ),
    ],
  );
});
