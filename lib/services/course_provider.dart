import 'package:flutter/foundation.dart';
import 'package:online_courses_app/models/course_model.dart';
import 'package:online_courses_app/models/lesson_model.dart';
import 'package:online_courses_app/services/course_service.dart';

class CourseProvider with ChangeNotifier {
  final CourseService _courseService = CourseService();

  List<CourseModel> _allCourses = [];
  List<CourseModel> _myCourses = [];
  List<CourseModel> _enrolledCourses = [];
  CourseModel? _selectedCourse;
  bool _isLoading = false;
  String? _errorMessage;

  List<CourseModel> get allCourses => _allCourses;
  List<CourseModel> get myCourses => _myCourses;
  List<CourseModel> get enrolledCourses => _enrolledCourses;
  CourseModel? get selectedCourse => _selectedCourse;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAllCourses() async {
    try {
      _isLoading = true;
      notifyListeners();

      _allCourses = await _courseService.getAllCourses();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyCourses() async {
    try {
      _isLoading = true;
      notifyListeners();

      _myCourses = await _courseService.getMyCourses();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadEnrolledCourses() async {
    try {
      _isLoading = true;
      notifyListeners();

      _enrolledCourses = await _courseService.getEnrolledCourses();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCourseById(String courseId) async {
    try {
      _isLoading = true;
      notifyListeners();

      _selectedCourse = await _courseService.getCourseById(courseId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> createCourse({
    required String title,
    required String description,
    required String category,
    String? thumbnailUrl,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final courseId = await _courseService.createCourse(
        title: title,
        description: description,
        category: category,
        thumbnailUrl: thumbnailUrl,
      );

      await loadMyCourses();

      _isLoading = false;
      notifyListeners();

      return courseId;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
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
      _isLoading = true;
      notifyListeners();

      await _courseService.updateCourse(
        courseId: courseId,
        title: title,
        description: description,
        category: category,
        thumbnailUrl: thumbnailUrl,
      );

      await loadCourseById(courseId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addLesson({
    required String courseId,
    required LessonModel lesson,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _courseService.addLesson(
        courseId: courseId,
        lesson: lesson,
      );

      await loadCourseById(courseId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateLesson({
    required String courseId,
    required LessonModel lesson,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _courseService.updateLesson(
        courseId: courseId,
        lesson: lesson,
      );

      await loadCourseById(courseId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteLesson({
    required String courseId,
    required String lessonId,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _courseService.deleteLesson(
        courseId: courseId,
        lessonId: lessonId,
      );

      await loadCourseById(courseId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> enrollInCourse(String courseId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _courseService.enrollInCourse(courseId);
      await loadEnrolledCourses();
      await loadCourseById(courseId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteCourse(String courseId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _courseService.deleteCourse(courseId);
      await loadMyCourses();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSelectedCourse() {
    _selectedCourse = null;
    notifyListeners();
  }
}
