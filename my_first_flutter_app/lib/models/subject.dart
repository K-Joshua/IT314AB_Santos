class Subject {
  final int? subjectId;
  final String subjectCode;   
  final String subjectName;
  final int units;            
  final String? description;  

  Subject({
    this.subjectId,
    required this.subjectCode,
    required this.subjectName,
    required this.units,
    this.description,
  });

  factory Subject.fromRow(Map<String, dynamic> r) => Subject(
        subjectId: r['subject_id'] as int,
        subjectCode: r['subject_code'] as String,
        subjectName: r['subject_name'] as String,
        units: (r['units'] as num).toInt(),
        description: r['description'] as String?,
      );

  Map<String, dynamic> toRow() => {
        if (subjectId != null) 'subject_id': subjectId,
        'subject_code': subjectCode,
        'subject_name': subjectName,
        'units': units,
        'description': description,
      };
}