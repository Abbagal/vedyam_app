import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/api_client.dart';
import 'data/repository.dart';
import 'models/models.dart';

/// ApiClient is created in main() and injected via override.
final apiClientProvider = Provider<ApiClient>((ref) {
  throw UnimplementedError('apiClientProvider must be overridden in main()');
});

final repositoryProvider = Provider<Repository>(
  (ref) => Repository(ref.watch(apiClientProvider)),
);

/// Auth state: holds the current user (null = logged out).
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  AuthNotifier(this._repo, this._api) : super(const AsyncValue.loading()) {
    _bootstrap();
  }

  final Repository _repo;
  final ApiClient _api;

  Future<void> _bootstrap() async {
    if (await _api.isLoggedIn) {
      await refreshUser();
    } else {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> refreshUser() async {
    try {
      final user = await _repo.me();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    await _repo.login(email, password);
    await refreshUser();
  }

  Future<void> register(
      String email, String name, String password, int? age) async {
    state = const AsyncValue.loading();
    await _repo.register(email, name, password, age);
    await refreshUser();
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AsyncValue.data(null);
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>(
  (ref) => AuthNotifier(ref.watch(repositoryProvider), ref.watch(apiClientProvider)),
);

// ---- Content providers ----
final streamsProvider = FutureProvider<List<StreamModel>>(
  (ref) => ref.watch(repositoryProvider).streams(),
);

final coursesProvider =
    FutureProvider.family<List<CourseModel>, int>((ref, streamId) {
  return ref.watch(repositoryProvider).courses(streamId);
});

final lessonsProvider =
    FutureProvider.family<List<LessonModel>, int>((ref, courseId) {
  return ref.watch(repositoryProvider).lessons(courseId);
});

final sadhanaProvider = FutureProvider<List<SadhanaActivityModel>>(
  (ref) => ref.watch(repositoryProvider).sadhana(),
);

final leaderboardProvider = FutureProvider<List<LeaderEntry>>(
  (ref) => ref.watch(repositoryProvider).leaderboard(),
);
