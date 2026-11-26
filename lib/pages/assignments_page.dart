import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/assignment_model.dart';
import '../models/course_model.dart';
import '../services/assignment_service.dart';
import '../services/course_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/status_pill.dart';
import '../widgets/stylish_scaffold.dart';

class AssignmentsPage extends StatefulWidget {
  final String? initialCourseId;
  final String? initialCourseName;

  const AssignmentsPage({
    super.key,
    this.initialCourseId,
    this.initialCourseName,
  });

  @override
  State<AssignmentsPage> createState() => _AssignmentsPageState();
}

class _AssignmentsPageState extends State<AssignmentsPage> {
  final AssignmentService _assignmentService = AssignmentService();
  final CourseService _courseService = CourseService();

  AssignmentFilter selectedFilter = AssignmentFilter.pending;

  StatusPill getAssignmentStatusPill(AssignmentModel assignment) {
    if (assignment.isCompleted) {
      return StatusPill.completed();
    }

    if (assignment.deadline.isBefore(DateTime.now())) {
      return StatusPill.overdue();
    }

    return StatusPill.pending();
  }

  Future<void> showAssignmentDialog({
    AssignmentModel? existingAssignment,
  }) async {
    final titleController = TextEditingController(
      text: existingAssignment?.title ?? '',
    );

    final descriptionController = TextEditingController(
      text: existingAssignment?.description ?? '',
    );

    String? selectedCourseId =
        existingAssignment?.courseId ?? widget.initialCourseId;

    String? selectedCourseName =
        existingAssignment?.courseName ?? widget.initialCourseName;

    DateTime? selectedDeadline = existingAssignment?.deadline;

    final courses = await _courseService.getCoursesOnce();

    if (!mounted) return;

    if (selectedCourseId != null && selectedCourseName == null) {
      final matchedCourses = courses.where((course) {
        return course.id == selectedCourseId;
      }).toList();

      if (matchedCourses.isNotEmpty) {
        selectedCourseName = matchedCourses.first.name;
      }
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                existingAssignment == null
                    ? 'Add Assignment'
                    : 'Edit Assignment',
              ),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        prefixIcon: Icon(Icons.assignment_rounded),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (widget.initialCourseId != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.softPurple,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.menu_book_rounded,
                              color: AppColors.primaryPurple,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                widget.initialCourseName ?? 'Selected Course',
                                style: const TextStyle(
                                  color: AppColors.deepPurple,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (courses.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.softPurple,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'Please add a course before creating assignments.',
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        value: courses.any((course) {
                          return course.id == selectedCourseId;
                        })
                            ? selectedCourseId
                            : null,
                        decoration: const InputDecoration(
                          labelText: 'Course',
                          prefixIcon: Icon(Icons.menu_book_rounded),
                        ),
                        items: courses.map((CourseModel course) {
                          return DropdownMenuItem<String>(
                            value: course.id,
                            child: Text(course.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value == null) return;

                          final selectedCourse = courses.firstWhere(
                                (course) => course.id == value,
                          );

                          setDialogState(() {
                            selectedCourseId = selectedCourse.id;
                            selectedCourseName = selectedCourse.name;
                          });
                        },
                      ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_month_rounded),
                        label: Text(
                          selectedDeadline == null
                              ? 'Select Deadline'
                              : DateFormat('MMM d, yyyy - h:mm a')
                              .format(selectedDeadline!),
                        ),
                        onPressed: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: selectedDeadline ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );

                          if (pickedDate == null) return;

                          final pickedTime = await showTimePicker(
                            context: context,
                            initialTime: selectedDeadline == null
                                ? TimeOfDay.now()
                                : TimeOfDay.fromDateTime(selectedDeadline!),
                          );

                          if (pickedTime == null) return;

                          setDialogState(() {
                            selectedDeadline = DateTime(
                              pickedDate.year,
                              pickedDate.month,
                              pickedDate.day,
                              pickedTime.hour,
                              pickedTime.minute,
                            );
                          });
                        },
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
                    final title = titleController.text.trim();
                    final description = descriptionController.text.trim();

                    if (title.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Assignment title is required'),
                        ),
                      );
                      return;
                    }

                    if (selectedCourseId == null ||
                        selectedCourseName == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please select a course'),
                        ),
                      );
                      return;
                    }

                    if (selectedDeadline == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please select a deadline'),
                        ),
                      );
                      return;
                    }

                    final assignment = AssignmentModel(
                      id: existingAssignment?.id ?? '',
                      title: title,
                      description: description,
                      courseId: selectedCourseId!,
                      courseName: selectedCourseName!,
                      deadline: selectedDeadline!,
                      isCompleted: existingAssignment?.isCompleted ?? false,
                    );

                    if (existingAssignment == null) {
                      await _assignmentService.addAssignment(assignment);
                    } else {
                      await _assignmentService.updateAssignment(assignment);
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
      },
    );

    titleController.dispose();
    descriptionController.dispose();
  }

  Future<void> confirmDelete(AssignmentModel assignment) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Assignment'),
          content: Text('Delete "${assignment.title}"?'),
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
      await _assignmentService.deleteAssignment(assignment.id);
    }
  }

  Widget buildFilterBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: AssignmentFilter.values.map((filter) {
            final isSelected = selectedFilter == filter;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(_assignmentService.getFilterLabel(filter)),
                selected: isSelected,
                selectedColor: AppColors.primaryPurple,
                backgroundColor: AppColors.softPurple,
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.deepPurple,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) {
                  setState(() {
                    selectedFilter = filter;
                  });
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy - h:mm a');

    return StylishScaffold(
      title: widget.initialCourseName == null
          ? 'Assignments'
          : '${widget.initialCourseName} Tasks',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAssignmentDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Task'),
      ),
      body: Column(
        children: [
          buildFilterBar(),

          Expanded(
            child: StreamBuilder<List<AssignmentModel>>(
              stream: _assignmentService.assignmentsStream(
                courseId: widget.initialCourseId,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Could not load assignments',
                    subtitle:
                    'Something went wrong while loading your assignments.',
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final filteredAssignments =
                _assignmentService.filterAssignments(
                  assignments: snapshot.data!,
                  filter: selectedFilter,
                );

                if (filteredAssignments.isEmpty) {
                  return EmptyState(
                    icon: Icons.assignment_outlined,
                    title:
                    'No ${_assignmentService.getFilterLabel(selectedFilter).toLowerCase()} assignments',
                    subtitle:
                    'Try another filter or add a new assignment to stay organized.',
                    buttonText: 'Add Assignment',
                    onPressed: () => showAssignmentDialog(),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: filteredAssignments.length,
                  itemBuilder: (context, index) {
                    final assignment = filteredAssignments[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: assignment.isCompleted,
                              activeColor: AppColors.primaryPurple,
                              onChanged: (_) {
                                _assignmentService.toggleCompleted(
                                  assignmentId: assignment.id,
                                  currentValue: assignment.isCompleted,
                                );
                              },
                            ),

                            const SizedBox(width: 4),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    assignment.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepPurple,
                                      decoration: assignment.isCompleted
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    assignment.courseName,
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                    ),
                                  ),

                                  if (assignment.description.isNotEmpty) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      assignment.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],

                                  const SizedBox(height: 8),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_month_rounded,
                                        size: 15,
                                        color: AppColors.primaryPurple,
                                      ),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          dateFormat
                                              .format(assignment.deadline),
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  getAssignmentStatusPill(assignment),
                                ],
                              ),
                            ),

                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  showAssignmentDialog(
                                    existingAssignment: assignment,
                                  );
                                } else if (value == 'delete') {
                                  confirmDelete(assignment);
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
          ),
        ],
      ),
    );
  }
}