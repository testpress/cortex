import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:exams/screens/review_answer/review_answer_detail_screen.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params) : super.implementation();

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> addJavaScriptChannel(
    JavaScriptChannelParams javaScriptChannelParams,
  ) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {}

  @override
  Future<void> runJavaScript(String javaScript) async {}
}

class _FakePlatformWebViewWidget extends PlatformWebViewWidget {
  _FakePlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  _FakePlatformNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnPageFinished(
    void Function(String url) onPageFinished,
  ) async {}
}

class _FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return _FakePlatformWebViewController(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return _FakePlatformNavigationDelegate(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return _FakePlatformWebViewWidget(params);
  }
}

void main() {
  setUpAll(() {
    WebViewPlatform.instance = _FakeWebViewPlatform();
  });

  final testQuestion = QuestionDto(
    id: '101',
    text: '<p>What is Flutter?</p>',
    type: 'singleSelect',
    options: const [
      QuestionOptionDto(id: 'opt1', text: 'SDK', isCorrect: true),
      QuestionOptionDto(id: 'opt2', text: 'Language', isCorrect: false),
    ],
    answerUrl: 'https://example.com/answer/101',
  );

  Widget buildReviewScreen({
    required InstituteSettings settings,
    ReviewItemDto? reviewItem,
    DesignConfig? design,
  }) {
    return ProviderScope(
      overrides: [
        instituteSettingsProvider.overrideWith((ref) => settings),
        bookmarksForLessonProvider(101).overrideWith((ref) => Stream.value([])),
      ],
      child: WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, _) => Directionality(
          textDirection: TextDirection.ltr,
          child: DesignProvider(
            config: design ?? DesignConfig.light(),
            child: Navigator(
              onGenerateRoute: (_) => PageRouteBuilder<void>(
                pageBuilder: (_, _, _) => ReviewAnswerDetailScreen(
                  assessmentTitle: 'Sample Exam Review',
                  questions: [reviewItem?.toQuestionDto() ?? testQuestion],
                  attemptStates: reviewItem == null
                      ? const {}
                      : {
                          reviewItem.question.id.toString(): reviewItem
                              .toAnswerDto(),
                        },
                  onBack: () {},
                  skipFetch: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('switches review question, choices and explanation in place', (
    tester,
  ) async {
    final item = ReviewItemDto.fromJson({
      'id': 101,
      'selected_answers': [12],
      'question': {
        'id': 101,
        'language': 'en',
        'question_html': 'English question',
        'explanation_html': 'English explanation',
        'answers': [
          {'id': 12, 'text_html': 'English answer', 'is_correct': true},
        ],
        'translations': [
          {
            'language': 'hi',
            'question_html': 'हिन्दी प्रश्न',
            'explanation': 'हिन्दी व्याख्या',
            'answers': [
              {'id': 12, 'text_html': 'हिन्दी उत्तर'},
            ],
          },
        ],
      },
    });

    await tester.pumpWidget(
      buildReviewScreen(
        settings: InstituteSettings.fromJson({}),
        reviewItem: item,
      ),
    );
    await tester.pumpAndSettle();
    final htmlView = find.byType(AppHtml);
    expect(tester.widget<AppHtml>(htmlView).data, contains('English question'));
    expect(find.text('Correct'), findsWidgets);

    await tester.tap(find.byIcon(LucideIcons.languages));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hindi'));
    await tester.pumpAndSettle();

    final translated = tester.widget<AppHtml>(htmlView).data;
    expect(translated, contains('हिन्दी प्रश्न'));
    expect(translated, contains('हिन्दी उत्तर'));
    expect(translated, contains('हिन्दी व्याख्या'));
    expect(find.text('Correct'), findsWidgets);
  });

  testWidgets(
    'renders Skip This Question option in review when enabled or skipped',
    (tester) async {
      final skippedItem = ReviewItemDto.fromJson({
        'id': 102,
        'explicitly_skipped': true,
        'selected_answers': [],
        'question': {
          'id': 102,
          'type': 'R',
          'question_html': 'Skipped question',
          'answers': [
            {'id': 21, 'text_html': 'Choice A', 'is_correct': true},
          ],
        },
      });

      await tester.pumpWidget(
        buildReviewScreen(
          settings: InstituteSettings.fromJson({}),
          reviewItem: skippedItem,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Explicitly skipped'), findsOneWidget);
      final skippedHtml = tester.widget<AppHtml>(find.byType(AppHtml)).data;
      expect(skippedHtml, contains('Skip This Question'));
      expect(
        skippedHtml,
        contains(
          '<div class="inner"></div>\n            </div>\n            <div class="option-text"',
        ),
      );
    },
  );

  for (final isDark in [false, true]) {
    testWidgets(
      'Report Issue shows and clears the missing-reason prompt (dark: $isDark)',
      (tester) async {
        tester.view.physicalSize = const Size(600, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final design = isDark ? DesignConfig.dark() : DesignConfig.light();

        await tester.pumpWidget(
          buildReviewScreen(
            settings: InstituteSettings.fromJson({}),
            design: design,
          ),
        );
        await tester.pumpAndSettle();
        final reportAction = find.text('Report');
        final reportColor = design.colors.error;
        expect(tester.widget<Text>(reportAction).style?.color, reportColor);
        expect(
          tester.widget<Icon>(find.byIcon(LucideIcons.flag)).color,
          reportColor,
        );
        await tester.tap(reportAction);
        await tester.pumpAndSettle();

        final title = tester.widget<Text>(find.text('Report Issue'));
        expect(title.style?.fontSize, design.typography.title.fontSize);

        final submitLabel = find.text('Submit Report');
        final submitButton = find.widgetWithText(AppButton, 'Submit Report');
        final cancelButton = find.widgetWithText(AppButton, 'Cancel');
        expect(tester.getSize(submitButton).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(cancelButton).height, greaterThanOrEqualTo(48));

        Finder submitBackground(Color color) => find.descendant(
          of: submitButton,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).color == color,
          ),
        );

        final reportTint = reportColor.withValues(alpha: isDark ? 0.2 : 0.08);
        final reasonError = find.text('Please Select Reason to continue');
        expect(reasonError, findsNothing);
        expect(tester.widget<AppButton>(submitButton).onPressed, isNotNull);
        expect(submitBackground(reportColor), findsOneWidget);
        expect(
          tester.widget<Text>(submitLabel).style?.color,
          design.colors.onError,
        );

        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.text('Report Issue'), findsOneWidget);
        expect(reasonError, findsOneWidget);
        expect(tester.widget<Text>(reasonError).style?.color, reportColor);

        final reason = find.text('Error in Question');
        await tester.tap(reason);
        await tester.pumpAndSettle();

        expect(reasonError, findsNothing);
        final selection = find.ancestor(
          of: reason,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).color == reportTint,
          ),
        );
        expect(selection, findsOneWidget);
        final selectionDecoration =
            tester.widget<Container>(selection).decoration as BoxDecoration;
        expect((selectionDecoration.border as Border).top.color, reportColor);
        final enabledSubmit = tester.widget<AppButton>(submitButton);
        expect(enabledSubmit.onPressed, isNotNull);
        expect(enabledSubmit.variant, AppButtonVariant.primary);
        expect(submitBackground(reportColor), findsOneWidget);
        expect(
          tester.widget<Text>(submitLabel).style?.color,
          design.colors.onError,
        );

        await tester.tap(cancelButton);
        await tester.pumpAndSettle();
        expect(find.text('Report Issue'), findsNothing);
      },
    );
  }

  testWidgets('opens the submitted image in an in-app preview', (tester) async {
    const url = 'https://cdn.testpress.example/response.jpg?signature=abc';
    final item = ReviewItemDto.fromJson({
      'id': 9774613,
      'result': 'Pending',
      'files': [
        {'url': url},
      ],
      'question': {
        'id': 101,
        'type': 'F',
        'question_html': '<p>Upload a file</p>',
      },
    });

    await tester.pumpWidget(
      buildReviewScreen(
        settings: InstituteSettings.fromJson({}),
        reviewItem: item,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('File 1'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Preview'));
    await tester.pumpAndSettle();

    final preview = find.byType(InteractiveViewer);
    expect(preview, findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(of: preview, matching: find.byType(Image)),
    );
    expect((image.image as NetworkImage).url, url);
  });

  testWidgets(
    'hides Bookmark icon and Ask Doubt button when disabled in settings',
    (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final settings = InstituteSettings.fromJson({
        'bookmarks_enabled': false,
        'is_helpdesk_enabled': false,
      });

      await tester.pumpWidget(buildReviewScreen(settings: settings));
      await tester.pumpAndSettle();

      // Bookmark icon should NOT be displayed
      expect(find.byIcon(LucideIcons.bookmark), findsNothing);
      expect(find.byIcon(LucideIcons.bookmarkOff), findsNothing);

      // Ask Doubt button should NOT be displayed
      expect(find.text('Ask Doubt'), findsNothing);
      expect(find.byIcon(LucideIcons.helpCircle), findsNothing);

      // Report button should still be displayed
      expect(find.text('Report'), findsOneWidget);
    },
  );

  testWidgets('shows Bookmark icon and Ask Doubt icon when enabled in settings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final settings = InstituteSettings.fromJson({
      'bookmarks_enabled': true,
      'is_helpdesk_enabled': true,
    });

    await tester.pumpWidget(buildReviewScreen(settings: settings));
    await tester.pumpAndSettle();

    // Bookmark icon SHOULD be displayed
    expect(find.byIcon(LucideIcons.bookmark), findsOneWidget);

    // Ask Doubt icon (no text label) and Report button SHOULD both be displayed
    expect(find.text('Ask Doubt'), findsNothing);
    expect(find.byIcon(LucideIcons.helpCircle), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
  });
}
