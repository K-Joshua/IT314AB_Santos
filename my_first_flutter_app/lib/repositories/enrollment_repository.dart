import 'package:postgres/postgres.dart';

import '../core/db_connection.dart';
import '../models/enrollment.dart';

/// Result wrapper so the ViewModel can show success/error
/// without catching exceptions for normal business-rule failures.
class EnrollmentResult {
  final bool success;
  final String message;
  final Enrollment? enrollment;

  EnrollmentResult(this.success, this.message, [this.enrollment]);
}

class EnrollmentRepository {
  // post enroll
  // 1. duplicate check  2. schedule conflict  3. slot capacity
  Future<EnrollmentResult> enroll({
    required int studentId,
    required int subjectId,
    required int scheduleId,
  }) async {
    final conn = await DbConnection.instance.connection;

    // no dup validation
    final dup = await conn.execute(
      Sql.named(
        'SELECT 1 FROM enrollment '
        'WHERE student_id = @s AND subject_id = @sub LIMIT 1',
      ),
      parameters: {'s': studentId, 'sub': subjectId},
    );
    if (dup.isNotEmpty) {
      return EnrollmentResult(
        false,
        'This student is already enrolled in that subject.',
      );
    }

    // Same student, same day, overlapping time window -> in short acid
    final conflict = await conn.execute(
      Sql.named('''
        SELECT 1
        FROM enrollment e
        JOIN schedule s1 ON s1.schedule_id = e.schedule_id
        JOIN schedule s2 ON s2.schedule_id = @sid
        WHERE e.student_id = @s
          AND e.status = 'Enrolled'
          AND s1.day_of_week = s2.day_of_week
          AND s1.start_time < s2.end_time
          AND s1.end_time   > s2.start_time
        LIMIT 1
      '''),
      parameters: {'s': studentId, 'sid': scheduleId},
    );
    if (conflict.isNotEmpty) {
      return EnrollmentResult(
        false,
        'Schedule conflict: the student already has a class at that time.',
      );
    }

    // check slot capacity
    final capRow = await conn.execute(
      Sql.named(
        'SELECT slot_capacity FROM schedule WHERE schedule_id = @sid',
      ),
      parameters: {'sid': scheduleId},
    );
    if (capRow.isEmpty) {
      return EnrollmentResult(false, 'Schedule not found.');
    }
    final cap = (capRow.first.toColumnMap()['slot_capacity'] as num).toInt();

    final cntRow = await conn.execute(
      Sql.named(
        "SELECT COUNT(*) AS c FROM enrollment "
        "WHERE schedule_id = @sid AND status = 'Enrolled'",
      ),
      parameters: {'sid': scheduleId},
    );
    final taken = (cntRow.first.toColumnMap()['c'] as num).toInt();

    if (taken >= cap) {
      return EnrollmentResult(
        false,
        'Schedule is full ($taken / $cap slots taken).',
      );
    }

    //if all pass insert dayun
    final rs = await conn.execute(
      Sql.named(
        "INSERT INTO enrollment "
        "(student_id, subject_id, schedule_id, status) "
        "VALUES (@s, @sub, @sid, 'Enrolled') "
        "RETURNING *",
      ),
      parameters: {'s': studentId, 'sub': subjectId, 'sid': scheduleId},
    );

    return EnrollmentResult(
      true,
      'Enrollment successful!',
      Enrollment.fromRow(rs.first.toColumnMap()),
    );
  }

// get by student id
  Future<List<Enrollment>> getByStudent(int studentId) async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      Sql.named(
        'SELECT * FROM enrollment '
        'WHERE student_id = @s '
        'ORDER BY enrolled_at DESC',
      ),
      parameters: {'s': studentId},
    );

    return rs.map((row) => Enrollment.fromRow(row.toColumnMap())).toList();
  }

// update by id to drop
  Future<void> drop(int enrollmentId) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named(
        "UPDATE enrollment SET status = 'Dropped' "
        'WHERE enrollment_id = @id',
      ),
      parameters: {'id': enrollmentId},
    );
  }
}