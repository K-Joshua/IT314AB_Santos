class Student {
  final String studentId;
  final String fullName;
  final String course;
  final String yearLevel;
  final String email;

  final int? age;
  final String? hobby;
  final double? height;
  final bool? isStudent;
  final int? color;
  final String? picture;
  final String? favoriteSubject;
  final bool isNotHidden;

  Student({
    required this.studentId,
    required this.fullName,
    required this.course,
    required this.yearLevel,
    required this.email,
    this.age,
    this.hobby,
    this.height,
    this.isStudent = true,
    this.color = 0xFF315C8C,
    this.picture = 'assets/vincent.jpg',
    this.favoriteSubject,
    this.isNotHidden = true,
  });

  // i convert ang student ngadto sa map para ma save
  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'fullName': fullName,
      'course': course,
      'yearLevel': yearLevel,
      'email': email,
      'age': age,
      'hobby': hobby,
      'height': height,
      'isStudent': isStudent,
      'color': color,
      'picture': picture,
      'favoriteSubject': favoriteSubject,
      'isNotHidden': isNotHidden,
    };
  }

  // kuhaon nako ang saved data unya himuon balik nga Student
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      studentId: json['studentId'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      course: json['course'] as String? ?? '',
      yearLevel: json['yearLevel'] as String? ?? '',
      email: json['email'] as String? ?? '',
      age: (json['age'] as num?)?.toInt(),
      hobby: json['hobby'] as String?,
      height: (json['height'] as num?)?.toDouble(),
      isStudent: json['isStudent'] as bool? ?? true,
      color: json['color'] as int? ?? 0xFF315C8C,
      picture: json['picture'] as String? ?? 'assets/vincent.jpg',
      favoriteSubject: json['favoriteSubject'] as String?,
      isNotHidden: json['isNotHidden'] as bool? ?? true,
    );
  }
}