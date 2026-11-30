class Enrollment {
  final int? enrollmentId;
  final int studentId;     
  final int subjectId;     
  final int scheduleId;    
  final DateTime? enrolledAt;
  final String status;     

  Enrollment({
    this.enrollmentId,
    required this.studentId,
    required this.subjectId,
    required this.scheduleId,
    this.enrolledAt,
    this.status = 'Enrolled',
  });

  factory Enrollment.fromRow(Map<String, dynamic> r) => Enrollment(
        enrollmentId: r['enrollment_id'] as int,
        studentId: r['student_id'] as int,
        subjectId: r['subject_id'] as int,
        scheduleId: r['schedule_id'] as int,
        enrolledAt: r['enrolled_at'] as DateTime?,
        status: r['status'] as String,
      );

  Map<String, dynamic> toRow() => {
        if (enrollmentId != null) 'enrollment_id': enrollmentId,
        'student_id': studentId,
        'subject_id': subjectId,
        'schedule_id': scheduleId,
        'status': status,
      };
}