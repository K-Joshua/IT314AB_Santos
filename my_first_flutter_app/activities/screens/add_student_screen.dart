import '../model/student.dart';
import 'package:flutter/material.dart';

class AddStudentScreen extends StatefulWidget {
  final List<String> existingStudentIds;

  const AddStudentScreen({
    super.key,
    required this.existingStudentIds,
  });

  @override
  State<AddStudentScreen> createState() =>
      _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController studentIdController =
      TextEditingController();

  final TextEditingController fullNameController =
      TextEditingController();

  final TextEditingController courseController =
      TextEditingController();

  final TextEditingController yearLevelController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  late Set<String> existingIds;

  @override
  void initState() {
    super.initState();

    existingIds = widget.existingStudentIds
        .map((id) => id.trim().toLowerCase())
        .toSet();
  }

  @override
  void dispose() {
    studentIdController.dispose();
    fullNameController.dispose();
    courseController.dispose();
    yearLevelController.dispose();
    emailController.dispose();

    super.dispose();
  }

  // Checks whether the Student ID is already used.
  String? validateStudentId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Student ID is required.';
    }

    if (existingIds.contains(value.trim().toLowerCase())) {
      return 'This Student ID already exists.';
    }

    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email Address is required.';
    }

    final email = value.trim();

    final emailPattern =
        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailPattern.hasMatch(email)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  // Only accepts year levels 1, 2, 3, or 4.
  String? validateYearLevel(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Year Level is required.';
    }

    if (!['1', '2', '3', '4'].contains(value.trim())) {
      return 'Enter a year level from 1 to 4.';
    }

    return null;
  }

  // AHHHHHH samukaa basta diri ni para mo save siya
void addStudent() {
  // para check nako kung sakto ba tanan gi input
  if (!_formKey.currentState!.validate()) {
    return;
  }

  // ari nako himuon ang new student nga i balik sa list
  final newStudent = Student(
    studentId: studentIdController.text.trim(),
    fullName: fullNameController.text.trim(),
    course: courseController.text.trim(),
    yearLevel: yearLevelController.text.trim(),
    email: emailController.text.trim(),
  );

  // para limpyo na ang form after successful submission
  studentIdController.clear();
  fullNameController.clear();
  courseController.clear();
  yearLevelController.clear();
  emailController.clear();

  // ako na ni i balik sa Student List, pls work
  Navigator.pop<Student>(context, newStudent);
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Student'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Student Enrollment Form',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // Student ID
              TextFormField(
                controller: studentIdController,
                validator: validateStudentId,
                decoration: const InputDecoration(
                  labelText: 'Student ID',
                  hintText: 'Enter student ID',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Full Name
              TextFormField(
                controller: fullNameController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Full Name is required.';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter full name',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Course
              TextFormField(
                controller: courseController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Course is required.';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Course',
                  hintText: 'Enter course',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Year Level
              TextFormField(
                controller: yearLevelController,
                keyboardType: TextInputType.number,
                validator: validateYearLevel,
                decoration: const InputDecoration(
                  labelText: 'Year Level',
                  hintText: 'Enter 1, 2, 3, or 4',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Email Address
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'Enter email address',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: addStudent,
                child: const Text('Add Student'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
