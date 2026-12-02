class Child {
  const Child({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.className,
    this.firstNameAr,
    this.lastNameAr,
    this.classNameAr,
    this.attendanceStatus,
  });

  final String id, firstName, lastName, className;
  final String? firstNameAr, lastNameAr, classNameAr;
  final ChildAttendanceStatus? attendanceStatus;
  String get fullName => '$firstName $lastName';

  String firstNameFor(String languageCode) =>
      languageCode == 'ar' ? firstNameAr ?? firstName : firstName;

  String fullNameFor(String languageCode) {
    if (languageCode != 'ar' || firstNameAr == null || lastNameAr == null) {
      return fullName;
    }
    return '$firstNameAr $lastNameAr';
  }

  String classNameFor(String languageCode) =>
      languageCode == 'ar' ? classNameAr ?? className : className;

  factory Child.fromJson(Map<String, dynamic> j) => Child(
        id: j['id'].toString(),
        firstName: j['firstName'] as String,
        lastName: j['lastName'] as String,
        className: (j['className'] ?? '') as String,
        firstNameAr: j['firstNameAr'] as String?,
        lastNameAr: j['lastNameAr'] as String?,
        classNameAr: j['classNameAr'] as String?,
      );
}

enum ChildAttendanceStatus { present, notArrived, absent }
