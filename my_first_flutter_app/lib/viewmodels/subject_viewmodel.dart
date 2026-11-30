import 'package:flutter/foundation.dart';

import '../models/subject.dart';
import '../repositories/subject_repository.dart';

class SubjectViewModel extends ChangeNotifier {
  final _repo = SubjectRepository();

  List<Subject> subjects = [];
  bool isLoading = false;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      subjects = await _repo.getAll();
    } catch (e) {
      error = 'Failed to load subjects: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> create(Subject s) async {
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

  Future<bool> update(Subject s) async {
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