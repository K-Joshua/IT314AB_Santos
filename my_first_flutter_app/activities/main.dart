
import 'package:flutter/material.dart';

import 'screens/student_list_screen.dart';
import 'screens/student_details_screen.dart';
import 'screens/add_student_screen.dart';
import 'model/student.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Directory',

      initialRoute: '/student-list',

      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case '/student-list':
            return MaterialPageRoute<void>(
              builder: (context) => const Profiles(),
              settings: settings,
            );

          case '/student-details':
            final student = settings.arguments as Profile;

            return MaterialPageRoute<void>(
              builder: (context) => StudentDetailsScreen(
                student: student,
              ),
              settings: settings,
            );

          case '/add-student':
            final existingIds =
                (settings.arguments as List<String>?) ?? const <String>[];

            return MaterialPageRoute<Student>(
              builder: (context) => AddStudentScreen(
                existingStudentIds: existingIds,
              ),
              settings: settings,
            );

          default:
            return null;
        }
      },
    );
  }
}
