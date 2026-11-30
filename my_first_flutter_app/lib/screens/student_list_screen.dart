import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../viewmodels/student_viewmodel.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  @override
  void initState() {
    super.initState();
    // Schedule the first load after the first frame,
    // because provider access needs a mounted context.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentViewModel>().load();
    });
  }

  Future<void> _openAddForm() async {
    final created = await Navigator.pushNamed<bool>(
      context,
      '/add-student',
    );
    if (created == true && mounted) {
      // Already reloaded by the Add screen's ViewModel; nothing else needed.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student added.')),
      );
    }
  }

  Future<void> _openEditForm(Student student) async {
    final updated = await Navigator.pushNamed<bool>(
      context,
      '/edit-student',
      arguments: student,
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student updated.')),
      );
    }
  }

  Future<void> _openDetails(Student student) async {
    await Navigator.pushNamed(
      context,
      '/student-details',
      arguments: student,
    );
    if (mounted) {
      context.read<StudentViewModel>().load();
    }
  }

  Future<void> _confirmDelete(Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text(
          'This will also remove all enrollments and grades for '
          '${student.fullName}. This cannot be undone.',
        ),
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

    final vm = context.read<StudentViewModel>();
    final ok = await vm.delete(student.studentId!);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Student deleted.' : 'Failed to delete student.'),
      ),
    );
  }

  Widget _buildTile(Student student) {
    return ListTile(
      title: Text(student.fullName),
      subtitle: Text(
        '${student.studentNumber}  •  ${student.course}  •  Year ${student.yearLevel}',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') _openEditForm(student);
          if (value == 'delete') _confirmDelete(student);
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
      onTap: () => _openDetails(student),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Students')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddForm,
        child: const Icon(Icons.add),
      ),
      body: Consumer<StudentViewModel>(
        builder: (context, vm, _) {
          // 1. Loading
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Error
          if (vm.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      vm.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => vm.load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3. Empty
          if (vm.students.isEmpty) {
            return const Center(
              child: Text('No students yet. Tap + to add one.'),
            );
          }

          // 4. Data
          return ListView.builder(
            itemCount: vm.students.length,
            itemBuilder: (context, index) => _buildTile(vm.students[index]),
          );
        },
      ),
    );
  }
}