class Schedule {
  final int? scheduleId;
  final int subjectId;      
  final String dayOfWeek;   
  final String startTime;    
  final String endTime;     
  final String room;
  final int slotCapacity;   

  Schedule({
    this.scheduleId,
    required this.subjectId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.slotCapacity,
  });

  factory Schedule.fromRow(Map<String, dynamic> r) => Schedule(
        scheduleId: r['schedule_id'] as int,
        subjectId: r['subject_id'] as int,
        dayOfWeek: r['day_of_week'] as String,
        startTime: r['start_time'].toString(),
        endTime: r['end_time'].toString(),
        room: r['room'] as String,
        slotCapacity: (r['slot_capacity'] as num).toInt(),
      );

  Map<String, dynamic> toRow() => {
        if (scheduleId != null) 'schedule_id': scheduleId,
        'subject_id': subjectId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'room': room,
        'slot_capacity': slotCapacity,
      };
}