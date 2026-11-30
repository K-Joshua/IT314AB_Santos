import 'package:flutter/foundation.dart';

import '../models/grade.dart';
import '../repositories/grade_repository.dart';

class GradeViewModel extends ChangeNotifier {
  final _repo = GradeRepository();

  List<Grade> grades = [];
  bool isLoading = false;
  String? error;

  Future<String?> create(Grade g) async => _repo.create(g);

  Future<void> loadByStudent(int studentId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      grades = await _repo.getByStudent(studentId);
    } catch (e) {
      error = 'Failed to load grades: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> update(Grade g) async {
    try {
      await _repo.update(g);
      return true;
    } catch (e) {
      error = '$e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(int gradeId) async {
    try {
      await _repo.delete(gradeId);
      return true;
    } catch (e) {
      error = '$e';
      notifyListeners();
      return false;
    }
  }
}