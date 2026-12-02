class CourseEnrollment {
  const CourseEnrollment({
    required this.courseId,
    required this.groupId,
    this.courseName = '',
    this.groupNumber = '',
    this.professorId = '',
    this.professor = '',
    this.schedule = '',
  });

  final String courseId;
  final String groupId;
  final String courseName;
  final String groupNumber;
  final String professorId;
  final String professor;
  final String schedule;

  factory CourseEnrollment.fromMatriculaJson(Map<String, dynamic> json) {
    return CourseEnrollment(
      courseId: _requiredString(json, 'cursoCode'),
      groupId: _requiredString(json, 'grupoCode'),
    );
  }

  CourseEnrollment withGroup(Map<String, dynamic> json) {
    return copyWith(
      groupNumber: _text(json['numeroGrupo']),
      professorId: _text(json['profesorID']),
      schedule: _text(json['horario']),
    );
  }

  CourseEnrollment withCourse(Map<String, dynamic> json) {
    return copyWith(courseName: _text(json['nombre']));
  }

  String get displayName {
    if (courseName.isNotEmpty) {
      return courseName;
    }
    return 'Curso $courseId';
  }

  CourseEnrollment copyWith({
    String? courseName,
    String? groupNumber,
    String? professorId,
    String? professor,
    String? schedule,
  }) {
    return CourseEnrollment(
      courseId: courseId,
      groupId: groupId,
      courseName: courseName ?? this.courseName,
      groupNumber: groupNumber ?? this.groupNumber,
      professorId: professorId ?? this.professorId,
      professor: professor ?? this.professor,
      schedule: schedule ?? this.schedule,
    );
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('La respuesta no contiene un valor valido para $key');
  }
  return value;
}

String _text(dynamic value) {
  if (value is String) {
    return value.trim();
  }
  if (value is num) {
    return value.toString();
  }
  return '';
}
