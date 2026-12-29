import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:exams/providers/exam_providers.dart';
import 'package:exams/widgets/exam_prescreen_bottom_bar.dart';
import 'package:exams/widgets/offline_exam_action_button.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    AppConfig.enableOfflineExamsOverride = null;
  });

  final examData = ExamDto(
    id: '1',
    title: 'Sample Exam',
    duration: '01:00:00',
    questionCount: 10,
    attemptsUrl: 'https://example.com/attempts',
  );

  Widget buildBar() {
    return ProviderScope(
      overrides: [
        offlineExamDownloadProvider(
          'lesson_1',
        ).overrideWith((ref) => Stream.value(null)),
      ],
      child: WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, _) => Directionality(
          textDirection: TextDirection.ltr,
          child: DesignProvider(
            config: DesignConfig.light(),
            child: ExamPrescreenBottomBar(
              testId: 'lesson_1',
              exam: examData,
              lesson: null,
              attemptsUrl: 'https://example.com/attempts',
              isOfflineOnly: false,
              isMetadataLoading: false,
              isAttemptsLoading: false,
              isButtonEnabled: true,
              isResuming: false,
              isRetaking: false,
              onStartOnline: () {},
              onRetakeIncorrect: () {},
              onStartOffline: () async {},
            ),
          ),
        ),
      ),
    );
  }

  group('ExamPrescreenBottomBar offline exam gating', () {
    testWidgets(
      'hides OfflineExamActionButton when enableOfflineExams is false',
      (tester) async {
        AppConfig.enableOfflineExamsOverride = false;

        await tester.pumpWidget(buildBar());
        await tester.pumpAndSettle();

        expect(find.byType(OfflineExamActionButton), findsNothing);
      },
    );

    testWidgets(
      'shows OfflineExamActionButton when enableOfflineExams is true',
      (tester) async {
        AppConfig.enableOfflineExamsOverride = true;

        await tester.pumpWidget(buildBar());
        await tester.pumpAndSettle();

        expect(find.byType(OfflineExamActionButton), findsOneWidget);
      },
    );
  });
}
