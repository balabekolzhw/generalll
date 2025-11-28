import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:online_courses_app/models/course_model.dart';
import 'package:online_courses_app/models/lesson_model.dart';

class CourseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<List<CourseModel>> getAllCourses() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('courses')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => CourseModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('Ошибка при загрузке курсов: $e');
    }
  }

  Stream<List<CourseModel>> getCoursesStream() {
    return _firestore
        .collection('courses')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CourseModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<CourseModel?> getCourseById(String courseId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('courses')
          .doc(courseId)
          .get();

      if (!doc.exists) return null;

      return CourseModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    } catch (e) {
      throw Exception('Ошибка при загрузке курса: $e');
    }
  }

  Future<String> createCourse({
    required String title,
    required String description,
    required String category,
    String? thumbnailUrl,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Пользователь не авторизован');

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userName = userDoc.data()?['name'] ?? 'Unknown';

      final course = CourseModel(
        id: '',
        title: title,
        description: description,
        instructorId: user.uid,
        instructorName: userName,
        thumbnailUrl: thumbnailUrl,
        lessons: [],
        enrolledStudents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        category: category,
      );

      final docRef = await _firestore.collection('courses').add(course.toMap());

      await _firestore.collection('users').doc(user.uid).update({
        'createdCourses': FieldValue.arrayUnion([docRef.id]),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Ошибка при создании курса: $e');
    }
  }

  Future<void> updateCourse({
    required String courseId,
    String? title,
    String? description,
    String? category,
    String? thumbnailUrl,
  }) async {
    try {
      final Map<String, dynamic> updates = {
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (category != null) updates['category'] = category;
      if (thumbnailUrl != null) updates['thumbnailUrl'] = thumbnailUrl;

      await _firestore.collection('courses').doc(courseId).update(updates);
    } catch (e) {
      throw Exception('Ошибка при обновлении курса: $e');
    }
  }

  Future<void> addLesson({
    required String courseId,
    required LessonModel lesson,
  }) async {
    try {
      final courseDoc = await _firestore.collection('courses').doc(courseId).get();
      final course = CourseModel.fromMap(courseDoc.data()!, courseId);

      final updatedLessons = [...course.lessons, lesson];

      await _firestore.collection('courses').doc(courseId).update({
        'lessons': updatedLessons.map((l) => l.toMap()).toList(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Ошибка при добавлении урока: $e');
    }
  }

  Future<void> updateLesson({
    required String courseId,
    required LessonModel lesson,
  }) async {
    try {
      final courseDoc = await _firestore.collection('courses').doc(courseId).get();
      final course = CourseModel.fromMap(courseDoc.data()!, courseId);

      final updatedLessons = course.lessons.map((l) {
        return l.id == lesson.id ? lesson : l;
      }).toList();

      await _firestore.collection('courses').doc(courseId).update({
        'lessons': updatedLessons.map((l) => l.toMap()).toList(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Ошибка при обновлении урока: $e');
    }
  }

  Future<void> deleteLesson({
    required String courseId,
    required String lessonId,
  }) async {
    try {
      final courseDoc = await _firestore.collection('courses').doc(courseId).get();
      final course = CourseModel.fromMap(courseDoc.data()!, courseId);

      final updatedLessons = course.lessons.where((l) => l.id != lessonId).toList();

      await _firestore.collection('courses').doc(courseId).update({
        'lessons': updatedLessons.map((l) => l.toMap()).toList(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Ошибка при удалении урока: $e');
    }
  }

  Future<void> enrollInCourse(String courseId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Пользователь не авторизован');

      await _firestore.collection('courses').doc(courseId).update({
        'enrolledStudents': FieldValue.arrayUnion([user.uid]),
      });

      await _firestore.collection('users').doc(user.uid).update({
        'enrolledCourses': FieldValue.arrayUnion([courseId]),
      });
    } catch (e) {
      throw Exception('Ошибка при записи на курс: $e');
    }
  }

  Future<List<CourseModel>> getMyCourses() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      final QuerySnapshot snapshot = await _firestore
          .collection('courses')
          .where('instructorId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => CourseModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('Ошибка при загрузке моих курсов: $e');
    }
  }

  Future<List<CourseModel>> getEnrolledCourses() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final enrolledCourseIds = List<String>.from(userDoc.data()?['enrolledCourses'] ?? []);

      if (enrolledCourseIds.isEmpty) return [];

      final List<CourseModel> courses = [];
      for (String courseId in enrolledCourseIds) {
        final course = await getCourseById(courseId);
        if (course != null) courses.add(course);
      }

      return courses;
    } catch (e) {
      throw Exception('Ошибка при загрузке записанных курсов: $e');
    }
  }

  Future<void> deleteCourse(String courseId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Пользователь не авторизован');

      await _firestore.collection('courses').doc(courseId).delete();

      await _firestore.collection('users').doc(user.uid).update({
        'createdCourses': FieldValue.arrayRemove([courseId]),
      });
    } catch (e) {
      throw Exception('Ошибка при удалении курса: $e');
    }
  }
}
