import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/page_transitions.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/auth/screens/onboarding_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/dashboard/screens/add_vitals_screen.dart';
import '../features/dashboard/screens/vitals_history_screen.dart';
import '../features/medications/screens/medications_screen.dart';
import '../features/medications/screens/add_medication_screen.dart';
import '../features/appointments/screens/appointments_screen.dart';
import '../features/appointments/screens/add_appointment_screen.dart';
import '../features/emergency/screens/emergency_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/screens/settings_screen.dart';
import '../features/auth/providers/auth_provider.dart';
import 'shell_screen.dart';

/// Route paths
class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/';
  static const String addVitals = '/add-vitals';
  static const String vitalsHistory = '/vitals-history';
  static const String medications = '/medications';
  static const String addMedication = '/medications/add';
  static const String appointments = '/appointments';
  static const String addAppointment = '/appointments/add';
  static const String emergency = '/emergency';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String settings = '/settings';
}

/// Navigation keys
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Router provider
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull != null;
      final isOnAuthPage = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.signup ||
          state.matchedLocation == AppRoutes.onboarding ||
          state.matchedLocation == AppRoutes.forgotPassword;

      // If not authenticated and not on auth page, redirect to onboarding
      if (!isAuthenticated && !isOnAuthPage) {
        return AppRoutes.onboarding;
      }

      // If authenticated and on auth page, redirect to dashboard
      if (isAuthenticated && isOnAuthPage) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: [
      // Auth routes with fade transitions
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => PageTransitions.fade(
          child: const OnboardingScreen(),
          state: state,
          duration: const Duration(milliseconds: 400),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => PageTransitions.sharedAxis(
          child: const LoginScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (context, state) => PageTransitions.slideRight(
          child: const SignupScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) => PageTransitions.slideUp(
          child: const ForgotPasswordScreen(),
          state: state,
        ),
      ),

      // Main app routes with shell (bottom navigation)
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) => PageTransitions.fade(
              child: const DashboardScreen(),
              state: state,
              duration: const Duration(milliseconds: 200),
            ),
            routes: [
              GoRoute(
                path: 'add-vitals',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => PageTransitions.slideUp(
                  child: const AddVitalsScreen(),
                  state: state,
                ),
              ),
              GoRoute(
                path: 'vitals-history',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => PageTransitions.slideRight(
                  child: const VitalsHistoryScreen(),
                  state: state,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.medications,
            pageBuilder: (context, state) => PageTransitions.fade(
              child: const MedicationsScreen(),
              state: state,
              duration: const Duration(milliseconds: 200),
            ),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => PageTransitions.slideUp(
                  child: const AddMedicationScreen(),
                  state: state,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.appointments,
            pageBuilder: (context, state) => PageTransitions.fade(
              child: const AppointmentsScreen(),
              state: state,
              duration: const Duration(milliseconds: 200),
            ),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => PageTransitions.slideUp(
                  child: const AddAppointmentScreen(),
                  state: state,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.emergency,
            pageBuilder: (context, state) => PageTransitions.fade(
              child: const EmergencyScreen(),
              state: state,
              duration: const Duration(milliseconds: 200),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => PageTransitions.fade(
              child: const ProfileScreen(),
              state: state,
              duration: const Duration(milliseconds: 200),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => PageTransitions.slideUp(
                  child: const EditProfileScreen(),
                  state: state,
                ),
              ),
            ],
          ),
        ],
      ),

      // Settings (outside shell) with slide transition
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => PageTransitions.slideRight(
          child: const SettingsScreen(),
          state: state,
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF5F5), Colors.white],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 64,
                  color: Colors.red.shade400,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Page Not Found',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                state.uri.toString(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    ),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.dashboard),
                icon: const Icon(Icons.home_rounded),
                label: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});
