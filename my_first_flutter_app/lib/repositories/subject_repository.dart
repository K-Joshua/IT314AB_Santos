import 'package:postgres/postgres.dart';

import '../core/db_connection.dart';
import '../models/subject.dart';

class SubjectRepository {
// get all
  Future<List<Subject>> getAll() async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      'SELECT * FROM subject ORDER BY subject_code',
    );

    return rs.map((row) => Subject.fromRow(row.toColumnMap())).toList();
  }

// post
  Future<Subject> create(Subject s) async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      Sql.named(
        'INSERT INTO subject '
        '(subject_code, subject_name, units, description) '
        'VALUES (@sc, @sn, @u, @d) '
        'RETURNING *',
      ),
      parameters: {
        'sc': s.subjectCode,
        'sn': s.subjectName,
        'u': s.units,
        'd': s.description,   // may be null — driver sends SQL NULL
      },
    );

    return Subject.fromRow(rs.first.toColumnMap());
  }

//updae
  Future<void> update(Subject s) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named(
        'UPDATE subject SET '
        'subject_code = @sc, '
        'subject_name = @sn, '
        'units        = @u, '
        'description  = @d '
        'WHERE subject_id = @id',
      ),
      parameters: {
        'sc': s.subjectCode,
        'sn': s.subjectName,
        'u': s.units,
        'd': s.description,
        'id': s.subjectId,
      },
    );
  }

// delete
  Future<void> delete(int subjectId) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named('DELETE FROM subject WHERE subject_id = @id'),
      parameters: {'id': subjectId},
    );
  }
}