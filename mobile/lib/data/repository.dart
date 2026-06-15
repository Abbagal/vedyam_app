import '../core/api_client.dart';
import '../models/models.dart';

/// All backend calls live here, returning typed models.
class Repository {
  Repository(this._api);
  final ApiClient _api;

  // ---- Auth ----
  Future<void> register(String email, String name, String password, int? age) async {
    final r = await _api.dio.post('/auth/register', data: {
      'email': email,
      'name': name,
      'password': password,
      'age': age,
    });
    await _api.saveTokens(r.data['access_token'], r.data['refresh_token']);
  }

  Future<void> login(String email, String password) async {
    final r = await _api.dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    await _api.saveTokens(r.data['access_token'], r.data['refresh_token']);
  }

  Future<void> logout() => _api.clear();

  Future<UserModel> me() async {
    final r = await _api.dio.get('/auth/me');
    return UserModel.fromJson(r.data);
  }

  // ---- Content ----
  Future<List<StreamModel>> streams() async {
    final r = await _api.dio.get('/content/streams');
    return (r.data as List).map((e) => StreamModel.fromJson(e)).toList();
  }

  Future<List<CourseModel>> courses(int streamId) async {
    final r = await _api.dio.get('/content/streams/$streamId/courses');
    return (r.data as List).map((e) => CourseModel.fromJson(e)).toList();
  }

  Future<List<LessonModel>> lessons(int courseId) async {
    final r = await _api.dio.get('/content/courses/$courseId/lessons');
    return (r.data as List).map((e) => LessonModel.fromJson(e)).toList();
  }

  Future<LessonModel> lesson(int lessonId) async {
    final r = await _api.dio.get('/content/lessons/$lessonId');
    return LessonModel.fromJson(r.data);
  }

  // ---- Progress ----
  Future<Map<String, dynamic>> completeLesson(int lessonId) async {
    final r = await _api.dio.post('/progress/lessons/$lessonId/complete');
    return Map<String, dynamic>.from(r.data);
  }

  // ---- Quiz ----
  Future<List<QuestionModel>> quiz(int courseId, int blockIndex) async {
    final r = await _api.dio.get('/quiz/courses/$courseId/blocks/$blockIndex');
    return (r.data['questions'] as List)
        .map((e) => QuestionModel.fromJson(e))
        .toList();
  }

  Future<QuizResult> submitQuiz(
      int courseId, int blockIndex, Map<int, int> answers) async {
    final r = await _api.dio.post('/quiz/submit', data: {
      'course_id': courseId,
      'block_index': blockIndex,
      'answers': answers.entries
          .map((e) => {'question_id': e.key, 'selected_index': e.value})
          .toList(),
    });
    return QuizResult.fromJson(r.data);
  }

  // ---- Chat ----
  Future<ChatReply> chat(String message,
      {List<Map<String, String>> history = const [],
      Map<String, dynamic>? context}) async {
    final r = await _api.dio.post('/chat', data: {
      'message': message,
      'history': history,
      'context': context,
    });
    return ChatReply.fromJson(r.data);
  }

  // ---- Sadhana ----
  Future<List<SadhanaActivityModel>> sadhana() async {
    final r = await _api.dio.get('/sadhana/activities');
    return (r.data as List)
        .map((e) => SadhanaActivityModel.fromJson(e))
        .toList();
  }

  Future<void> completeSadhana(int activityId) =>
      _api.dio.post('/sadhana/complete', data: {'activity_id': activityId});

  Future<List<LeaderEntry>> leaderboard() async {
    final r = await _api.dio.get('/sadhana/leaderboard');
    return (r.data as List).map((e) => LeaderEntry.fromJson(e)).toList();
  }
}
