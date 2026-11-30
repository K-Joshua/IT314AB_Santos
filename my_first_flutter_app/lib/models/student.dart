class Student {
  final int? studentId;          
  final String studentNumber;    
  final String firstName;
  final String lastName;
  final String email;            
  final String course;
  final int yearLevel;          
  final String? contactNumber;  
  final DateTime? createdAt;    

  Student({
    this.studentId,
    required this.studentNumber,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.course,
    required this.yearLevel,
    this.contactNumber,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  factory Student.fromRow(Map<String, dynamic> r) => Student(
        studentId: r['student_id'] as int,
        studentNumber: r['student_number'] as String,
        firstName: r['first_name'] as String,
        lastName: r['last_name'] as String,
        email: r['email'] as String,
        course: r['course'] as String,
        yearLevel: (r['year_level'] as num).toInt(),
        contactNumber: r['contact_number'] as String?,
        createdAt: r['created_at'] as DateTime?,
      );

  Map<String, dynamic> toRow() => {
        if (studentId != null) 'student_id': studentId,
        'student_number': studentNumber,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'course': course,
        'year_level': yearLevel,
        'contact_number': contactNumber,
      };
}