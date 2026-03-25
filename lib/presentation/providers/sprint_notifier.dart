import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/sprint.dart';
import 'project_notifier.dart';

class SprintState {
  final Sprint? activeSprint;
  final List<Sprint> projectSprints;
  final bool isLoading;
  final String? error;
  final bool contractLocked;

  const SprintState({
    this.activeSprint,
    this.projectSprints = const [],
    this.isLoading = false,
    this.error,
    this.contractLocked = false,
  });

  SprintState copyWith({
    Sprint? activeSprint,
    List<Sprint>? projectSprints,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool? contractLocked,
  }) {
    return SprintState(
      activeSprint: activeSprint ?? this.activeSprint,
      projectSprints: projectSprints ?? this.projectSprints,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      contractLocked: contractLocked ?? this.contractLocked,
    );
  }
}

class SprintNotifier extends Notifier<SprintState> {
  static const _activeSprintIdKey = 'active_sprint_id';
  static const _contractLockedKey = 'contract_locked';

  @override
  SprintState build() {
    Future.microtask(_init);
    return const SprintState();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final locked = prefs.getBool(_contractLockedKey) ?? false;
    state = state.copyWith(contractLocked: locked);
  }

  /// Automatically fetch sprints when the active project changes
  void refreshForProject(String? projectId) {
    if (projectId == null) return;
    Future.microtask(() => loadSprints(projectId));
  }

  Future<void> loadSprints(String projectId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final repo = ref.read(sprintRepositoryProvider);
    final result = await repo.getSprints(projectId);
    
    result.fold(
      (l) => state = state.copyWith(isLoading: false, error: l.message),
      (r) async {
        final prefs = await SharedPreferences.getInstance();
        final savedActiveId = prefs.getString(_activeSprintIdKey);
        Sprint? active;
        if (savedActiveId != null && r.any((s) => s.id == savedActiveId)) {
          active = r.firstWhere((s) => s.id == savedActiveId);
        }
        state = state.copyWith(isLoading: false, projectSprints: r, activeSprint: active);
      },
    );
  }

  Future<void> createSprint(String title, String goal) async {
    final projectState = ref.read(projectNotifierProvider);
    final activeProjectId = projectState.activeProject?.id;
    if (activeProjectId == null) {
      state = state.copyWith(error: 'No active project selected.');
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    final repo = ref.read(sprintRepositoryProvider);
    final result = await repo.createSprint(activeProjectId, title, goal);
    result.fold(
      (l) => state = state.copyWith(isLoading: false, error: l.message),
      (r) {
        final newSprints = List<Sprint>.from(state.projectSprints)..insert(0, r);
        state = state.copyWith(
          isLoading: false,
          projectSprints: newSprints,
          activeSprint: r,
          contractLocked: false,
        );
        _saveActiveSprintId(r.id);
        _saveContractLocked(false);
      },
    );
  }

  Future<void> updateSprintStatus(String status) async {
    if (state.activeSprint == null) return;
    
    final repo = ref.read(sprintRepositoryProvider);
    final result = await repo.updateSprintStatus(state.activeSprint!.id, status);
    result.fold(
      (l) => state = state.copyWith(error: l.message),
      (r) {
        // Find and replace in list
        final idx = state.projectSprints.indexWhere((s) => s.id == r.id);
        final newList = List<Sprint>.from(state.projectSprints);
        if (idx >= 0) newList[idx] = r;
        
        state = state.copyWith(activeSprint: r, projectSprints: newList);
      },
    );
  }

  Future<void> lockContract() async {
    if (state.activeSprint == null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    
    final repo = ref.read(sprintRepositoryProvider);
    final result = await repo.lockContract(state.activeSprint!.id);
    result.fold(
      (l) => state = state.copyWith(isLoading: false, error: l.message),
      (r) async {
        final idx = state.projectSprints.indexWhere((s) => s.id == r.id);
        final newList = List<Sprint>.from(state.projectSprints);
        if (idx >= 0) newList[idx] = r;

        await _saveContractLocked(true);
        state = state.copyWith(
          isLoading: false, 
          activeSprint: r, 
          projectSprints: newList,
          contractLocked: true,
        );
      },
    );
  }
  
  Future<void> setActiveSprint(Sprint sprint) async {
    await _saveActiveSprintId(sprint.id);
    state = state.copyWith(activeSprint: sprint);
  }

  Future<void> _saveActiveSprintId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeSprintIdKey, id);
  }

  Future<void> _saveContractLocked(bool locked) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_contractLockedKey, locked);
  }
}

final sprintNotifierProvider = NotifierProvider<SprintNotifier, SprintState>(() {
  return SprintNotifier();
});
