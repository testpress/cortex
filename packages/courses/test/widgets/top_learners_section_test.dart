import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/widgets/top_learners_section.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) {
    return DesignProvider(
      config: DesignConfig.defaults(),
      child: LocalizationProvider(
        child: Builder(
          builder: (context) {
            final locale = LocalizationProvider.of(context).locale;
            return Localizations(
              locale: locale,
              delegates: LocalizationProvider.delegates,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }

  const dummyLearner = LearnerDto(
    id: '1',
    rank: 1,
    name: 'Student Name',
    avatar: '',
    points: 1200,
  );

  group('TopLearnersSection', () {
    testWidgets('renders default Top Learners title when title is not provided',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          const TopLearnersSection(
            topLearners: [dummyLearner],
            otherLearners: [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Top Learners'), findsOneWidget);
    });

    testWidgets('renders custom title when title is provided', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TopLearnersSection(
            topLearners: [dummyLearner],
            otherLearners: [],
            title: 'Our Achievers',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Our Achievers'), findsOneWidget);
      expect(find.text('Top Learners'), findsNothing);
    });
  });
}
