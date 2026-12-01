class AddressOption {
  const AddressOption({required this.value, required this.label});

  final String value;
  final String label;

  factory AddressOption.fromJson(Map<String, dynamic> json, String idKey) {
    final id = json[idKey];
    final name = json['nombre'];
    if (id is! String || id.isEmpty || name is! String || name.trim().isEmpty) {
      throw const FormatException(
        'El Gateway devolvio una opcion de direccion invalida',
      );
    }
    return AddressOption(value: id, label: name.trim());
  }
}

class ExpedienteRecord {
  const ExpedienteRecord({
    required this.identification,
    required this.identificationType,
    required this.email,
    required this.fullName,
    required this.birthDate,
    required this.provinceId,
    required this.cantonId,
    required this.districtId,
    required this.otherAddress,
    required this.phones,
    this.provinceName = '',
    this.cantonName = '',
    this.districtName = '',
  });

  final String identification;
  final String identificationType;
  final String email;
  final String fullName;
  final String birthDate;
  final String provinceId;
  final String cantonId;
  final String districtId;
  final String otherAddress;
  final List<String> phones;
  final String provinceName;
  final String cantonName;
  final String districtName;

  factory ExpedienteRecord.fromJson(Map<String, dynamic> json) {
    final address = json['direccion'];
    if (address is! Map<String, dynamic>) {
      throw const FormatException('El expediente no contiene la direccion');
    }

    final phones = <String>[];
    final rawPhones = json['telefonos'];
    if (rawPhones is List<dynamic>) {
      for (final item in rawPhones) {
        if (item is Map<String, dynamic>) {
          final number = _text(item['numero']);
          if (number.isNotEmpty) {
            phones.add(number);
          }
        }
      }
    }

    return ExpedienteRecord(
      identification: _requiredString(json, 'identificacion'),
      identificationType: _requiredString(json, 'tipoIdentificacion'),
      email: _requiredString(json, 'email'),
      fullName: _requiredString(json, 'nombreCompleto'),
      birthDate: _requiredString(json, 'fechaNacimiento'),
      provinceId: _requiredString(address, 'provinciaID'),
      cantonId: _requiredString(address, 'cantonID'),
      districtId: _requiredString(address, 'distritoID'),
      otherAddress: _text(address['otrasSenas']),
      phones: phones,
    );
  }

  ExpedienteRecord copyWith({
    List<String>? phones,
    String? provinceId,
    String? cantonId,
    String? districtId,
    String? otherAddress,
    String? provinceName,
    String? cantonName,
    String? districtName,
  }) {
    return ExpedienteRecord(
      identification: identification,
      identificationType: identificationType,
      email: email,
      fullName: fullName,
      birthDate: birthDate,
      provinceId: provinceId ?? this.provinceId,
      cantonId: cantonId ?? this.cantonId,
      districtId: districtId ?? this.districtId,
      otherAddress: otherAddress ?? this.otherAddress,
      phones: phones ?? this.phones,
      provinceName: provinceName ?? this.provinceName,
      cantonName: cantonName ?? this.cantonName,
      districtName: districtName ?? this.districtName,
    );
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'identificacion': identification,
      'tipoIdentificacion': identificationType,
      'email': email,
      'nombreCompleto': fullName,
      'fechaNacimiento': birthDate,
      'provinciaID': provinceId,
      'cantonID': cantonId,
      'distritoID': districtId,
      'otrasSenas': otherAddress,
      'telefonos': phones,
    };
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException(
      'El expediente no contiene un valor valido para $key',
    );
  }
  return value.trim();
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
