import 'package:postgres/postgres.dart';

import '../core/db_connection.dart';
import '../models/schedule.dart';

/// Repository for the `schedule` table.
class ScheduleRepository {

// 1 sub byid
  Future<List<Schedule>> getBySubject(int subjectId) async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      Sql.named(
        'SELECT * FROM schedule '
        'WHERE subject_id = @sid '
        'ORDER BY day_of_week, start_time',
      ),
      parameters: {'sid': subjectId},
    );

    return rs.map((row) => Schedule.fromRow(row.toColumnMap())).toList();
  }

//getaall
  Future<List<Schedule>> getAll() async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      'SELECT * FROM schedule ORDER BY day_of_week, start_time',
    );

    return rs.map((row) => Schedule.fromRow(row.toColumnMap())).toList();
  }

//post
  Future<Schedule> create(Schedule s) async {
    final conn = await DbConnection.instance.connection;

    final rs = await conn.execute(
      Sql.named(
        'INSERT INTO schedule '
        '(subject_id, day_of_week, start_time, end_time, room, slot_capacity) '
        'VALUES (@sid, @d, @st, @et, @r, @cap) '
        'RETURNING *',
      ),
      parameters: {
        'sid': s.subjectId,
        'd': s.dayOfWeek,
        'st': s.startTime,
        'et': s.endTime,
        'r': s.room,
        'cap': s.slotCapacity,
      },
    );

    return Schedule.fromRow(rs.first.toColumnMap());
  }

// update
  Future<void> update(Schedule s) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named(
        'UPDATE schedule SET '
        'subject_id    = @sid, '
        'day_of_week   = @d, '
        'start_time    = @st, '
        'end_time      = @et, '
        'room          = @r, '
        'slot_capacity = @cap '
        'WHERE schedule_id = @id',
      ),
      parameters: {
        'sid': s.subjectId,
        'd': s.dayOfWeek,
        'st': s.startTime,
        'et': s.endTime,
        'r': s.room,
        'cap': s.slotCapacity,
        'id': s.scheduleId,
      },
    );
  }

//delete
  Future<void> delete(int scheduleId) async {
    final conn = await DbConnection.instance.connection;

    await conn.execute(
      Sql.named('DELETE FROM schedule WHERE schedule_id = @id'),
      parameters: {'id': scheduleId},
    );
  }
}