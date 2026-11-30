import 'package:flutter/foundation.dart';

import '../models/schedule.dart';
import '../repositories/schedule_repository.dart';

class ScheduleViewModel extends ChangeNotifier {
  final _repo = ScheduleRepository();

  List<Schedule> schedules = [];
  bool isLoading = false;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      schedules = await _repo.getAll();
    } catch (e) {
      error = 'Failed to load schedules: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Called when the Enroll screen filters schedules by subject.
  Future<List<Schedule>> loadBySubject(int subjectId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      schedules = await _repo.getBySubject(subjectId);
      return schedules;
    } catch (e) {
      error = 'Failed to load schedules: $e';
      return [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> create(Schedule s) async {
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

  Future<bool> update(Schedule s) async {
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