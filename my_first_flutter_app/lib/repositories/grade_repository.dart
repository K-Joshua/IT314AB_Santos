import 'package:postgres/postgres.dart';

import '../core/db_connection.dart';
import '../models/grade.dart';

/// Repository for the `grade` table.
class GradeRepository {

  // post
  // Rule: enrollment must exist AND be 'Enrolled' AND have no grade yet
  Future<String?> create(Grade g) async {
    final conn = await DbConnection.instance.connection;

    // enroll must active
    final enRow = await conn.execute(
      Sql.named(
        'SELECT status FROM enrollment WHERE enrollment_id = @id',
      ),
      parameters: {'id': g.enrollmentId},
    );
    if (enRow.isEmpty) {
      return 'Enrollment does not exist.';
    }
    if (enRow.first.toColumnMap()['status'] != 'Enrolled') {
      return 'Cannot grade a dropped enrollment.';
    }

    // one grade per enroll
    final dup = await conn.execute(
      Sql.named(
        'SELECT 1 FROM grade WHERE enrollment_id = @id',
      ),
      parameters: {'id': g.enrollmentId},
    );
    if (dup.isNotEmpty) {
      return 'This enrollment already has a grade.';
    }

    // i passed insert
    await conn.execute(
      Sql.named(
        'INSERT INTO grade (enrollment_id, grade_value, remarks) '
        'VALUES (@e, @v, @r)',
      ),
      parameters: {
        'e': g.enrollmentId,
        'v': g.gradeValue,
        'r': g.remarks,
      },
    );

    return null; // null = success
  }

//get by studentid
  Future<List<Grade>> getByStudent(int studentId) async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      Sql.named('''
        SELECT g.*
        FROM grade g
        JOIN enrollment e ON e.enrollment_id = g.enrollment_id
        WHERE e.student_id = @s
        ORDER BY g.date_recorded DESC
      '''),
      parameters: {'s': studentId},
    );

    return rs.map((row) => Grade.fromRow(row.toColumnMap())).toList();
  }

//update
  Future<void> update(Grade g) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named(
        'UPDATE grade SET '
        'grade_value = @v, '
        'remarks     = @r '
        'WHERE grade_id = @id',
      ),
      parameters: {
        'v': g.gradeValue,
        'r': g.remarks,
        'id': g.gradeId,
      },
    );
  }

//delete
  Future<void> delete(int gradeId) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named('DELETE FROM grade WHERE grade_id = @id'),
      parameters: {'id': gradeId},
    );
  }
}