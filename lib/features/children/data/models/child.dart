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
    firstName: _nameParts(j).$1,
    lastName: _nameParts(j).$2,
    className: (j['class'] ?? j['className'] ?? '').toString(),
    firstNameAr: j['firstNameAr'] as String?,
    lastNameAr: j['lastNameAr'] as String?,
    classNameAr: j['classNameAr'] as String?,
    attendanceStatus: _attendanceStatus(j['status'] ?? j['attendance_status']),
  );

  static (String, String) _nameParts(Map<String, dynamic> json) {
    final first = json['firstName']?.toString();
    final last = json['lastName']?.toString();
    if (first != null) return (first, last ?? '');
    final fullName = (json['name'] ?? '').toString().trim();
    final separator = fullName.indexOf(' ');
    if (separator < 0) return (fullName, '');
    return (
      fullName.substring(0, separator),
      fullName.substring(separator + 1).trim(),
    );
  }

  static ChildAttendanceStatus? _attendanceStatus(Object? value) =>
      switch (value?.toString().toLowerCase()) {
        'present' => ChildAttendanceStatus.present,
        'absent' => ChildAttendanceStatus.absent,
        'not_marked' ||
        'not marked' ||
        'notarrived' => ChildAttendanceStatus.notMarked,
        _ => null,
      };
}

enum ChildAttendanceStatus { present, notMarked, absent }
