import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_session.dart';
import '../models/registros_curso.dart';
import '../models/dashboard_records.dart';
import '../models/registros_notas.dart';
import 'gateway_client.dart';

class CoursesLoadResult {
  const CoursesLoadResult({
    required this.period,
    required this.courses,
    this.auditWarning,
  });

  final AcademicPeriod? period;
  final List<CourseEnrollment> courses;
  final String? auditWarning;
}

class CoursesService {
  CoursesService({
    required GatewayClient gatewayClient,
    required AuthSession session,
  }) : _gatewayClient = gatewayClient,
       _session = session;

  final GatewayClient _gatewayClient;
  final AuthSession _session;
  String? _identificationCache;

  static const _usuarioRoute = 'gateway/admin/usuario';
  static const _periodoRoute = 'gateway/academic/periodo';
  static const _grupoRoute = 'gateway/academic/grupo';
  static const _cursoRoute = 'gateway/academic/curso';
  static const _profesorRoute = 'gateway/academic/profesor';
  static const _matriculaRoute = 'gateway/enrollment/matricula';
  static const _expedienteRoute = 'gateway/enrollment/expediente';
  static const _notasRoute = 'gateway/grades/notas';
  static const _historialRoute = 'gateway/grades/historial';
  static const _bitacoraRoute = 'gateway/admin/bitacora';

  static String describeError(Object error) {
    if (error is GatewayException) {
      return error.message;
    }
    if (error is FormatException) {
      return 'La respuesta del servicio no es valida: ${error.message}';
    }
    return 'Ocurrio un error inesperado Intente de nuevo';
  }

  Future<CoursesLoadResult> loadCurrentCourses() async {
    final identification = await _loadIdentification();
    final period = await _loadCurrentPeriod();
    final courses = period == null
        ? <CourseEnrollment>[]
        : await _loadCourses(identification, period);

    final warning = await _registerAudit(
      'El usuario consulta sus cursos del periodo actual',
    );
    return CoursesLoadResult(
      period: period,
      courses: courses,
      auditWarning: warning,
    );
  }

  Future<CourseGrades> loadGrades(CourseEnrollment course) async {
    final identification = await _loadIdentification();
    final responses = await Future.wait([
      _gatewayClient.getAuthenticated(
        '$_notasRoute/obtenerdesglose',
        queryParameters: {'grupoCode': course.groupId},
      ),
      _gatewayClient.getAuthenticated(
        '$_notasRoute/obtenernotas',
        queryParameters: {
          'identificacion': identification,
          'grupoCode': course.groupId,
        },
      ),
    ]);

    return CourseGrades.fromJson(
      breakdown: _decodeArray(responses[0], expectedStatusCode: 200),
      grades: _decodeArray(responses[1], expectedStatusCode: 200),
    );
  }

  Future<List<HistoryEntry>> loadHistory() async {
    final identification = await _loadIdentification();

    final expedienteResponse = await _gatewayClient.getAuthenticated(
      '$_expedienteRoute/$identification',
    );
    final expediente = _decodeObject(
      expedienteResponse,
      expectedStatusCode: 200,
    );
    final type = expediente['tipoIdentificacion'];
    if (type is! String || type.isEmpty) {
      throw const FormatException(
        'El expediente no contiene el tipo de identificacion',
      );
    }

    final response = await _gatewayClient.getAuthenticated(
      _historialRoute,
      queryParameters: {
        'tipoIdentificacion': type,
        'identificacion': identification,
      },
    );
    return _decodeArray(
      response,
      expectedStatusCode: 200,
    ).map(HistoryEntry.fromJson).toList();
  }

  Future<void> registerDetailConsult(CourseEnrollment course) async {
    try {
      await _registerAudit(
        'El usuario consulta el detalle del curso ${course.displayName}',
      );
    } on GatewayException {
      return;
    }
  }

  Future<String> _loadIdentification() async {
    final cached = _identificationCache;
    if (cached != null) {
      return cached;
    }

    final response = await _gatewayClient.getAuthenticated(
      '$_usuarioRoute/${_session.email}',
    );
    final profile = StudentProfile.fromJson(
      _decodeObject(response, expectedStatusCode: 200),
    );
    _identificationCache = profile.identification;
    return profile.identification;
  }

  Future<AcademicPeriod?> _loadCurrentPeriod() async {
    final response = await _gatewayClient.getAuthenticated(_periodoRoute);
    final records = _decodeArray(
      response,
      expectedStatusCode: 200,
    ).map(AcademicPeriod.fromJson).toList();
    final now = DateTime.now();
    final currentPeriods =
        records
            .where(
              (period) =>
                  !now.isBefore(period.startDate) &&
                  !now.isAfter(period.endDate),
            )
            .toList()
          ..sort((left, right) => right.startDate.compareTo(left.startDate));

    return currentPeriods.isEmpty ? null : currentPeriods.first;
  }

  Future<List<CourseEnrollment>> _loadCourses(
    String identification,
    AcademicPeriod period,
  ) async {
    final response = await _gatewayClient.getAuthenticated(
      _matriculaRoute,
      queryParameters: {'identificacion': identification},
    );
    final base = _decodeArray(response, expectedStatusCode: 200)
        .where(
          (record) =>
              record['periodoID']?.toString().toLowerCase() ==
              period.id.toLowerCase(),
        )
        .map(CourseEnrollment.fromMatriculaJson)
        .toList();

    final professorNames = <String, Future<String>>{};
    final courses = await Future.wait(
      base.map((course) => _enrich(course, professorNames)),
    );
    courses.sort(
      (left, right) => left.displayName.toLowerCase().compareTo(
        right.displayName.toLowerCase(),
      ),
    );
    return courses;
  }

  Future<CourseEnrollment> _enrich(
    CourseEnrollment base,
    Map<String, Future<String>> professorNames,
  ) async {
    final results = await Future.wait([
      _tryGetObject('$_grupoRoute/${base.groupId}'),
      _tryGetObject('$_cursoRoute/${base.courseId}'),
    ]);

    var course = base;
    final group = results[0];
    final courseJson = results[1];
    if (group != null) {
      course = course.withGroup(group);
    }
    if (courseJson != null) {
      course = course.withCourse(courseJson);
    }

    final professorId = course.professorId;
    if (professorId.isNotEmpty) {
      final name = await professorNames.putIfAbsent(
        professorId,
        () => _loadProfessorName(professorId),
      );
      if (name.isNotEmpty) {
        course = course.copyWith(professor: name);
      }
    }
    return course;
  }

  Future<String> _loadProfessorName(String professorId) async {
    final json = await _tryGetObject('$_profesorRoute/$professorId');
    final name = json?['nombreCompleto'];
    return name is String ? name.trim() : '';
  }

  Future<Map<String, dynamic>?> _tryGetObject(String route) async {
    try {
      final response = await _gatewayClient.getAuthenticated(route);
      if (response.statusCode != 200) {
        return null;
      }
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on SessionExpiredException {
      rethrow;
    } on GatewayException {
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<String?> _registerAudit(String description) async {
    try {
      final response = await _gatewayClient.postAuthenticated(
        _bitacoraRoute,
        body: jsonEncode({'descripcion': description}),
      );
      if (response.statusCode != 201) {
        return 'No se pudo registrar la accion en Bitacoras (HTTP ${response.statusCode})';
      }
      return null;
    } on SessionExpiredException {
      rethrow;
    } on GatewayException catch (error) {
      return error.message;
    }
  }

  Map<String, dynamic> _decodeObject(
    http.Response response, {
    required int expectedStatusCode,
  }) {
    _ensureSuccessful(response, expectedStatusCode);
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('El Gateway devolvio un objeto invalido');
    }
    return decoded;
  }

  List<Map<String, dynamic>> _decodeArray(
    http.Response response, {
    required int expectedStatusCode,
  }) {
    _ensureSuccessful(response, expectedStatusCode);
    final decoded = jsonDecode(response.body);
    if (decoded is! List<dynamic>) {
      throw const FormatException('El Gateway devolvio una lista invalida');
    }
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('El Gateway devolvio un registro invalido');
      }
      return item;
    }).toList();
  }

  void _ensureSuccessful(http.Response response, int expectedStatusCode) {
    if (response.statusCode != expectedStatusCode) {
      throw GatewayException(
        _errorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }

  String _errorMessage(http.Response response) {
    final fallback =
        'La consulta al Gateway fallo (HTTP ${response.statusCode})';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['mensaje'] ?? decoded['message'];
        if (message is String && message.isNotEmpty) {
          return message;
        }
      }
      return fallback;
    } on FormatException {
      return fallback;
    }
  }
}
