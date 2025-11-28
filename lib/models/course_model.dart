import 'package:online_courses_app/models/lesson_model.dart';

class CourseModel {
  final String id;
  final String title;
  final String description;
  final String instructorId;
  final String instructorName;
  final String? thumbnailUrl;
  final List<LessonModel> lessons;
  final List<String> enrolledStudents;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String category;
  final double rating;
  final int reviewCount;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.instructorId,
    required this.instructorName,
    this.thumbnailUrl,
    required this.lessons,
    required this.enrolledStudents,
    required this.createdAt,
    required this.updatedAt,
    required this.category,
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  factory CourseModel.fromMap(Map<String, dynamic> map, String id) {
    return CourseModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      instructorId: map['instructorId'] ?? '',
      instructorName: map['instructorName'] ?? '',
      thumbnailUrl: map['thumbnailUrl'],
      lessons: (map['lessons'] as List<dynamic>?)
              ?.map((lesson) => LessonModel.fromMap(lesson))
              .toList() ??
          [],
      enrolledStudents: List<String>.from(map['enrolledStudents'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
      category: map['category'] ?? 'General',
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'thumbnailUrl': thumbnailUrl,
      'lessons': lessons.map((lesson) => lesson.toMap()).toList(),
      'enrolledStudents': enrolledStudents,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'category': category,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }

  CourseModel copyWith({
    String? id,
    String? title,
    String? description,
    String? instructorId,
    String? instructorName,
    String? thumbnailUrl,
    List<LessonModel>? lessons,
    List<String>? enrolledStudents,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? category,
    double? rating,
    int? reviewCount,
  }) {
    return CourseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      instructorId: instructorId ?? this.instructorId,
      instructorName: instructorName ?? this.instructorName,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      lessons: lessons ?? this.lessons,
      enrolledStudents: enrolledStudents ?? this.enrolledStudents,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }
}
