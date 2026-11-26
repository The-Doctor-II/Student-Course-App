import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/assignment_model.dart';
import '../models/course_model.dart';
import '../services/assignment_service.dart';
import '../services/course_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_title.dart';
import '../widgets/status_pill.dart';
import '../widgets/stylish_scaffold.dart';
import 'assignments_page.dart';

class CourseDetailsPage extends StatelessWidget {
  final String courseId;

  const CourseDetailsPage({
    super.key,
    required this.courseId,
  });

  StatusPill getStatusPill(AssignmentModel assignment) {
    if (assignment.isCompleted) {
      return StatusPill.completed();
    }

    if (assignment.deadline.isBefore(DateTime.now())) {
      return StatusPill.overdue();
    }

    return StatusPill.pending();
  }

  @override
  Widget build(BuildContext context) {
    final courseService = CourseService();
    final assignmentService = AssignmentService();
    final dateFormat = DateFormat('MMM d, yyyy - h:mm a');

    return StylishScaffold(
      title: 'Course Details',
      body: StreamBuilder<CourseModel?>(
        stream: courseService.courseStream(courseId),
        builder: (context, courseSnapshot) {
          if (courseSnapshot.hasError) {
            return const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load course',
              subtitle: 'Something went wrong while loading this course.',
            );
          }

          if (!courseSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final course = courseSnapshot.data;

          if (course == null) {
            return const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Course not found',
              subtitle: 'This course may have been deleted.',
            );
          }

          return StreamBuilder<List<AssignmentModel>>(
            stream: assignmentService.assignmentsStream(courseId: courseId),
            builder: (context, assignmentSnapshot) {
              final assignments = assignmentSnapshot.data ?? [];

              final pending = assignmentService.filterAssignments(
                assignments: assignments,
                filter: AssignmentFilter.pending,
              );

              final completed = assignmentService.filterAssignments(
                assignments: assignments,
                filter: AssignmentFilter.completed,
              );

              final overdue = assignmentService.filterAssignments(
                assignments: assignments,
                filter: AssignmentFilter.overdue,
              );

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GradientHeader(
                    title: course.name,
                    subtitle: '${course.code} • Instructor: ${course.instructor}',
                    icon: Icons.menu_book_rounded,
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      _CountCard(
                        title: 'Pending',
                        count: pending.length,
                        color: AppColors.orange,
                        icon: Icons.schedule_rounded,
                      ),
                      const SizedBox(width: 10),
                      _CountCard(
                        title: 'Done',
                        count: completed.length,
                        color: AppColors.green,
                        icon: Icons.check_circle_rounded,
                      ),
                      const SizedBox(width: 10),
                      _CountCard(
                        title: 'Overdue',
                        count: overdue.length,
                        color: AppColors.red,
                        icon: Icons.warning_rounded,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.assignment_rounded),
                      label: const Text('Manage Course Assignments'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AssignmentsPage(
                              initialCourseId: course.id,
                              initialCourseName: course.name,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  SectionTitle(
                    title: 'Assignments',
                    actionText: 'View all',
                    onActionPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AssignmentsPage(
                            initialCourseId: course.id,
                            initialCourseName: course.name,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 8),

                  if (assignmentSnapshot.connectionState ==
                      ConnectionState.waiting)
                    const Center(child: CircularProgressIndicator())
                  else if (assignments.isEmpty)
                    const EmptyState(
                      icon: Icons.assignment_outlined,
                      title: 'No assignments',
                      subtitle:
                      'This course does not have assignments yet. Add one from the assignments page.',
                    )
                  else
                    ...assignments.map((assignment) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Container(
                                height: 50,
                                width: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.softPurple,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.assignment_rounded,
                                  color: AppColors.primaryPurple,
                                ),
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      assignment.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.deepPurple,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      dateFormat.format(assignment.deadline),
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    getStatusPill(assignment),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _CountCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 26,
            ),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}