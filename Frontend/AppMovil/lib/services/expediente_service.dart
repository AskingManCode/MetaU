import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_session.dart';
import '../models/dashboard_records.dart';
import '../models/expediente_records.dart';
import 'gateway_client.dart';

class ExpedienteLoadResult {
  const ExpedienteLoadResult({required this.record, this.auditWarning});

  final ExpedienteRecord record;
  final String? auditWarning;
}

class ExpedienteUpdateResult {
  const ExpedienteUpdateResult({required this.record, this.auditWarning});

  final ExpedienteRecord record;
  final String? auditWarning;
}

class ExpedienteService {
  ExpedienteService({
    required GatewayClient gatewayClient,
    required AuthSession session,
  }) : _gatewayClient = gatewayClient,
       _session = session;

  final GatewayClient _gatewayClient;
  final AuthSession _session;

  static const _usuarioRoute = 'gateway/admin/usuario';
  static const _expedienteRoute = 'gateway/enrollment/expediente';
  static const _locationRoute = 'gateway/location';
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

  Future<ExpedienteLoadResult> loadExpediente() async {
    final profileResponse = await _gatewayClient.getAuthenticated(
      '$_usuarioRoute/${_session.email}',
    );
    final profile = StudentProfile.fromJson(
      _decodeObject(profileResponse, expectedStatusCode: 200),
    );

    final response = await _gatewayClient.getAuthenticated(
      '$_expedienteRoute/${profile.identification}',
    );
    final record = await _withAddressNames(
      ExpedienteRecord.fromJson(
        _decodeObject(response, expectedStatusCode: 200),
      ),
    );

    final warning = await _registerAudit('El usuario consulta su expediente');
    return ExpedienteLoadResult(record: record, auditWarning: warning);
  }

  Future<ExpedienteUpdateResult> updateExpediente({
    required ExpedienteRecord previous,
    required List<String> phones,
    required AddressOption province,
    required AddressOption canton,
    required AddressOption district,
    required String otherAddress,
  }) async {
    final updated = previous.copyWith(
      phones: phones,
      provinceId: province.value,
      cantonId: canton.value,
      districtId: district.value,
      otherAddress: otherAddress,
      provinceName: province.label,
      cantonName: canton.label,
      districtName: district.label,
    );

    final response = await _gatewayClient.putAuthenticated(
      '$_expedienteRoute/${previous.identification}',
      body: jsonEncode(updated.toRequestJson()),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw GatewayException(
        _errorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final warning = await _registerAudit(
      'Actualizacion de expediente - '
      'Registro anterior: ${jsonEncode(previous.toRequestJson())} - '
      'Registro actual: ${jsonEncode(updated.toRequestJson())}',
    );
    return ExpedienteUpdateResult(record: updated, auditWarning: warning);
  }

  Future<List<AddressOption>> loadProvincias() async {
    final response = await _gatewayClient.getAuthenticated(
      '$_locationRoute/provincias',
      userIdHeader: UserIdHeader.usuarioGuid,
    );
    return _decodeOptions(response, 'provinciaID');
  }

  Future<List<AddressOption>> loadCantones(String provinciaId) async {
    final response = await _gatewayClient.getAuthenticated(
      '$_locationRoute/cantones/$provinciaId',
      userIdHeader: UserIdHeader.usuarioGuid,
    );
    return _decodeOptions(response, 'cantonID');
  }

  Future<List<AddressOption>> loadDistritos(
    String provinciaId,
    String cantonId,
  ) async {
    final response = await _gatewayClient.getAuthenticated(
      '$_locationRoute/distritos/$provinciaId/$cantonId',
      userIdHeader: UserIdHeader.usuarioGuid,
    );
    return _decodeOptions(response, 'distritoID');
  }

  Future<ExpedienteRecord> _withAddressNames(ExpedienteRecord record) async {
    try {
      final provincias = await loadProvincias();
      final provincia = _findOption(provincias, record.provinceId);
      if (provincia == null) {
        return record;
      }

      final cantones = await loadCantones(provincia.value);
      final canton = _findOption(cantones, record.cantonId);
      if (canton == null) {
        return record.copyWith(provinceName: provincia.label);
      }

      final distritos = await loadDistritos(provincia.value, canton.value);
      final distrito = _findOption(distritos, record.districtId);
      return record.copyWith(
        provinceName: provincia.label,
        cantonName: canton.label,
        districtName: distrito?.label ?? '',
      );
    } on SessionExpiredException {
      rethrow;
    } on GatewayException {
      return record;
    } on FormatException {
      return record;
    }
  }

  AddressOption? _findOption(List<AddressOption> options, String id) {
    final target = id.trim().toLowerCase();
    for (final option in options) {
      if (option.value.toLowerCase() == target) {
        return option;
      }
    }
    return null;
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

  List<AddressOption> _decodeOptions(http.Response response, String idKey) {
    _ensureSuccessful(response, 200);
    final decoded = jsonDecode(response.body);
    if (decoded is! List<dynamic>) {
      throw const FormatException('El Gateway devolvio una lista invalida');
    }

    final options = <AddressOption>[];
    for (final item in decoded) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('El Gateway devolvio un registro invalido');
      }
      if (item['estado'] == false) {
        continue;
      }
      options.add(AddressOption.fromJson(item, idKey));
    }
    return {for (final option in options) option.value: option}.values.toList();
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
        'La solicitud al Gateway fallo (HTTP ${response.statusCode})';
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
