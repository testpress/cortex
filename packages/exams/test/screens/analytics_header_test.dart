import 'package:core/core.dart';
import 'package:exams/screens/review_analytics/widgets/analytics_header.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('analytics titles share the back arrow centerline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, _) => DesignProvider(
          config: DesignConfig.dark(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnalyticsHeader(title: 'Subject-wise Performance', onBack: () {}),
              AnalyticsHeader(title: 'Time Analytics', onBack: () {}),
            ],
          ),
        ),
      ),
    );

    final headers = find.byType(AnalyticsHeader);
    expect(
      tester.getSize(headers.first).height,
      tester.getSize(headers.last).height,
    );

    for (final header in [headers.first, headers.last]) {
      final arrow = find.descendant(
        of: header,
        matching: find.byIcon(LucideIcons.arrowLeft),
      );
      final title = find.descendant(of: header, matching: find.byType(AppText));
      expect(tester.getCenter(arrow).dy, tester.getCenter(title).dy);
    }
  });
}
