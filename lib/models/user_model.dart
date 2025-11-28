class UserModel {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final List<String> enrolledCourses;
  final List<String> createdCourses;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    required this.enrolledCourses,
    required this.createdCourses,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'],
      enrolledCourses: List<String>.from(map['enrolledCourses'] ?? []),
      createdCourses: List<String>.from(map['createdCourses'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'enrolledCourses': enrolledCourses,
      'createdCourses': createdCourses,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    List<String>? enrolledCourses,
    List<String>? createdCourses,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      enrolledCourses: enrolledCourses ?? this.enrolledCourses,
      createdCourses: createdCourses ?? this.createdCourses,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
