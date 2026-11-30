class Grade {
  final int? gradeId;
  final int enrollmentId;  
  final double gradeValue;  
  final String? remarks;    
  final DateTime? dateRecorded;

  Grade({
    this.gradeId,
    required this.enrollmentId,
    required this.gradeValue,
    this.remarks,
    this.dateRecorded,
  });

  factory Grade.fromRow(Map<String, dynamic> r) => Grade(
        gradeId: r['grade_id'] as int,
        enrollmentId: r['enrollment_id'] as int,
        gradeValue: (r['grade_value'] as num).toDouble(),
        remarks: r['remarks'] as String?,
        dateRecorded: r['date_recorded'] as DateTime?,
      );

  Map<String, dynamic> toRow() => {
        if (gradeId != null) 'grade_id': gradeId,
        'enrollment_id': enrollmentId,
        'grade_value': gradeValue,
        'remarks': remarks,
      };
}