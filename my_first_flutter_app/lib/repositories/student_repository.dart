import 'package:postgres/postgres.dart';

import '../core/db_connection.dart';
import '../models/student.dart';

class StudentRepository {
  // get all
  Future<List<Student>> getAll() async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      'SELECT * FROM student ORDER BY last_name, first_name',
    );
    return rs.map((row) => Student.fromRow(row.toColumnMap())).toList();
  }
  //post
  Future<Student> create(Student s) async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      Sql.named(
        'INSERT INTO student '
        '(student_number, first_name, last_name, email, course, year_level, contact_number) '
        'VALUES (@sn, @fn, @ln, @em, @co, @yl, @cn) '
        'RETURNING *',
      ),
      parameters: {
        'sn': s.studentNumber,
        'fn': s.firstName,
        'ln': s.lastName,
        'em': s.email,
        'co': s.course,
        'yl': s.yearLevel,
        'cn': s.contactNumber,
      },
    );

    return Student.fromRow(rs.first.toColumnMap());
  }
  //update 
  Future<void> update(Student s) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named(
        'UPDATE student SET '
        'student_number = @sn, '
        'first_name     = @fn, '
        'last_name      = @ln, '
        'email          = @em, '
        'course         = @co, '
        'year_level     = @yl, '
        'contact_number = @cn '
        'WHERE student_id = @id',
      ),
      parameters: {
        'sn': s.studentNumber,
        'fn': s.firstName,
        'ln': s.lastName,
        'em': s.email,
        'co': s.course,
        'yl': s.yearLevel,
        'cn': s.contactNumber,
        'id': s.studentId,
      },
    );
  }
  //delete
  Future<void> delete(int studentId) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named('DELETE FROM student WHERE student_id = @id'),
      parameters: {'id': studentId},
    );
  }
}