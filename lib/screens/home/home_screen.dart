import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:online_courses_app/services/auth_provider.dart';
import 'package:online_courses_app/services/course_provider.dart';
import 'package:online_courses_app/screens/home/courses_tab.dart';
import 'package:online_courses_app/screens/home/my_courses_tab.dart';
import 'package:online_courses_app/screens/home/profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const CoursesTab(),
    const MyCoursesTab(),
    const ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    await Future.wait([
      courseProvider.loadAllCourses(),
      courseProvider.loadMyCourses(),
      courseProvider.loadEnrolledCourses(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Курсы',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'Мои курсы',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}
