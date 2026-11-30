import 'package:flutter/foundation.dart';

import '../models/enrollment.dart';
import '../repositories/enrollment_repository.dart';

class EnrollmentViewModel extends ChangeNotifier {
  final _repo = EnrollmentRepository();

  List<Enrollment> enrollments = [];
  bool isLoading = false;
  String? error;

  /// The full enrollment workflow — returns the result so the screen
  /// can show either "Enrollment successful!" or the rule-violation message.
  Future<EnrollmentResult> enroll({
    required int studentId,
    required int subjectId,
    required int scheduleId,
  }) async {
    return _repo.enroll(
      studentId: studentId,
      subjectId: subjectId,
      scheduleId: scheduleId,
    );
  }

  Future<void> loadByStudent(int studentId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      enrollments = await _repo.getByStudent(studentId);
    } catch (e) {
      error = 'Failed to load enrollments: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> drop(int enrollmentId) async {
    try {
      await _repo.drop(enrollmentId);
      return true;
    } catch (e) {
      error = '$e';
      notifyListeners();
      return false;
    }
  }
}