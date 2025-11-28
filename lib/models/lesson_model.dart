class LessonModel {
  final String id;
  final String title;
  final String description;
  final String? videoUrl;
  final int duration;
  final int order;
  final bool isPreview;

  LessonModel({
    required this.id,
    required this.title,
    required this.description,
    this.videoUrl,
    required this.duration,
    required this.order,
    this.isPreview = false,
  });

  factory LessonModel.fromMap(Map<String, dynamic> map) {
    return LessonModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      videoUrl: map['videoUrl'],
      duration: map['duration'] ?? 0,
      order: map['order'] ?? 0,
      isPreview: map['isPreview'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'videoUrl': videoUrl,
      'duration': duration,
      'order': order,
      'isPreview': isPreview,
    };
  }

  LessonModel copyWith({
    String? id,
    String? title,
    String? description,
    String? videoUrl,
    int? duration,
    int? order,
    bool? isPreview,
  }) {
    return LessonModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      duration: duration ?? this.duration,
      order: order ?? this.order,
      isPreview: isPreview ?? this.isPreview,
    );
  }
}
