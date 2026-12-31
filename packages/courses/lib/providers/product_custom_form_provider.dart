import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Parsed server-side validation errors from order/custom-form 400 responses.
class ParsedCustomFormErrors {
  const ParsedCustomFormErrors({
    this.fieldErrors = const {},
    this.generalError,
    this.isCustomFormError = false,
  });

  final Map<String, String> fieldErrors;
  final String? generalError;
  final bool isCustomFormError;

  bool get hasErrors => fieldErrors.isNotEmpty || generalError != null;
}

/// Parses both wrapped (`{"custom_fields": ...}`) and flat/detail error shapes
/// returned by Testpress checkout APIs.
ParsedCustomFormErrors parseCustomFormValidationErrors(
  Object error, {
  Set<String> knownSlugs = const {},
}) {
  final rawData = _extractErrorPayload(error);
  if (rawData == null) {
    return const ParsedCustomFormErrors();
  }

  final hasWrappedCustomFields =
      rawData is Map && rawData.containsKey('custom_fields');
  final source = hasWrappedCustomFields ? rawData['custom_fields'] : rawData;

  final fieldErrors = <String, String>{};
  String? generalError;
  var matchedField = hasWrappedCustomFields;

  if (source is Map) {
    for (final entry in source.entries) {
      final key = entry.key.toString();
      final message = _firstErrorMessage(entry.value);
      if (message == null || message.isEmpty) continue;
      if (key == '__all__' || key == 'detail' || key == 'non_field_errors') {
        generalError ??= message;
      } else if (hasWrappedCustomFields || knownSlugs.contains(key)) {
        fieldErrors[key] = message;
        matchedField = true;
      }
    }
  } else if (source is List) {
    generalError = _firstErrorMessage(source);
  } else if (source is String && source.trim().isNotEmpty) {
    generalError = source.trim();
  }

  if (generalError == null && rawData is Map && rawData['detail'] != null) {
    generalError = _firstErrorMessage(rawData['detail']);
  }

  return ParsedCustomFormErrors(
    fieldErrors: fieldErrors,
    generalError: generalError,
    isCustomFormError:
        hasWrappedCustomFields || (matchedField && fieldErrors.isNotEmpty),
  );
}

dynamic _extractErrorPayload(Object error) {
  if (error is ApiException) {
    if (error.data != null) return error.data;
    return error.message;
  }
  return null;
}

String? _firstErrorMessage(dynamic value) {
  if (value == null) return null;
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  if (value is List && value.isNotEmpty) {
    return _firstErrorMessage(value.first);
  }
  if (value is Map && value.isNotEmpty) {
    return _firstErrorMessage(value.values.first);
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// Immutable state for a product's pre-payment custom form.
class ProductCustomFormState {
  const ProductCustomFormState({
    this.answers = const {},
    this.files = const {},
    this.errors = const {},
    this.generalError,
    this.submittedOrderId,
    this.isSubmitting = false,
  });

  final Map<String, Object?> answers;
  final Map<String, CustomFormUpload> files;
  final Map<String, String> errors;
  final String? generalError;
  final int? submittedOrderId;
  final bool isSubmitting;

  bool get hasFiles => files.isNotEmpty;

  bool isConsentDone(ProductCustomFormDto? form) {
    if (form == null) return true;
    for (final field in form.visibleQuestions) {
      if (field.isDecisionBox && field.required) {
        if (answers[field.slug] != true) return false;
      }
    }
    return true;
  }

  /// Builds the `slug`-keyed `custom_fields` JSON payload matching web checkout.
  /// File/photo fields are omitted here and sent as multipart parts keyed by slug.
  Map<String, Object?> buildPayload(ProductCustomFormDto? form) {
    if (form == null) return const {};
    final payload = <String, Object?>{};
    for (final field in form.visibleQuestions) {
      if (field.isFileUpload) continue;
      final value = answers[field.slug];
      if (field.isDecisionBox) {
        payload[field.slug] = value == true;
      } else if (field.isMultiSelect) {
        payload[field.slug] = value is List
            ? value.map((e) => e.toString()).toList(growable: false)
            : const <String>[];
      } else if (value != null) {
        payload[field.slug] = value;
      } else {
        payload[field.slug] = '';
      }
    }
    return payload;
  }

  /// Validates visible fields client-side and returns field errors keyed by slug.
  Map<String, String> validateLocally(
    ProductCustomFormDto form,
    AppLocalizations l10n,
  ) {
    final nextErrors = <String, String>{};
    for (final field in form.visibleQuestions) {
      final error = _validateField(field, l10n);
      if (error != null) {
        nextErrors[field.slug] = error;
      }
    }
    return nextErrors;
  }

  String? _validateField(
    ProductCustomFormFieldDto field,
    AppLocalizations l10n,
  ) {
    if (field.isDecisionBox) {
      if (field.required && answers[field.slug] != true) {
        return l10n.storeCustomFormRequiredError;
      }
      return null;
    }

    if (field.isFileUpload) {
      final upload = files[field.slug];
      if (upload == null) {
        return field.required ? l10n.storeCustomFormRequiredError : null;
      }
      final allowed = field.type == ProductCustomFormFieldDto.typePhoto
          ? CustomFormFileConstraints.allowedPhotoExtensions
          : CustomFormFileConstraints.allowedFileExtensions;
      final ext = upload.name.contains('.')
          ? upload.name.split('.').last.toLowerCase()
          : '';
      if (!allowed.contains(ext)) {
        return l10n.storeCustomFormFileTypeError(allowed.join(', '));
      }
      if (upload.bytes.length < CustomFormFileConstraints.minBytes ||
          upload.bytes.length > CustomFormFileConstraints.maxBytes) {
        return l10n.signupFileSize;
      }
      return null;
    }

    if (field.isMultiSelect) {
      final selected = answers[field.slug];
      final hasSelection = selected is List && selected.isNotEmpty;
      if (field.required && !hasSelection) {
        return l10n.storeCustomFormRequiredError;
      }
      return null;
    }

    final text = (answers[field.slug]?.toString() ?? '').trim();
    if (text.isEmpty) {
      return field.required ? l10n.storeCustomFormRequiredError : null;
    }

    switch (field.type) {
      case ProductCustomFormFieldDto.typeNumber:
        if (int.tryParse(text) == null) {
          return l10n.storeCustomFormInvalidNumber;
        }
      case ProductCustomFormFieldDto.typeDecimal:
        if (double.tryParse(text) == null) {
          return l10n.storeCustomFormInvalidDecimal;
        }
      case ProductCustomFormFieldDto.typeEmail:
        final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
        if (!emailRegex.hasMatch(text)) {
          return l10n.storeCustomFormInvalidEmail;
        }
      case ProductCustomFormFieldDto.typeWebsite:
        final uri = Uri.tryParse(text);
        if (uri == null ||
            !uri.hasAuthority ||
            (uri.scheme != 'http' && uri.scheme != 'https')) {
          return l10n.storeCustomFormInvalidWebsite;
        }
      case ProductCustomFormFieldDto.typeShortText:
        final pattern = field.pattern.trim();
        if (pattern.isNotEmpty) {
          try {
            final regex = RegExp(pattern);
            final match = regex.firstMatch(text);
            if (match == null || match.start != 0 || match.end != text.length) {
              return field.error.isNotEmpty
                  ? field.error
                  : l10n.storeCustomFormInvalidPattern;
            }
          } on FormatException {
            // Let server-side validation report malformed admin regex patterns.
          }
        }
      default:
        break;
    }

    return null;
  }

  ProductCustomFormState copyWith({
    Map<String, Object?>? answers,
    Map<String, CustomFormUpload>? files,
    Map<String, String>? errors,
    String? generalError,
    bool clearGeneralError = false,
    int? submittedOrderId,
    bool clearSubmittedOrderId = false,
    bool? isSubmitting,
  }) {
    return ProductCustomFormState(
      answers: answers ?? this.answers,
      files: files ?? this.files,
      errors: errors ?? this.errors,
      generalError:
          clearGeneralError ? null : (generalError ?? this.generalError),
      submittedOrderId: clearSubmittedOrderId
          ? null
          : (submittedOrderId ?? this.submittedOrderId),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

/// Provider for [ProductCustomFormController] keyed by product slug.
///
/// Stores only transient answers, pending uploads, validation errors, and
/// `submittedOrderId`. Product form definitions ([ProductCustomFormDto]) flow
/// strictly through `StoreRepository` with no duplicate controller cache.
///
/// Uses manual [NotifierProvider.autoDispose.family] because
/// `dart run build_runner build` crashes in this workspace with pinned
/// `analyzer 7.6.0` / `riverpod_generator 2.6.5` on Dart SDK 3.13:
/// `Exception: Missing implementation of visitDotShorthandPropertyAccess`
/// (`package:analyzer/src/summary2/bundle_writer.dart:955`).
final productCustomFormControllerProvider = NotifierProvider.autoDispose
    .family<ProductCustomFormController, ProductCustomFormState, String>(
  ProductCustomFormController.new,
);

/// Manages answers, file uploads, validation errors, and order submission state
/// for a product's attached custom form during checkout.
class ProductCustomFormController
    extends AutoDisposeFamilyNotifier<ProductCustomFormState, String> {
  @override
  ProductCustomFormState build(String arg) {
    return const ProductCustomFormState();
  }

  void setAnswer(String slug, Object? value) {
    final nextAnswers = Map<String, Object?>.from(state.answers)
      ..[slug] = value;
    final nextErrors = Map<String, String>.from(state.errors)..remove(slug);
    state = state.copyWith(
      answers: nextAnswers,
      errors: nextErrors,
      clearGeneralError: true,
    );
  }

  void setFile(String slug, CustomFormUpload? upload) {
    final nextFiles = Map<String, CustomFormUpload>.from(state.files);
    if (upload == null) {
      nextFiles.remove(slug);
    } else {
      nextFiles[slug] = upload;
    }
    final nextErrors = Map<String, String>.from(state.errors)..remove(slug);
    state = state.copyWith(
      files: nextFiles,
      errors: nextErrors,
      clearGeneralError: true,
    );
  }

  void setFieldError(String slug, String message) {
    final nextErrors = Map<String, String>.from(state.errors)..[slug] = message;
    state = state.copyWith(errors: nextErrors);
  }

  void setSubmitting(bool value) {
    state = state.copyWith(isSubmitting: value);
  }

  void markOrderSubmitted(int orderId) {
    state = state.copyWith(
      submittedOrderId: orderId,
      errors: const {},
      clearGeneralError: true,
    );
  }

  void clearSubmittedOrder() {
    state = state.copyWith(clearSubmittedOrderId: true);
  }

  bool validateLocal(ProductCustomFormDto form, AppLocalizations l10n) {
    final nextErrors = state.validateLocally(form, l10n);
    state = state.copyWith(errors: nextErrors, clearGeneralError: true);
    return nextErrors.isEmpty;
  }

  void applyServerErrors(
    ParsedCustomFormErrors parsed, {
    required String fallbackMessage,
  }) {
    final hasFieldErrors = parsed.fieldErrors.isNotEmpty;
    state = state.copyWith(
      errors: parsed.fieldErrors,
      generalError:
          parsed.generalError ?? (hasFieldErrors ? null : fallbackMessage),
      clearGeneralError: parsed.generalError == null && hasFieldErrors,
    );
  }

  void clearErrors() {
    state = state.copyWith(errors: const {}, clearGeneralError: true);
  }
}
