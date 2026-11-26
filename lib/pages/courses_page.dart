import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../services/course_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/stylish_scaffold.dart';
import 'course_details_page.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  final CourseService _courseService = CourseService();

  Future<void> showCourseDialog({
    CourseModel? existingCourse,
  }) async {
    final nameController = TextEditingController(
      text: existingCourse?.name ?? '',
    );
    final codeController = TextEditingController(
      text: existingCourse?.code ?? '',
    );
    final instructorController = TextEditingController(
      text: existingCourse?.instructor ?? '',
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            existingCourse == null ? 'Add Course' : 'Edit Course',
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Course Name',
                    prefixIcon: Icon(Icons.menu_book_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: codeController,
                  decoration: const InputDecoration(
                    labelText: 'Course Code',
                    prefixIcon: Icon(Icons.tag_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: instructorController,
                  decoration: const InputDecoration(
                    labelText: 'Instructor',
                    prefixIcon: Icon(Icons.person_rounded),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final code = codeController.text.trim();
                final instructor = instructorController.text.trim();

                if (name.isEmpty || code.isEmpty || instructor.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                  return;
                }

                final course = CourseModel(
                  id: existingCourse?.id ?? '',
                  name: name,
                  code: code,
                  instructor: instructor,
                );

                if (existingCourse == null) {
                  await _courseService.addCourse(course);
                } else {
                  await _courseService.updateCourse(course);
                }

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    codeController.dispose();
    instructorController.dispose();
  }

  Future<void> confirmDelete(CourseModel course) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Course'),
          content: Text(
            'Delete "${course.name}"? All assignments linked to this course will also be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await _courseService.deleteCourse(course.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StylishScaffold(
      title: 'Courses',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCourseDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Course'),
      ),
      body: StreamBuilder<List<CourseModel>>(
        stream: _courseService.coursesStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load courses',
              subtitle: 'Something went wrong while loading your courses.',
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final courses = snapshot.data!;

          if (courses.isEmpty) {
            return EmptyState(
              icon: Icons.menu_book_rounded,
              title: 'No courses yet',
              subtitle:
              'Create your first course and start organizing your semester.',
              buttonText: 'Add Course',
              onPressed: () => showCourseDialog(),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseDetailsPage(
                          courseId: course.id,
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        height: 60,
                        width: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primaryPurple,
                              AppColors.lightPurple,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                          size: 31,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.deepPurple,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${course.code} • ${course.instructor}',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),

                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            showCourseDialog(existingCourse: course);
                          } else if (value == 'delete') {
                            confirmDelete(course);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}