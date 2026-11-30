import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/db_connection.dart';
import 'models/student.dart';
import 'models/subject.dart';
import 'models/schedule.dart';
import 'models/enrollment.dart';
import 'models/grade.dart';
import 'screens/student_list_screen.dart';
import 'screens/add_student_screen.dart';
import 'screens/edit_student_screen.dart';
import 'screens/student_details_screen.dart';
import 'screens/subject_form_screen.dart';
import 'screens/schedule_form_screen.dart';
import 'screens/enroll_screen.dart';
import 'screens/grade_form_screen.dart';
import 'viewmodels/student_viewmodel.dart';
import 'viewmodels/subject_viewmodel.dart';
import 'viewmodels/schedule_viewmodel.dart';
import 'viewmodels/enrollment_viewmodel.dart';
import 'viewmodels/grade_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbOk = await DbConnection.instance.testConnection();

  runApp(MainApp(dbConnected: dbOk));
}

class MainApp extends StatelessWidget {
  final bool dbConnected;

  const MainApp({super.key, required this.dbConnected});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StudentViewModel()),
        ChangeNotifierProvider(create: (_) => SubjectViewModel()),
        ChangeNotifierProvider(create: (_) => ScheduleViewModel()),
        ChangeNotifierProvider(create: (_) => EnrollmentViewModel()),
        ChangeNotifierProvider(create: (_) => GradeViewModel()),
      ],
      child: MaterialApp(
        title: 'Enrollment System',
        debugShowCheckedModeBanner: false,
        home: const _StartupWrapper(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/add-student':
              return MaterialPageRoute<bool>(
                builder: (_) => const AddStudentScreen(),
                settings: settings,
              );

            case '/edit-student':
              final student = settings.arguments as Student;
              return MaterialPageRoute<bool>(
                builder: (_) => EditStudentScreen(student: student),
                settings: settings,
              );

            case '/student-details':
              final student = settings.arguments as Student;
              return MaterialPageRoute<void>(
                builder: (_) => StudentDetailsScreen(student: student),
                settings: settings,
              );

            case '/subject-form':
              final subject = settings.arguments as Subject?;
              return MaterialPageRoute<bool>(
                builder: (_) => SubjectFormScreen(subject: subject),
                settings: settings,
              );

            case '/schedule-form':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute<bool>(
                builder: (_) => ScheduleFormScreen(
                  subject: args['subject'] as Subject,
                  schedule: args['schedule'] as Schedule?,
                ),
                settings: settings,
              );

            case '/enroll':
              final student = settings.arguments as Student;
              return MaterialPageRoute<bool>(
                builder: (_) => EnrollScreen(student: student),
                settings: settings,
              );

            case '/grade-form':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute<bool>(
                builder: (_) => GradeFormScreen(
                  enrollment: args['enrollment'] as Enrollment,
                  grade: args['grade'] as Grade?,
                ),
                settings: settings,
              );

            default:
              return null;
          }
        },
      ),
    );
  }
}

/// Wraps the home screen so it can show a SnackBar for the DB test
/// after the first frame.
class _StartupWrapper extends StatefulWidget {
  const _StartupWrapper();

  @override
  State<_StartupWrapper> createState() => _StartupWrapperState();
}

class _StartupWrapperState extends State<_StartupWrapper> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final connected = context.findAncestorWidgetOfExactType<MainApp>()?.dbConnected ?? false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(connected
              ? 'Connected to Neon database.'
              : 'Failed to connect to database. Check db_config.dart and your network.'),
          backgroundColor: connected ? Colors.green : Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const StudentListScreen();
}