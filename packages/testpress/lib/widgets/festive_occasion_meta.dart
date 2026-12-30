// Deliberate design-token exception: occasion sky and accent colors match the
// fixed web SVG/CSS festive palettes across light and dark modes rather than
// reading dynamic institute theme colors from `Design.of(context).colors`.
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Test-only override for [activeFestiveOccasionProvider] Christmas parity.
bool? christmasDecorationsOverride;

/// Resolves the active festive occasion from test/build overrides or backend.
final activeFestiveOccasionProvider = Provider<String?>((ref) {
  final override = christmasDecorationsOverride;
  if (override == true) return 'christmas';
  if (override == false) return null;

  const christmasDefine = String.fromEnvironment('CHRISTMAS_DECORATIONS');
  if (christmasDefine == 'true') return 'christmas';
  if (christmasDefine == 'false') return null;

  const occasionDefine = String.fromEnvironment('FESTIVE_OCCASION');
  if (occasionDefine.trim().isNotEmpty) {
    return occasionDefine.trim().toLowerCase();
  }

  return ref.watch(festiveCampaignProvider)?.occasion;
});

enum FestiveAmbientEffect { snow, confetti, bats, colour, embers, petals }

@immutable
class FestiveOccasionMeta {
  const FestiveOccasionMeta({
    required this.key,
    required this.ambientEffect,
    required this.accentColor,
    required this.skyColors,
  });

  final String key;
  final FestiveAmbientEffect ambientEffect;

  // Fixed celebratory art palette matching backend web SVG/CSS scenes.
  final Color accentColor;
  final List<Color> skyColors;

  String localizedGreeting(AppLocalizations l10n) => switch (key) {
    'christmas' => l10n.festiveChristmasGreeting,
    'new_year' => l10n.festiveNewYearGreeting,
    'halloween' => l10n.festiveHalloweenGreeting,
    'holi' => l10n.festiveHoliGreeting,
    'diwali' => l10n.festiveDiwaliGreeting,
    'republic_day' => l10n.festiveRepublicDayGreeting,
    'independence_day' => l10n.festiveIndependenceDayGreeting,
    _ => l10n.festiveNewYearGreeting,
  };

  String localizedTagline(AppLocalizations l10n) => switch (key) {
    'christmas' => l10n.festiveChristmasTagline,
    'new_year' => l10n.festiveNewYearTagline,
    'halloween' => l10n.festiveHalloweenTagline,
    'holi' => l10n.festiveHoliTagline,
    'diwali' => l10n.festiveDiwaliTagline,
    'republic_day' => l10n.festiveRepublicDayTagline,
    'independence_day' => l10n.festiveIndependenceDayTagline,
    _ => l10n.festiveNewYearTagline,
  };
}

const Map<String, FestiveOccasionMeta> _occasionMetadata = {
  'christmas': FestiveOccasionMeta(
    key: 'christmas',
    ambientEffect: FestiveAmbientEffect.snow,
    accentColor: Color(0xFFE23A45),
    skyColors: [Color(0xFF0B1530), Color(0xFF17274D), Color(0xFF253A63)],
  ),
  'new_year': FestiveOccasionMeta(
    key: 'new_year',
    ambientEffect: FestiveAmbientEffect.confetti,
    accentColor: Color(0xFFF2C66D),
    skyColors: [Color(0xFF070A24), Color(0xFF22124D), Color(0xFF4A1D63)],
  ),
  'halloween': FestiveOccasionMeta(
    key: 'halloween',
    ambientEffect: FestiveAmbientEffect.bats,
    accentColor: Color(0xFFFF8A1F),
    skyColors: [Color(0xFF120B24), Color(0xFF2A163B), Color(0xFF421D45)],
  ),
  'holi': FestiveOccasionMeta(
    key: 'holi',
    ambientEffect: FestiveAmbientEffect.colour,
    accentColor: Color(0xFFFF2E88),
    skyColors: [Color(0xFF1B1035), Color(0xFF39185A), Color(0xFF5A216D)],
  ),
  'diwali': FestiveOccasionMeta(
    key: 'diwali',
    ambientEffect: FestiveAmbientEffect.embers,
    accentColor: Color(0xFFFFB52E),
    skyColors: [Color(0xFF0F1028), Color(0xFF26173B), Color(0xFF47203A)],
  ),
  'republic_day': FestiveOccasionMeta(
    key: 'republic_day',
    ambientEffect: FestiveAmbientEffect.petals,
    accentColor: Color(0xFFFF9933),
    skyColors: [Color(0xFF10223E), Color(0xFF1B3A5C), Color(0xFF194B49)],
  ),
  'independence_day': FestiveOccasionMeta(
    key: 'independence_day',
    ambientEffect: FestiveAmbientEffect.petals,
    accentColor: Color(0xFF138808),
    skyColors: [Color(0xFF10223E), Color(0xFF1B3A5C), Color(0xFF194B49)],
  ),
};

FestiveOccasionMeta? resolveFestiveOccasionMeta(String? occasion) {
  if (occasion == null) return null;
  return _occasionMetadata[occasion.trim().toLowerCase()];
}

/// Returns the upcoming year for New Year greetings (matches backend `_upcoming_year`).
int festiveUpcomingYear([DateTime? now]) {
  final date = (now ?? DateTime.now()).toLocal();
  return date.month == DateTime.december ? date.year + 1 : date.year;
}
