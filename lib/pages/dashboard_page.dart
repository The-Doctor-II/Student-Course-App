import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/assignment_model.dart';
import '../services/assignment_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/action_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_title.dart';
import '../widgets/stylish_scaffold.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<void> logout(BuildContext context) async {
    await AuthService().logout();

    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final assignmentService = AssignmentService();
    final dateFormat = DateFormat('MMM d, yyyy - h:mm a');

    return StylishScaffold(
      title: 'Dashboard',
      actions: [
        IconButton(
          icon: const Icon(Icons.logout_rounded),
          onPressed: () => logout(context),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GradientHeader(
            title: 'Welcome Back!',
            subtitle: 'Track your courses, tasks, and deadlines.',
            icon: Icons.school_rounded,
            trailing: GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/profile'),
              child: Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.25),
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.95,
            children: [
              ActionCard(
                title: 'Courses',
                subtitle: 'Manage subjects',
                icon: Icons.menu_book_rounded,
                color: AppColors.primaryPurple,
                onTap: () => Navigator.pushNamed(context, '/courses'),
              ),
              ActionCard(
                title: 'Tasks',
                subtitle: 'Assignments',
                icon: Icons.assignment_rounded,
                color: AppColors.deepPurple,
                onTap: () => Navigator.pushNamed(context, '/assignments'),
              ),
              ActionCard(
                title: 'Profile',
                subtitle: 'Student info',
                icon: Icons.person_rounded,
                color: AppColors.lightPurple,
                onTap: () => Navigator.pushNamed(context, '/profile'),
              ),
            ],
          ),

          const SizedBox(height: 28),

          SectionTitle(
            title: 'Upcoming Tasks',
            actionText: 'View all',
            onActionPressed: () => Navigator.pushNamed(context, '/assignments'),
          ),

          const SizedBox(height: 8),

          StreamBuilder<List<AssignmentModel>>(
            stream: assignmentService.upcomingAssignmentsStream(limit: 5),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Something went wrong',
                  subtitle: 'Could not load upcoming tasks.',
                );
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final assignments = snapshot.data!;

              if (assignments.isEmpty) {
                return const EmptyState(
                  icon: Icons.task_alt_rounded,
                  title: 'No upcoming tasks',
                  subtitle:
                  'You are all caught up. Add assignments to start planning.',
                );
              }

              return Column(
                children: assignments.map((assignment) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: AppColors.softPurple,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.schedule_rounded,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                        title: Text(
                          assignment.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepPurple,
                          ),
                        ),
                        subtitle: Text(
                          '${assignment.courseName} • ${dateFormat.format(assignment.deadline)}',
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}