import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/christmas_season.dart';

void main() {
  test('the annual season runs December 20 through December 27 inclusive', () {
    for (final year in [2026, 2027]) {
      expect(isChristmasSeason(now: DateTime(year, 12, 19, 23, 59)), isFalse);
      expect(isChristmasSeason(now: DateTime(year, 12, 20)), isTrue);
      expect(isChristmasSeason(now: DateTime(year, 12, 27, 23, 59)), isTrue);
      expect(isChristmasSeason(now: DateTime(year, 12, 28)), isFalse);
      expect(isChristmasSeason(now: DateTime(year, 1, 25)), isFalse);
    }
  });

  test('explicit build flags override the date', () {
    expect(
      isChristmasSeason(now: DateTime(2026, 1, 1), override: 'true'),
      isTrue,
    );
    expect(
      isChristmasSeason(now: DateTime(2026, 12, 25), override: 'false'),
      isFalse,
    );
  });
}
