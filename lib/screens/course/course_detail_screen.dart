import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:online_courses_app/services/course_provider.dart';
import 'package:online_courses_app/services/auth_provider.dart';
import 'package:online_courses_app/screens/course/video_player_screen.dart';
import 'package:online_courses_app/screens/course/add_lesson_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CourseDetailScreen extends StatefulWidget {
  final String courseId;
  final bool isOwner;

  const CourseDetailScreen({
    super.key,
    required this.courseId,
    this.isOwner = false,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CourseProvider>(context, listen: false)
          .loadCourseById(widget.courseId);
    });
  }

  Future<void> _enrollInCourse() async {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    await courseProvider.enrollInCourse(widget.courseId);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Вы успешно записались на курс!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<CourseProvider>(
        builder: (context, courseProvider, child) {
          if (courseProvider.isLoading || courseProvider.selectedCourse == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final course = courseProvider.selectedCourse!;
          final authProvider = Provider.of<AuthProvider>(context);
          final isEnrolled = course.enrolledStudents.contains(
            authProvider.currentUser?.id,
          );
          final isOwner = course.instructorId == authProvider.currentUser?.id;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    course.title,
                    style: const TextStyle(
                      shadows: [
                        Shadow(
                          offset: Offset(0, 1),
                          blurRadius: 3,
                          color: Colors.black45,
                        ),
                      ],
                    ),
                  ),
                  background: course.thumbnailUrl != null
                      ? CachedNetworkImage(
                          imageUrl: course.thumbnailUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.school,
                            size: 80,
                            color: Colors.grey,
                          ),
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(
                            label: Text(course.category),
                            backgroundColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.1),
                            labelStyle: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          if (course.rating > 0) ...[
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              course.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            child: Text(
                              course.instructorName[0].toUpperCase(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Преподаватель',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                course.instructorName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'О курсе',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        course.description,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          _buildInfoCard(
                            icon: Icons.people_outline,
                            title: 'Студентов',
                            value: '${course.enrolledStudents.length}',
                          ),
                          const SizedBox(width: 16),
                          _buildInfoCard(
                            icon: Icons.play_circle_outline,
                            title: 'Уроков',
                            value: '${course.lessons.length}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Text(
                            'Уроки',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          if (isOwner)
                            TextButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddLessonScreen(
                                      courseId: course.id,
                                    ),
                                  ),
                                ).then((_) {
                                  courseProvider.loadCourseById(course.id);
                                });
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Добавить'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (course.lessons.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.video_library_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Уроков пока нет',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final lesson = course.lessons[index];
                      final canPlay = isOwner || isEnrolled || lesson.isPreview;

                      return ListTile(
                        leading: CircleAvatar(
                          child: Text('${index + 1}'),
                        ),
                        title: Text(
                          lesson.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(lesson.description),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (lesson.isPreview)
                              const Chip(
                                label: Text(
                                  'Предпросмотр',
                                  style: TextStyle(fontSize: 10),
                                ),
                              ),
                            const SizedBox(width: 8),
                            Icon(
                              canPlay ? Icons.play_circle_filled : Icons.lock,
                              color: canPlay
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey,
                            ),
                          ],
                        ),
                        onTap: canPlay && lesson.videoUrl != null
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VideoPlayerScreen(
                                      videoUrl: lesson.videoUrl!,
                                      title: lesson.title,
                                    ),
                                  ),
                                );
                              }
                            : null,
                      );
                    },
                    childCount: course.lessons.length,
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<CourseProvider>(
        builder: (context, courseProvider, child) {
          if (courseProvider.selectedCourse == null) {
            return const SizedBox.shrink();
          }

          final course = courseProvider.selectedCourse!;
          final authProvider = Provider.of<AuthProvider>(context);
          final isEnrolled = course.enrolledStudents.contains(
            authProvider.currentUser?.id,
          );
          final isOwner = course.instructorId == authProvider.currentUser?.id;

          if (isOwner || isEnrolled) {
            return const SizedBox.shrink();
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: _enrollInCourse,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Записаться на курс',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.grey[700]),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
