import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:discussions/screens/ask_doubt_form_screen.dart'
    show imageCropperProvider, imagePickerProvider;
import 'package:discussions/screens/doubt_detail_screen.dart';
import 'package:discussions/widgets/forum_composer.dart';
import 'package:image_picker/image_picker.dart';

class _FakeImagePicker extends Fake implements ImagePicker {
  XFile? cameraImage;
  int pickImageCallCount = 0;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    pickImageCallCount++;
    return cameraImage;
  }
}

class _FakeAppImageCropper extends Fake implements AppImageCropper {
  int cropCallCount = 0;
  final List<String> croppedPaths = [];
  FutureOr<String?> Function(String path)? onCrop;

  @override
  Future<String?> crop(
    BuildContext context, {
    required String imagePath,
  }) async {
    cropCallCount++;
    croppedPaths.add(imagePath);
    if (onCrop != null) {
      return await onCrop!(imagePath);
    }
    return '${imagePath}_cropped';
  }
}

class _FakePostDoubtReplyNotifier extends PostDoubtReplyNotifier {
  _FakePostDoubtReplyNotifier(this.onSubmit);

  final Future<void> Function(String doubtId, String? comment) onSubmit;

  @override
  FutureOr<void> build() {}

  @override
  Future<void> submit({
    required String doubtId,
    String? comment,
    bool? shouldClose,
    List<String> attachments = const [],
  }) => onSubmit(doubtId, comment);
}

void main() {
  final testDoubt = DoubtDto(
    id: '1',
    title: 'Test Doubt Title',
    content: '[{"insert":"What is physics?\\n"}]',
    studentName: 'Student',
    status: DoubtStatus.active,
    createdAt: DateTime(2026, 1, 1),
  );

  final closedDoubt = DoubtDto(
    id: '1',
    title: 'Closed Doubt Title',
    content: '[{"insert":"Resolved question\\n"}]',
    studentName: 'Student',
    status: DoubtStatus.closed,
    createdAt: DateTime(2026, 1, 1),
  );

  final testStudentReply = DoubtReplyDto(
    id: 'r1',
    doubtId: '1',
    content: 'Student follow-up',
    authorName: 'Student',
    isMentor: false,
    createdAt: DateTime(2026, 1, 1, 1),
  );

  final testMentorReply = DoubtReplyDto(
    id: 'r2',
    doubtId: '1',
    content: 'Mentor explanation',
    authorName: 'Mentor',
    isMentor: true,
    createdAt: DateTime(2026, 1, 1, 2),
  );

  Widget buildScreen({
    DoubtDto? doubt,
    List<DoubtReplyDto> replies = const [],
    Stream<List<DoubtReplyDto>>? repliesStream,
    PostDoubtReplyNotifier Function()? createPostReplyNotifier,
    _FakeImagePicker? picker,
    _FakeAppImageCropper? cropper,
  }) {
    final effectiveDoubt = doubt ?? testDoubt;
    return ProviderScope(
      overrides: [
        doubtDetailProvider('1').overrideWith((ref) async => effectiveDoubt),
        doubtRepliesProvider(
          '1',
        ).overrideWith((ref) => repliesStream ?? Stream.value(replies)),
        if (createPostReplyNotifier != null)
          postDoubtReplyNotifierProvider.overrideWith(createPostReplyNotifier),
        if (picker != null) imagePickerProvider.overrideWithValue(picker),
        if (cropper != null) imageCropperProvider.overrideWithValue(cropper),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: LocalizationProvider.delegates,
            home: const DoubtDetailScreen(doubtId: '1'),
          ),
        ),
      ),
    );
  }

  group('DoubtDetailScreen.canCloseDoubt unit tests', () {
    test('returns false when replies is null', () {
      expect(DoubtDetailScreen.canCloseDoubt(null), isFalse);
    });

    test('returns false when replies is empty', () {
      expect(DoubtDetailScreen.canCloseDoubt([]), isFalse);
    });

    test('returns false when replies contain no mentor reply', () {
      expect(DoubtDetailScreen.canCloseDoubt([testStudentReply]), isFalse);
    });

    test('returns true when at least one reply is from a mentor', () {
      expect(
        DoubtDetailScreen.canCloseDoubt([testStudentReply, testMentorReply]),
        isTrue,
      );
    });
  });

  group('DoubtDetailScreen close doubt restriction', () {
    testWidgets('hides more menu when there are no replies', (tester) async {
      await tester.pumpWidget(buildScreen(replies: []));
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.moreVertical), findsNothing);
    });

    testWidgets('hides more menu when replies exist but none from mentor', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen(replies: [testStudentReply]));
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.moreVertical), findsNothing);
    });

    testWidgets(
      'shows more menu and allows opening close action when mentor reply exists',
      (tester) async {
        await tester.pumpWidget(
          buildScreen(replies: [testStudentReply, testMentorReply]),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(LucideIcons.moreVertical), findsOneWidget);

        final l10n = L10n.of(tester.element(find.byType(DoubtDetailScreen)));

        await tester.tap(find.byIcon(LucideIcons.moreVertical));
        await tester.pumpAndSettle();

        expect(find.byIcon(LucideIcons.xCircle), findsOneWidget);
        expect(find.text(l10n.actionCloseDoubt), findsOneWidget);
      },
    );

    testWidgets(
      'hides more menu when doubt is already closed even with mentor replies',
      (tester) async {
        await tester.pumpWidget(
          buildScreen(doubt: closedDoubt, replies: [testMentorReply]),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(LucideIcons.moreVertical), findsNothing);
      },
    );

    testWidgets(
      'prevents closing if mentor reply is removed while sheet is already open',
      (tester) async {
        final repliesController =
            StreamController<List<DoubtReplyDto>>.broadcast();
        addTearDown(repliesController.close);

        await tester.pumpWidget(
          buildScreen(repliesStream: repliesController.stream),
        );

        // Initially emit with a mentor reply so the menu is accessible
        repliesController.add([testStudentReply, testMentorReply]);
        await tester.pumpAndSettle();

        expect(find.byIcon(LucideIcons.moreVertical), findsOneWidget);

        // Open action sheet
        await tester.tap(find.byIcon(LucideIcons.moreVertical));
        await tester.pumpAndSettle();

        final l10n = L10n.of(tester.element(find.byType(DoubtDetailScreen)));
        expect(find.text(l10n.actionCloseDoubt), findsOneWidget);

        // Stream updates and flips canClose to false while sheet remains open
        repliesController.add([testStudentReply]);
        await tester.pumpAndSettle();

        // Tap Close Doubt
        await tester.tap(find.text(l10n.actionCloseDoubt));
        await tester.pumpAndSettle();

        // Confirmation dialog must NOT be displayed because canClose is now false
        expect(find.text(l10n.dialogCloseDoubtContent), findsNothing);
      },
    );

    testWidgets(
      'retains more menu visibility when stream encounters an error or reload',
      (tester) async {
        final repliesController =
            StreamController<List<DoubtReplyDto>>.broadcast();
        addTearDown(repliesController.close);

        await tester.pumpWidget(
          buildScreen(repliesStream: repliesController.stream),
        );

        // Initially emit with a mentor reply so the menu is visible
        repliesController.add([testStudentReply, testMentorReply]);
        await tester.pumpAndSettle();

        expect(find.byIcon(LucideIcons.moreVertical), findsOneWidget);

        // Stream encounters an error during background re-sync
        repliesController.addError(Exception('Network timeout'));
        await tester.pumpAndSettle();

        // The more menu MUST still be visible (no flicker)
        expect(find.byIcon(LucideIcons.moreVertical), findsOneWidget);
      },
    );
  });

  group('DoubtDetailScreen chronological reply ordering', () {
    List<DoubtReplyDto> buildSampleReplies() => List<DoubtReplyDto>.generate(
      8,
      (i) => DoubtReplyDto(
        id: 'r$i',
        doubtId: '1',
        content: '<p>Message $i</p>',
        authorName: 'Author $i',
        isMentor: i.isOdd,
        createdAt: DateTime(2026, 1, 1, i + 1),
      ),
    );

    void expectWidgetVisibleInScrollView(WidgetTester tester, Finder finder) {
      expect(finder, findsOneWidget);
      final viewportRect = tester.getRect(find.byType(CustomScrollView));
      final targetRect = tester.getRect(finder);
      expect(targetRect.top, greaterThanOrEqualTo(viewportRect.top));
      expect(targetRect.bottom, lessThanOrEqualTo(viewportRect.bottom));
    }

    testWidgets(
      'renders older reply above newer reply and scrolls to maxScrollExtent when near bottom',
      (tester) async {
        final repliesController =
            StreamController<List<DoubtReplyDto>>.broadcast();
        addTearDown(repliesController.close);

        final oldReplies = buildSampleReplies();

        await tester.pumpWidget(
          buildScreen(repliesStream: repliesController.stream),
        );

        repliesController.add(oldReplies);
        await tester.pumpAndSettle();

        final firstY = tester.getTopLeft(find.text('Author 0')).dy;
        final secondY = tester.getTopLeft(find.text('Author 1')).dy;
        expect(firstY, lessThan(secondY));

        final initialController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(initialController.offset, 0.0);

        // User scrolls to the bottom before a new reply arrives.
        initialController.jumpTo(initialController.position.maxScrollExtent);
        await tester.pumpAndSettle();

        // Append a new reply below existing messages.
        repliesController.add([
          ...oldReplies,
          DoubtReplyDto(
            id: 'r_new',
            doubtId: '1',
            content: '<p>Brand new follow-up</p>',
            authorName: 'Latest Author',
            isMentor: false,
            createdAt: DateTime(2026, 1, 1, 12),
          ),
        ]);
        await tester.pumpAndSettle();

        final updatedController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(updatedController.position.maxScrollExtent, greaterThan(0.0));
        expect(
          updatedController.offset,
          updatedController.position.maxScrollExtent,
        );
        expectWidgetVisibleInScrollView(tester, find.text('Latest Author'));
      },
    );

    testWidgets(
      'preserves scroll position when background reply arrives while scrolled up',
      (tester) async {
        final repliesController =
            StreamController<List<DoubtReplyDto>>.broadcast();
        addTearDown(repliesController.close);

        final oldReplies = buildSampleReplies();

        await tester.pumpWidget(
          buildScreen(repliesStream: repliesController.stream),
        );

        repliesController.add(oldReplies);
        await tester.pumpAndSettle();

        final initialController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(initialController.position.maxScrollExtent, greaterThan(120.0));
        expect(initialController.offset, 0.0);

        // Background sync delivers a new reply while user is reading the top.
        repliesController.add([
          ...oldReplies,
          DoubtReplyDto(
            id: 'r_bg',
            doubtId: '1',
            content: '<p>Background reply</p>',
            authorName: 'Background Author',
            isMentor: true,
            createdAt: DateTime(2026, 1, 1, 12),
          ),
        ]);
        await tester.pumpAndSettle();

        final updatedController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(updatedController.offset, 0.0);
      },
    );

    testWidgets(
      'scrolls to bottom on user submission even when scrolled up and keyboard closes',
      (tester) async {
        final repliesController =
            StreamController<List<DoubtReplyDto>>.broadcast();
        addTearDown(repliesController.close);
        addTearDown(tester.view.resetViewInsets);

        final oldReplies = buildSampleReplies();

        await tester.pumpWidget(
          buildScreen(
            repliesStream: repliesController.stream,
            createPostReplyNotifier: () =>
                _FakePostDoubtReplyNotifier((doubtId, comment) async {
                  repliesController.add([
                    ...oldReplies,
                    DoubtReplyDto(
                      id: 'r_self',
                      doubtId: doubtId,
                      content: comment ?? '',
                      authorName: 'Self Author',
                      isMentor: false,
                      createdAt: DateTime(2026, 1, 1, 12),
                    ),
                  ]);
                  // Simulate platform keyboard closing alongside unfocus().
                  tester.view.viewInsets = FakeViewPadding.zero;
                }),
          ),
        );

        repliesController.add(oldReplies);
        await tester.pumpAndSettle();

        // Simulate keyboard open while user has scrolled to top.
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await tester.pumpAndSettle();

        final initialController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(initialController.offset, 0.0);

        final editorField = tester.widget<ForumEditorField>(
          find.byType(ForumEditorField),
        );
        editorField.controller.document.insert(0, 'My follow-up');
        await tester.pump();

        await tester.tap(find.byType(ForumSendButton));
        await tester.pumpAndSettle();

        final updatedController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(updatedController.position.maxScrollExtent, greaterThan(0.0));
        expect(
          updatedController.offset,
          updatedController.position.maxScrollExtent,
        );
        expectWidgetVisibleInScrollView(tester, find.text('Self Author'));
      },
    );

    testWidgets(
      'scrolls to bottom when user reply arrives on stream after submit() returns',
      (tester) async {
        final repliesController =
            StreamController<List<DoubtReplyDto>>.broadcast();
        addTearDown(repliesController.close);

        final oldReplies = buildSampleReplies();
        var submitCompleted = false;

        await tester.pumpWidget(
          buildScreen(
            repliesStream: repliesController.stream,
            createPostReplyNotifier: () =>
                _FakePostDoubtReplyNotifier((doubtId, comment) async {
                  // Submit completes before Drift stream delivers the new row.
                  submitCompleted = true;
                }),
          ),
        );

        repliesController.add(oldReplies);
        await tester.pumpAndSettle();

        final initialController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(initialController.position.maxScrollExtent, greaterThan(120.0));
        expect(initialController.offset, 0.0);

        final editorField = tester.widget<ForumEditorField>(
          find.byType(ForumEditorField),
        );
        editorField.controller.document.insert(0, 'Delayed reply');
        await tester.pump();

        await tester.tap(find.byType(ForumSendButton));
        // Let submit() return and initial post-frame callback run, while still
        // scrolled far from bottom and before the stream delivers the reply.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 20));
        expect(submitCompleted, isTrue);

        // Delayed Drift / sync stream emission arrives on a later frame.
        repliesController.add([
          ...oldReplies,
          DoubtReplyDto(
            id: 'r_delayed',
            doubtId: '1',
            content: '<p>Delayed reply</p>',
            authorName: 'Delayed Author',
            isMentor: false,
            createdAt: DateTime(2026, 1, 1, 12),
          ),
        ]);
        await tester.pumpAndSettle();

        final updatedController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(updatedController.position.maxScrollExtent, greaterThan(0.0));
        expect(
          updatedController.offset,
          updatedController.position.maxScrollExtent,
        );
        expectWidgetVisibleInScrollView(tester, find.text('Delayed Author'));
      },
    );

    testWidgets(
      'clears pending self-reply flag on next unchanged stream emit so later replies stay at scroll position',
      (tester) async {
        final repliesController =
            StreamController<List<DoubtReplyDto>>.broadcast();
        addTearDown(repliesController.close);

        final oldReplies = buildSampleReplies();

        await tester.pumpWidget(
          buildScreen(
            repliesStream: repliesController.stream,
            createPostReplyNotifier: () =>
                _FakePostDoubtReplyNotifier((doubtId, comment) async {}),
          ),
        );

        repliesController.add(oldReplies);
        await tester.pumpAndSettle();

        final editorField = tester.widget<ForumEditorField>(
          find.byType(ForumEditorField),
        );
        editorField.controller.document.insert(0, 'Deduped reply');
        await tester.pump();

        await tester.tap(find.byType(ForumSendButton));
        await tester.pumpAndSettle();

        // Scroll back to top programmatically (no dragDetails) before server
        // re-emits the same list (e.g. deduped reply / unchanged sync).
        tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!
            .jumpTo(0.0);
        await tester.pump();

        repliesController.add([...oldReplies]);
        await tester.pumpAndSettle();

        // Later third-party reply must NOT force-scroll the user to bottom.
        repliesController.add([
          ...oldReplies,
          DoubtReplyDto(
            id: 'r_other',
            doubtId: '1',
            content: '<p>Third party reply</p>',
            authorName: 'Other Author',
            isMentor: true,
            createdAt: DateTime(2026, 1, 1, 12),
          ),
        ]);
        await tester.pumpAndSettle();

        final updatedController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(updatedController.offset, 0.0);
      },
    );

    testWidgets(
      'clears pending self-reply flag after timeout when submit triggers no stream emit',
      (tester) async {
        final repliesController =
            StreamController<List<DoubtReplyDto>>.broadcast();
        addTearDown(repliesController.close);

        final oldReplies = buildSampleReplies();

        await tester.pumpWidget(
          buildScreen(
            repliesStream: repliesController.stream,
            createPostReplyNotifier: () =>
                _FakePostDoubtReplyNotifier((doubtId, comment) async {}),
          ),
        );

        repliesController.add(oldReplies);
        await tester.pumpAndSettle();

        final editorField = tester.widget<ForumEditorField>(
          find.byType(ForumEditorField),
        );
        editorField.controller.document.insert(0, 'No-op reply');
        await tester.pump();

        await tester.tap(find.byType(ForumSendButton));
        await tester.pumpAndSettle();

        // Return to top programmatically and advance past the 5s expiry timer.
        tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!
            .jumpTo(0.0);
        await tester.pump();
        await tester.pump(const Duration(seconds: 6));

        repliesController.add([
          ...oldReplies,
          DoubtReplyDto(
            id: 'r_later',
            doubtId: '1',
            content: '<p>Later reply</p>',
            authorName: 'Later Author',
            isMentor: true,
            createdAt: DateTime(2026, 1, 1, 12),
          ),
        ]);
        await tester.pumpAndSettle();

        final updatedController = tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .controller!;
        expect(updatedController.offset, 0.0);
      },
    );

    testWidgets(
      'captures reply photo via camera, crops it, and attaches preview',
      (tester) async {
        final fakePicker = _FakeImagePicker()
          ..cameraImage = XFile('reply_camera.jpg');
        final fakeCropper = _FakeAppImageCropper();

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        final cameraButton = find.byIcon(LucideIcons.camera);
        expect(cameraButton, findsOneWidget);
        await tester.tap(cameraButton);
        await tester.pumpAndSettle();

        expect(fakePicker.pickImageCallCount, 1);
        expect(fakeCropper.cropCallCount, 1);
        expect(fakeCropper.croppedPaths, ['reply_camera.jpg']);

        final preview = tester.widget<ForumAttachmentPreview>(
          find.byType(ForumAttachmentPreview),
        );
        expect(preview.imageUrls, ['reply_camera.jpg_cropped']);
      },
    );

    testWidgets(
      'does not crop or attach reply image when camera capture is cancelled',
      (tester) async {
        final fakePicker = _FakeImagePicker()..cameraImage = null;
        final fakeCropper = _FakeAppImageCropper();

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(LucideIcons.camera));
        await tester.pumpAndSettle();

        expect(fakePicker.pickImageCallCount, 1);
        expect(fakeCropper.cropCallCount, 0);
        expect(find.byType(ForumAttachmentPreview), findsNothing);
      },
    );

    testWidgets(
      'disables ForumSendButton while reply camera cropping is in progress',
      (tester) async {
        var submitCount = 0;
        final cropCompleter = Completer<String?>();
        final fakePicker = _FakeImagePicker()
          ..cameraImage = XFile('reply_camera.jpg');
        final fakeCropper = _FakeAppImageCropper()
          ..onCrop = (_) => cropCompleter.future;

        await tester.pumpWidget(
          buildScreen(
            picker: fakePicker,
            cropper: fakeCropper,
            createPostReplyNotifier: () => _FakePostDoubtReplyNotifier(
              (doubtId, comment) async => submitCount++,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(LucideIcons.camera));
        await tester.pump();

        final sendButtonDuringCrop = tester.widget<ForumSendButton>(
          find.byType(ForumSendButton),
        );
        expect(sendButtonDuringCrop.enabled, isFalse);

        await tester.tap(find.byType(ForumSendButton), warnIfMissed: false);
        await tester.pump();
        expect(submitCount, 0);

        cropCompleter.complete('cropped_reply.jpg');
        await tester.pumpAndSettle();

        final sendButtonAfterCrop = tester.widget<ForumSendButton>(
          find.byType(ForumSendButton),
        );
        expect(sendButtonAfterCrop.enabled, isTrue);
      },
    );
  });
}
