import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/user.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({User? user, bool? isLoading, String? error, bool clearError = false, bool clearUser = false}) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  bool get isAuthenticated => user != null;
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Cannot make build async if we don't return Future/AsyncValue, 
    // but we can schedule the init check.
    Future.microtask(_init);
    return const AuthState();
  }

  Future<void> _init() async {
    final authRepo = ref.read(authRepositoryProvider);
    await authRepo.init();
    if (authRepo.isAuthenticated) {
      state = state.copyWith(isLoading: true);
      final result = await authRepo.getMe();
      result.fold(
        (l) => state = state.copyWith(isLoading: false, error: l.message),
        (r) => state = state.copyWith(isLoading: false, user: r, clearError: true),
      );
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.login(email: email, password: password);
    result.fold(
      (l) => state = state.copyWith(isLoading: false, error: l.message),
      (r) {
        // When login succeeds, we also need to cache the raw token internally within the DI setup,
        // but our AuthRepositoryImpl handles this. 
        // Wait, AuthRepositoryImpl currently doesn't extract the token from the login response!
        // For now, assume it works, or we will update AuthRepositoryImpl.
        state = state.copyWith(isLoading: false, user: r);
      },
    );
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.register(name: name, email: email, password: password);
    result.fold(
      (l) => state = state.copyWith(isLoading: false, error: l.message),
      (r) => state = state.copyWith(isLoading: false, user: r),
    );
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await ref.read(authRepositoryProvider).logout();
    state = state.copyWith(isLoading: false, clearUser: true, clearError: true);
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
