import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../viewmodels/student_viewmodel.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _studentNumberCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _courseCtrl = TextEditingController();
  final _yearLevelCtrl = TextEditingController();
  final _contactNumberCtrl = TextEditingController();

  bool _isSaving = false;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _studentNumberCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _courseCtrl.dispose();
    _yearLevelCtrl.dispose();
    _contactNumberCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final student = Student(
        studentNumber: _studentNumberCtrl.text.trim(),
        firstName: _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        course: _courseCtrl.text.trim(),
        yearLevel: int.parse(_yearLevelCtrl.text.trim()),
        contactNumber: _contactNumberCtrl.text.trim().isEmpty
            ? null
            : _contactNumberCtrl.text.trim(),
      );

      final ok = await context.read<StudentViewModel>().create(student);

      if (!mounted) return;

      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student added.')),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to add student. Check for duplicate email or student number.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _required(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label is required.';
    return null;
  }

  String? _validateEmail(String? v) {
    final base = _required(v, 'Email');
    if (base != null) return base;
    if (!_emailRegex.hasMatch(v!.trim())) return 'Enter a valid email address.';
    return null;
  }

  String? _validateYearLevel(String? v) {
    final base = _required(v, 'Year level');
    if (base != null) return base;
    final n = int.tryParse(v!.trim());
    if (n == null || n < 1 || n > 4) return 'Enter a year level from 1 to 4.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Student')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _studentNumberCtrl,
                decoration: const InputDecoration(
                  labelText: 'Student Number',
                  hintText: 'e.g. 2026-0001',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _required(v, 'Student number'),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _firstNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _required(v, 'First name'),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _lastNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _required(v, 'Last name'),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: _validateEmail,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _courseCtrl,
                decoration: const InputDecoration(
                  labelText: 'Course',
                  hintText: 'e.g. BSIT',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _required(v, 'Course'),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _yearLevelCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Year Level',
                  hintText: '1 to 4',
                  border: OutlineInputBorder(),
                ),
                validator: _validateYearLevel,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _contactNumberCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Contact Number (optional)',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Student'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}