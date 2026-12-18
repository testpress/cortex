import 'dart:typed_data';

enum RegistrationFieldType {
  text,
  email,
  password,
  phone,
  select,
  file,
  photo,
  integer,
  decimal,
  paragraph,
  radio,
  multipleChoice,
  date,
  time,
  website,
  decision,
}

typedef RegistrationOption = ({String value, String label});
typedef RegistrationUpload = ({String name, Uint8List bytes});

class RegistrationField {
  const RegistrationField({
    required this.id,
    required this.label,
    required this.type,
    required this.required,
    required this.order,
    required this.options,
  });

  factory RegistrationField.fromJson(Map<String, dynamic> json) {
    final type = switch (json['type']) {
      'text' || 5 => RegistrationFieldType.text,
      'email' || 13 => RegistrationFieldType.email,
      'password' => RegistrationFieldType.password,
      'phone' => RegistrationFieldType.phone,
      'select' || 9 => RegistrationFieldType.select,
      1 => RegistrationFieldType.file,
      2 => RegistrationFieldType.photo,
      3 => RegistrationFieldType.integer,
      4 => RegistrationFieldType.decimal,
      6 => RegistrationFieldType.paragraph,
      7 => RegistrationFieldType.radio,
      8 || 10 => RegistrationFieldType.multipleChoice,
      11 => RegistrationFieldType.date,
      12 => RegistrationFieldType.time,
      14 => RegistrationFieldType.website,
      15 => RegistrationFieldType.decision,
      _ => throw const FormatException('Unknown registration field type'),
    };
    return RegistrationField(
      id: json['id'] as String,
      label: json['label'] as String,
      type: type,
      required: json['required'] as bool,
      order: json['order'] as int,
      options: [
        for (final option in json['options'] as List<dynamic>)
          (value: option['value'].toString(), label: option['label'] as String),
      ],
    );
  }

  final String id;
  final String label;
  final RegistrationFieldType type;
  final bool required;
  final int order;
  final List<RegistrationOption> options;

  bool get isCustom => int.tryParse(id) != null;

  bool get isUpload =>
      type == RegistrationFieldType.file || type == RegistrationFieldType.photo;
}
