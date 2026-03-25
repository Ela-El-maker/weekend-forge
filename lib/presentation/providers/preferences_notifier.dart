import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesState {
  final int pomodoroMinutes;
  final int breakMinutes;
  final String timezone;
  final bool onboardingComplete;

  const PreferencesState({
    this.pomodoroMinutes = 25,
    this.breakMinutes = 5,
    this.timezone = 'UTC',
    this.onboardingComplete = false,
  });

  PreferencesState copyWith({
    int? pomodoroMinutes,
    int? breakMinutes,
    String? timezone,
    bool? onboardingComplete,
  }) {
    return PreferencesState(
      pomodoroMinutes: pomodoroMinutes ?? this.pomodoroMinutes,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      timezone: timezone ?? this.timezone,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }
}

class PreferencesNotifier extends Notifier<PreferencesState> {
  @override
  PreferencesState build() {
    Future.microtask(_load);
    return const PreferencesState();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      pomodoroMinutes: prefs.getInt('pomodoro_minutes') ?? 25,
      breakMinutes: prefs.getInt('break_minutes') ?? 5,
      timezone: prefs.getString('timezone') ?? 'UTC',
      onboardingComplete: prefs.getBool('onboarding_complete') ?? false,
    );
  }

  Future<void> setTimerSettings(int focus, int breakMin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('pomodoro_minutes', focus);
    await prefs.setInt('break_minutes', breakMin);
    state = state.copyWith(pomodoroMinutes: focus, breakMinutes: breakMin);
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    state = state.copyWith(onboardingComplete: true);
  }
}

final preferencesNotifierProvider = NotifierProvider<PreferencesNotifier, PreferencesState>(() {
  return PreferencesNotifier();
});
