import 'package:flutter/material.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/vault_screen/vault_screen.dart';
import '../presentation/friday_review_screen/friday_review_screen.dart';
import '../presentation/sprint_dashboard_screen/sprint_dashboard_screen.dart';
import '../presentation/scope_negotiation_screen/scope_negotiation_screen.dart';
import '../presentation/reflection_screen/reflection_screen.dart';
import '../presentation/onboarding_screen/onboarding_screen.dart';
import '../presentation/auth_screen/auth_screen.dart';
import '../presentation/capture_screen/capture_screen.dart';
import '../presentation/judgement_day_screen/judgement_day_screen.dart';
import '../presentation/sprint_lock_screen/sprint_lock_screen.dart';
import '../presentation/break_mode_screen/break_mode_screen.dart';
import '../presentation/history_screen/history_screen.dart';
import '../presentation/profile_screen/profile_screen.dart';
import '../presentation/decision_log_screen/decision_log_screen.dart';
import '../presentation/project_creation_screen/project_creation_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String homeScreen = '/home-screen';
  static const String vaultScreen = '/vault-screen';
  static const String fridayReviewScreen = '/friday-review-screen';
  static const String sprintDashboardScreen = '/sprint-dashboard-screen';
  static const String scopeNegotiationScreen = '/scope-negotiation-screen';
  static const String reflectionScreen = '/reflection-screen';
  static const String onboardingScreen = '/onboarding-screen';
  static const String authScreen = '/auth-screen';
  static const String captureScreen = '/capture-screen';
  static const String judgementDayScreen = '/judgement-day-screen';
  static const String sprintLockScreen = '/sprint-lock-screen';
  static const String breakModeScreen = '/break-mode-screen';
  static const String historyScreen = '/history-screen';
  static const String profileScreen = '/profile-screen';
  static const String decisionLogScreen = '/decision-log-screen';
  static const String projectCreationScreen = '/project-creation-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const HomeScreen(),
    homeScreen: (context) => const HomeScreen(),
    vaultScreen: (context) => const VaultScreen(),
    fridayReviewScreen: (context) => const FridayReviewScreen(),
    sprintDashboardScreen: (context) => const SprintDashboardScreen(),
    scopeNegotiationScreen: (context) => const ScopeNegotiationScreen(),
    reflectionScreen: (context) => const ReflectionScreen(),
    onboardingScreen: (context) => const OnboardingScreen(),
    authScreen: (context) => const AuthScreen(),
    captureScreen: (context) => const CaptureScreen(),
    judgementDayScreen: (context) => const JudgementDayScreen(),
    sprintLockScreen: (context) => const SprintLockScreen(),
    breakModeScreen: (context) => const BreakModeScreen(),
    historyScreen: (context) => const HistoryScreen(),
    profileScreen: (context) => const ProfileScreen(),
    decisionLogScreen: (context) => const DecisionLogScreen(),
    projectCreationScreen: (context) => const ProjectCreationScreen(),
  };
}
