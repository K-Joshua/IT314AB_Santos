import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../viewmodels/student_viewmodel.dart';
import '../viewmodels/enrollment_viewmodel.dart';
import '../viewmodels/grade_viewmodel.dart';

class StudentDetailsScreen extends StatefulWidget {
  final Student student;

  const StudentDetailsScreen({super.key, required this.student});

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = widget.student.studentId!;
      context.read<EnrollmentViewModel>().loadByStudent(id);
      context.read<GradeViewModel>().loadByStudent(id);
    });
  }

  Future<void> _edit() async {
    final updated = await Navigator.pushNamed<bool>(
      context,
      '/edit-student',
      arguments: widget.student,
    );
    if (updated == true && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete student?'),
        content: const Text('This removes the student and all enrollments/grades.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final ok = await context.read<StudentViewModel>().delete(widget.student.studentId!);
    if (!mounted) return;

    if (ok) {
      Navigator.pop(context); // back to list
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete student.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.student;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Details'),
        actions: [
          IconButton(onPressed: _edit, icon: const Icon(Icons.edit)),
          IconButton(onPressed: _delete, icon: const Icon(Icons.delete)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.fullName, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('Student Number: ${s.studentNumber}'),
                  Text('Email: ${s.email}'),
                  Text('Course: ${s.course}'),
                  Text('Year Level: ${s.yearLevel}'),
                  if (s.contactNumber != null)
                    Text('Contact: ${s.contactNumber}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Consumer2<EnrollmentViewModel, GradeViewModel>(
            builder: (context, evm, gvm, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Enrollments',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Enroll'),
                        onPressed: () async {
                          final studentId = widget.student.studentId!;
                          final enrollmentVm = context.read<EnrollmentViewModel>();  
                          final gradeVm = context.read<GradeViewModel>(); 
                          await Navigator.pushNamed(context, '/enroll', arguments: widget.student);
                          if (!mounted) return;
                          enrollmentVm.loadByStudent(studentId);
                          gradeVm.loadByStudent(studentId);
                        },
                      ),
                    ],
                  ),
                  if (evm.isLoading)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    ))
                  else if (evm.enrollments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('No enrollments yet.'),
                    )
                  else
                    ...evm.enrollments.map((e) => ListTile(
                      title: Text('Subject #${e.subjectId}  •  Schedule #${e.scheduleId}'),
                      subtitle: Text('Status: ${e.status}'),
                      trailing: e.status == 'Enrolled'
                          ? TextButton(
                              onPressed: () async {
                                final studentId = widget.student.studentId!;   
                                final ok = await evm.drop(e.enrollmentId!);
                                if (!ok || !mounted) return;
                                gvm.loadByStudent(studentId);
                              },
                              child: const Text('Drop'),
                            )
                          : null,
                    )),

                  const SizedBox(height: 16),

                  const Text('Grades',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  if (gvm.isLoading)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    ))
                  else if (gvm.grades.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('No grades yet.'),
                    )
                  else
                    ...gvm.grades.map((g) => ListTile(
                      title: Text('Grade: ${g.gradeValue.toStringAsFixed(2)}'),
                      subtitle: Text(g.remarks ?? '—'),
                    )),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}