/// Display mode for a product's attached custom form during checkout.
enum ProductCustomFormMode {
  /// No published custom form or no visible questions.
  none,

  /// All visible questions are `DECISION_BOX` (15) — render inline above CTA.
  consent,

  /// Contains non-consent questions — render in a pre-payment sheet.
  questions,
}

/// DTO for a single field in a product's attached custom form.
class ProductCustomFormFieldDto {
  static const int typeFile = 1;
  static const int typePhoto = 2;
  static const int typeNumber = 3;
  static const int typeDecimal = 4;
  static const int typeShortText = 5;
  static const int typeParagraphText = 6;
  static const int typeRadio = 7;
  static const int typeCheckbox = 8;
  static const int typeDropDown = 9;
  static const int typeMultipleChoice = 10;
  static const int typeDate = 11;
  static const int typeTime = 12;
  static const int typeEmail = 13;
  static const int typeWebsite = 14;
  static const int typeDecisionBox = 15;

  final int id;
  final String slug;
  final int type;
  final String label;
  final String html;
  final String help;
  final bool required;
  final bool unique;
  final bool hidden;
  final List<String> choices;
  final String format;
  final String pattern;
  final String error;

  const ProductCustomFormFieldDto({
    required this.id,
    required this.slug,
    required this.type,
    required this.label,
    this.html = '',
    this.help = '',
    this.required = false,
    this.unique = false,
    this.hidden = false,
    this.choices = const [],
    this.format = 'any',
    this.pattern = '',
    this.error = '',
  });

  bool get isDecisionBox => type == typeDecisionBox;
  bool get isFileUpload => type == typeFile || type == typePhoto;
  bool get isMultiSelect => type == typeCheckbox || type == typeMultipleChoice;
  bool get isSingleSelect => type == typeRadio || type == typeDropDown;

  /// Markup used when rendering a `DECISION_BOX` consent label.
  String get consentMarkup => html.isNotEmpty ? html : label;

  factory ProductCustomFormFieldDto.fromJson(Map<String, dynamic> json) {
    final rawChoices = json['choices'];
    final choices = rawChoices is List
        ? rawChoices
              .map((item) => item?.toString() ?? '')
              .where((item) => item.isNotEmpty)
              .toList(growable: false)
        : const <String>[];

    final rawType = json['type'];
    final type = rawType is num
        ? rawType.toInt()
        : int.tryParse(rawType?.toString() ?? '') ?? 0;

    return ProductCustomFormFieldDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug']?.toString() ?? '',
      type: type,
      label: json['label']?.toString() ?? '',
      html: json['html']?.toString() ?? '',
      help: json['help']?.toString() ?? '',
      required: json['required'] == true,
      unique: json['unique'] == true,
      hidden: json['hidden'] == true,
      choices: choices,
      format: json['format']?.toString() ?? 'any',
      pattern: json['pattern']?.toString() ?? '',
      error: json['error']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'type': type,
      'label': label,
      'html': html,
      'help': help,
      'required': required,
      'unique': unique,
      'hidden': hidden,
      'choices': choices,
      'format': format,
      'pattern': pattern,
      'error': error,
    };
  }
}

/// DTO for a published `PRODUCT` custom form attached to a `ProductDto`.
class ProductCustomFormDto {
  final int id;
  final String name;
  final String type;
  final String status;
  final List<ProductCustomFormFieldDto> questions;

  const ProductCustomFormDto({
    required this.id,
    required this.name,
    this.type = 'product',
    this.status = 'published',
    this.questions = const [],
  });

  /// Visible questions excluding fields marked `hidden == true`.
  List<ProductCustomFormFieldDto> get visibleQuestions => questions
      .where((q) => !q.hidden && q.slug.isNotEmpty)
      .toList(growable: false);

  /// Display mode mirroring backend `get_product_checkout_custom_form_context`.
  ProductCustomFormMode get mode {
    final visible = visibleQuestions;
    if (visible.isEmpty) return ProductCustomFormMode.none;
    final allDecisionBoxes = visible.every((q) => q.isDecisionBox);
    return allDecisionBoxes
        ? ProductCustomFormMode.consent
        : ProductCustomFormMode.questions;
  }

  bool get hasFileFields => visibleQuestions.any((q) => q.isFileUpload);

  static ProductCustomFormDto? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final status = json['status']?.toString();
    if (status != null && status.isNotEmpty && status != 'published') {
      return null;
    }
    final rawQuestions = json['questions'];
    final questions = rawQuestions is List
        ? rawQuestions
              .whereType<Map>()
              .map(
                (item) => ProductCustomFormFieldDto.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <ProductCustomFormFieldDto>[];

    return ProductCustomFormDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? 'product',
      status: status ?? 'published',
      questions: questions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'status': status,
      'questions': questions.map((q) => q.toJson()).toList(growable: false),
    };
  }
}
