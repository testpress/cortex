import 'package:language_code/language_code.dart';

final _englishLanguageNames = {
  for (final language in LanguageCodes.values)
    if (language != LanguageCodes.und && language.englishName.isNotEmpty)
      language.code.toLowerCase().replaceAll('_', '-'): language.englishName,
};

/// Resolves language codes such as `hi` or `hi-IN` to English display names.
String? englishLanguageDisplayName(String code) {
  final tag = code.trim().toLowerCase().replaceAll('_', '-');
  return _englishLanguageNames[tag] ??
      _englishLanguageNames[tag.split('-').first];
}
