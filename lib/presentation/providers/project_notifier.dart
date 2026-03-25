import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/project.dart';
import 'auth_notifier.dart';

class ProjectState {
  final List<Project> projects;
  final Project? activeProject;
  final bool isLoading;
  final String? error;

  const ProjectState({
    this.projects = const [],
    this.activeProject,
    this.isLoading = false,
    this.error,
  });

  ProjectState copyWith({
    List<Project>? projects,
    Project? activeProject,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ProjectState(
      projects: projects ?? this.projects,
      activeProject: activeProject ?? this.activeProject,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ProjectNotifier extends Notifier<ProjectState> {
  static const _activeProjectIdKey = 'active_project_id';

  @override
  ProjectState build() {
    // Only load if authenticated
    final authState = ref.watch(authNotifierProvider);
    if (authState.isAuthenticated && !state.isLoading && state.projects.isEmpty) {
      Future.microtask(loadProjects);
    }
    return const ProjectState();
  }

  Future<void> loadProjects() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final repo = ref.read(projectRepositoryProvider);
    final result = await repo.getProjects();
    result.fold(
      (l) => state = state.copyWith(isLoading: false, error: l.message),
      (r) async {
        final prefs = await SharedPreferences.getInstance();
        final savedActiveId = prefs.getString(_activeProjectIdKey);
        
        Project? active;
        if (r.isNotEmpty) {
          try {
            active = r.firstWhere((p) => p.id == savedActiveId);
          } catch (_) {
            active = r.first;
            await prefs.setString(_activeProjectIdKey, active.id);
          }
        }
        state = state.copyWith(isLoading: false, projects: r, activeProject: active);
      },
    );
  }

  Future<void> setActiveProject(String projectId) async {
    try {
      final active = state.projects.firstWhere((p) => p.id == projectId);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_activeProjectIdKey, active.id);
      state = state.copyWith(activeProject: active);
    } catch (_) {
      // ignore
    }
  }

  Future<void> createProject({
    required String title,
    required String description,
    String? domain,
    int? tier,
    String? mode,
    int? researchDays,
    Map<String, dynamic>? baseline,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final repo = ref.read(projectRepositoryProvider);
    final result = await repo.createProject(
      title: title,
      description: description,
      domain: domain,
      tier: tier,
      mode: mode,
      researchDays: researchDays,
      baseline: baseline,
    );
    result.fold(
      (l) => state = state.copyWith(isLoading: false, error: l.message),
      (r) {
        final newProjects = List<Project>.from(state.projects)..insert(0, r);
        state = state.copyWith(
          isLoading: false,
          projects: newProjects,
          activeProject: r, 
        );
        setActiveProject(r.id);
      },
    );
  }
}

final projectNotifierProvider = NotifierProvider<ProjectNotifier, ProjectState>(() {
  return ProjectNotifier();
});
