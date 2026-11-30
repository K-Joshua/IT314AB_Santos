import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule.dart';
import '../models/student.dart';
import '../models/subject.dart';
import '../viewmodels/enrollment_viewmodel.dart';
import '../viewmodels/schedule_viewmodel.dart';
import '../viewmodels/subject_viewmodel.dart';

class EnrollScreen extends StatefulWidget {
  final Student student;

  const EnrollScreen({super.key, required this.student});

  @override
  State<EnrollScreen> createState() => _EnrollScreenState();
}

class _EnrollScreenState extends State<EnrollScreen> {
  int? _selectedSubjectId;
  int? _selectedScheduleId;
  List<Schedule> _availableSchedules = [];
  bool _isEnrolling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubjectViewModel>().load();
    });
  }

  Future<void> _onSubjectChanged(int? subjectId) async {
    setState(() {
      _selectedSubjectId = subjectId;
      _selectedScheduleId = null;
      _availableSchedules = [];
    });

    if (subjectId == null) return;

    final schedules = await context.read<ScheduleViewModel>().loadBySubject(subjectId);
    if (!mounted) return;
    setState(() => _availableSchedules = schedules);
  }

  Future<void> _enroll() async {
    if (_selectedSubjectId == null || _selectedScheduleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick both a subject and a schedule.')),
      );
      return;
    }
    if (_isEnrolling) return;

    setState(() => _isEnrolling = true);

    try {
      final result = await context.read<EnrollmentViewModel>().enroll(
        studentId: widget.student.studentId!,
        subjectId: _selectedSubjectId!,
        scheduleId: _selectedScheduleId!,
      );

      if (!mounted) return;

      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message)),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isEnrolling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Enroll ${widget.student.fullName}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Select a subject, then a schedule.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),

            Consumer<SubjectViewModel>(
              builder: (context, svm, _) {
                if (svm.isLoading) return const LinearProgressIndicator();
                return DropdownButtonFormField<int>(
                  initialValue: _selectedSubjectId,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    border: OutlineInputBorder(),
                  ),
                  items: svm.subjects
                      .map((s) => DropdownMenuItem(
                            value: s.subjectId,
                            child: Text('${s.subjectCode} — ${s.subjectName}'),
                          ))
                      .toList(),
                  onChanged: _onSubjectChanged,
                );
              },
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<int>(
              initialValue: _selectedScheduleId,
              decoration: const InputDecoration(
                labelText: 'Schedule',
                border: OutlineInputBorder(),
              ),
              items: _availableSchedules
                  .map((s) => DropdownMenuItem(
                        value: s.scheduleId,
                        child: Text(
                          '${s.dayOfWeek} ${s.startTime.substring(0, 5)}–${s.endTime.substring(0, 5)} • ${s.room}',
                        ),
                      ))
                  .toList(),
              onChanged: _selectedSubjectId == null
                  ? null
                  : (v) => setState(() => _selectedScheduleId = v),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _isEnrolling ? null : _enroll,
              child: _isEnrolling
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Enroll'),
            ),
          ],
        ),
      ),
    );
  }
}