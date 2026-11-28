class GradeItem {
  const GradeItem({required this.name, required this.percentage, this.grade});

  final String name;
  final double percentage;
  final double? grade;
}

class CourseGrades {
  const CourseGrades({required this.items});

  final List<GradeItem> items;

  bool get hasBreakdown => items.isNotEmpty;

  bool get hasGrades => items.any((item) => item.grade != null);

  double get average {
    var total = 0.0;
    for (final item in items) {
      final grade = item.grade;
      if (grade != null) {
        total += grade * item.percentage / 100;
      }
    }
    return (total * 100).round() / 100;
  }

  factory CourseGrades.fromJson({
    required List<Map<String, dynamic>> breakdown,
    required List<Map<String, dynamic>> grades,
  }) {
    final gradeByRubric = <String, double>{};
    for (final grade in grades) {
      gradeByRubric[_requiredString(grade, 'rubroID').toLowerCase()] =
          _requiredNumber(grade, 'nota');
    }

    return CourseGrades(
      items: [
        for (final rubric in breakdown)
          GradeItem(
            name: _requiredString(rubric, 'nombreRubro'),
            percentage: _requiredNumber(rubric, 'porcentaje'),
            grade:
                gradeByRubric[_requiredString(rubric, 'rubroID').toLowerCase()],
          ),
      ],
    );
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.courseCode,
    required this.courseName,
    required this.average,
  });

  final String courseCode;
  final String courseName;
  final double average;

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    final code = _requiredString(json, 'codigoCurso');
    final name = json['nombreCurso'];
    return HistoryEntry(
      courseCode: code,
      courseName: name is String && name.trim().isNotEmpty ? name.trim() : code,
      average: _requiredNumber(json, 'promedio'),
    );
  }
}

String formatNumber(double value) {
  var text = value.toStringAsFixed(2);
  if (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  if (text.endsWith('0')) {
    text = text.substring(0, text.length - 2);
  }
  return text;
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('La respuesta no contiene un valor valido para $key');
  }
  return value;
}

double _requiredNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! num) {
    throw FormatException('La respuesta no contiene un valor valido para $key');
  }
  return value.toDouble();
}
