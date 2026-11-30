import 'package:flutter/foundation.dart';

import '../models/student.dart';
import '../repositories/student_repository.dart';

class StudentViewModel extends ChangeNotifier {
  final _repo = StudentRepository();

  List<Student> students = [];
  bool isLoading = false;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      students = await _repo.getAll();
    } catch (e) {
      error = 'Failed to load students: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> create(Student s) async {
    try {
      await _repo.create(s);
      await load();
      return true;
    } catch (e) {
      error = '$e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> update(Student s) async {
    try {
      await _repo.update(s);
      await load();
      return true;
    } catch (e) {
      error = '$e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await _repo.delete(id);
      await load();
      return true;
    } catch (e) {
      error = '$e';
      notifyListeners();
      return false;
    }
  }
}