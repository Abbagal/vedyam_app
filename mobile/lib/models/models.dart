import 'package:flutter/material.dart';

class UserModel {
  final int id;
  final String email;
  final String name;
  final int? age;
  final int xp;
  final int streakCount;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.age,
    required this.xp,
    required this.streakCount,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'],
        email: j['email'],
        name: j['name'],
        age: j['age'],
        xp: j['xp'] ?? 0,
        streakCount: j['streak_count'] ?? 0,
      );
}

class StreamModel {
  final int id;
  final String slug;
  final String title;
  final String description;
  final String icon;
  final String color;

  StreamModel({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  Color get colorValue {
    final hex = color.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  factory StreamModel.fromJson(Map<String, dynamic> j) => StreamModel(
        id: j['id'],
        slug: j['slug'],
        title: j['title'],
        description: j['description'] ?? '',
        icon: j['icon'] ?? '📖',
        color: j['color'] ?? '#FF6B35',
      );
}

class CourseModel {
  final int id;
  final int streamId;
  final String title;
  final String theme;
  final String description;
  final int lessonCount;
  final int completedCount;

  CourseModel({
    required this.id,
    required this.streamId,
    required this.title,
    required this.theme,
    required this.description,
    required this.lessonCount,
    required this.completedCount,
  });

  double get progress =>
      lessonCount == 0 ? 0 : completedCount / lessonCount;

  factory CourseModel.fromJson(Map<String, dynamic> j) => CourseModel(
        id: j['id'],
        streamId: j['stream_id'],
        title: j['title'],
        theme: j['theme'] ?? '',
        description: j['description'] ?? '',
        lessonCount: j['lesson_count'] ?? 0,
        completedCount: j['completed_count'] ?? 0,
      );
}

class BlockModel {
  final int id;
  final String type;
  final String title;
  final String body;
  final String mediaUrl;
  final Map<String, dynamic>? data;

  BlockModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.mediaUrl,
    this.data,
  });

  factory BlockModel.fromJson(Map<String, dynamic> j) => BlockModel(
        id: j['id'],
        type: j['type'],
        title: j['title'] ?? '',
        body: j['body'] ?? '',
        mediaUrl: j['media_url'] ?? '',
        data: j['data'] == null
            ? null
            : Map<String, dynamic>.from(j['data']),
      );
}

class LessonModel {
  final int id;
  final int courseId;
  final String title;
  final int order;
  final int blockIndex;
  final int xpReward;
  final String status; // locked | available | completed
  final List<BlockModel> blocks;

  LessonModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.order,
    required this.blockIndex,
    required this.xpReward,
    required this.status,
    required this.blocks,
  });

  bool get isLocked => status == 'locked';
  bool get isCompleted => status == 'completed';

  factory LessonModel.fromJson(Map<String, dynamic> j) => LessonModel(
        id: j['id'],
        courseId: j['course_id'],
        title: j['title'],
        order: j['order'] ?? 0,
        blockIndex: j['block_index'] ?? 0,
        xpReward: j['xp_reward'] ?? 10,
        status: j['status'] ?? 'locked',
        blocks: ((j['blocks'] ?? []) as List)
            .map((b) => BlockModel.fromJson(b))
            .toList(),
      );
}

class QuestionModel {
  final int id;
  final String type;
  final String prompt;
  final String imageUrl;
  final List<String> options;

  QuestionModel({
    required this.id,
    required this.type,
    required this.prompt,
    required this.imageUrl,
    required this.options,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> j) => QuestionModel(
        id: j['id'],
        type: j['type'],
        prompt: j['prompt'] ?? '',
        imageUrl: j['image_url'] ?? '',
        options: List<String>.from(j['options'] ?? []),
      );
}

class QuizResult {
  final int score;
  final int total;
  final bool passed;
  final int xpEarned;
  final int? unlockedBlockIndex;

  QuizResult({
    required this.score,
    required this.total,
    required this.passed,
    required this.xpEarned,
    this.unlockedBlockIndex,
  });

  factory QuizResult.fromJson(Map<String, dynamic> j) => QuizResult(
        score: j['score'],
        total: j['total'],
        passed: j['passed'],
        xpEarned: j['xp_earned'] ?? 0,
        unlockedBlockIndex: j['unlocked_block_index'],
      );
}

class SadhanaActivityModel {
  final int id;
  final String type;
  final String title;
  final String description;
  final int durationMinutes;
  final int points;
  final bool doneToday;

  SadhanaActivityModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.points,
    required this.doneToday,
  });

  factory SadhanaActivityModel.fromJson(Map<String, dynamic> j) =>
      SadhanaActivityModel(
        id: j['id'],
        type: j['type'],
        title: j['title'],
        description: j['description'] ?? '',
        durationMinutes: j['duration_minutes'] ?? 1,
        points: j['points'] ?? 5,
        doneToday: j['done_today'] ?? false,
      );
}

class LeaderEntry {
  final String name;
  final int streakCount;
  final int xp;
  LeaderEntry({required this.name, required this.streakCount, required this.xp});
  factory LeaderEntry.fromJson(Map<String, dynamic> j) => LeaderEntry(
        name: j['name'],
        streakCount: j['streak_count'] ?? 0,
        xp: j['xp'] ?? 0,
      );
}

class ChatReply {
  final String reply;
  final List<String> suggestions;
  ChatReply({required this.reply, required this.suggestions});
  factory ChatReply.fromJson(Map<String, dynamic> j) => ChatReply(
        reply: j['reply'] ?? '',
        suggestions: List<String>.from(j['suggestions'] ?? []),
      );
}
