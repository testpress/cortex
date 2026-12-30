import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:discussions/screens/ask_doubt_form_screen.dart';
import 'package:discussions/widgets/forum_composer.dart';

class _FakeDoubtRepository implements DoubtRepository {
  DoubtQueryType? lastCreatedQueryType;
  bool shouldThrowOnCreate = false;

  @override
  Future<String> createDoubt({
    required String title,
    required String description,
    int? topicId,
    int? chapterContentId,
    int? questionId,
    DoubtQueryType? queryType,
  }) async {
    if (shouldThrowOnCreate) {
      throw Exception('Submit failed');
    }
    lastCreatedQueryType = queryType;
    return 'doubt_1';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAppImageCropper extends Fake implements AppImageCropper {
  FutureOr<String?> Function(String path)? onCrop;
  int cropCallCount = 0;
  final List<String> croppedPaths = [];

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

class _FakeImagePicker extends Fake implements ImagePicker {
  List<XFile> multiImages = [];
  XFile? cameraImage;
  int pickMultiImageCallCount = 0;
  int pickImageCallCount = 0;
  FutureOr<List<XFile>> Function()? onPickMultiImage;

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    pickMultiImageCallCount++;
    if (onPickMultiImage != null) {
      return await onPickMultiImage!();
    }
    return multiImages;
  }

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

void main() {
  late _FakeDoubtRepository fakeRepo;

  setUp(() {
    fakeRepo = _FakeDoubtRepository();
  });

  tearDown(() {
    AppConfig.enableAiDoubtOverride = null;
  });

  Widget buildScreen({
    bool isAskAi = false,
    _FakeImagePicker? picker,
    _FakeAppImageCropper? cropper,
    GoRouter? routerOverride,
  }) {
    final router =
        routerOverride ??
        GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        context.push('/home/discussions/doubts/ask'),
                    child: const Text('Open Form'),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/home/discussions/doubts/ask',
              builder: (_, _) => AskDoubtFormScreen(isAskAi: isAskAi),
            ),
            GoRoute(
              path: '/home/discussions/doubts/:doubtId',
              builder: (context, state) => Scaffold(
                body: Column(
                  children: [
                    Text('Doubt Detail: ${state.pathParameters['doubtId']}'),
                    ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Back From Detail'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

    return ProviderScope(
      overrides: [
        doubtRepositoryProvider.overrideWith((ref) async => fakeRepo),
        doubtSubtopicsProvider(null).overrideWith(
          (ref) => Stream.value([
            const DoubtTopicDto(id: 1, title: 'General', hasChildren: false),
          ]),
        ),
        if (picker != null) imagePickerProvider.overrideWithValue(picker),
        if (cropper != null) imageCropperProvider.overrideWithValue(cropper),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: MaterialApp.router(
            locale: const Locale('en'),
            localizationsDelegates: LocalizationProvider.delegates,
            routerConfig: router,
          ),
        ),
      ),
    );
  }

  group('AskDoubtFormScreen submission routing', () {
    testWidgets('opens submit options sheet when enableAiDoubt is true', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      AppConfig.enableAiDoubtOverride = true;

      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      // Open screen
      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      // Enter title
      await tester.enterText(find.byType(AppTextField), 'Sample Doubt Title');
      await tester.pumpAndSettle();

      // Enter quill description
      final editorField = tester.widget<ForumEditorField>(
        find.byType(ForumEditorField),
      );
      editorField.controller.document.insert(0, 'Detailed question text');
      await tester.pumpAndSettle();

      // Select topic
      final topicChip = find.text('General');
      expect(topicChip, findsOneWidget);
      await tester.tap(topicChip);
      await tester.pumpAndSettle();

      // Tap Next button
      final nextButton = find.widgetWithText(AppButton, 'Next');
      expect(nextButton, findsOneWidget);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // When enableAiDoubt is true, sheet should open with AI and Mentor options
      expect(find.text('How would you like to ask?'), findsOneWidget);
      expect(find.text('Ask AI'), findsOneWidget);
      expect(find.text('Ask Mentor'), findsOneWidget);
    });

    testWidgets('submits directly to mentor when enableAiDoubt is false', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      AppConfig.enableAiDoubtOverride = false;

      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      // Open screen
      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      // Enter title
      await tester.enterText(find.byType(AppTextField), 'Direct Mentor Doubt');
      await tester.pumpAndSettle();

      // Enter quill description
      final editorField = tester.widget<ForumEditorField>(
        find.byType(ForumEditorField),
      );
      editorField.controller.document.insert(0, 'Detailed question text');
      await tester.pumpAndSettle();

      // Select topic
      final topicChip = find.text('General');
      expect(topicChip, findsOneWidget);
      await tester.tap(topicChip);
      await tester.pumpAndSettle();

      // Tap Next button
      final nextButton = find.widgetWithText(AppButton, 'Next');
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Options sheet should NOT be shown
      expect(find.text('How would you like to ask?'), findsNothing);
      expect(find.text('Ask AI'), findsNothing);

      // Verify direct submission to mentor and replacement navigation to detail
      expect(fakeRepo.lastCreatedQueryType, DoubtQueryType.mentor);
      expect(find.text('Doubt Detail: doubt_1'), findsOneWidget);

      // Popping from detail returns directly to the launcher screen, not the form
      await tester.tap(find.text('Back From Detail'));
      await tester.pumpAndSettle();
      expect(find.text('Open Form'), findsOneWidget);

      // Flush toast timer
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets(
      'submits directly to mentor even if isAskAi is true when enableAiDoubt is false',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppConfig.enableAiDoubtOverride = false;

        await tester.pumpWidget(buildScreen(isAskAi: true));
        await tester.pumpAndSettle();

        // Open screen
        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        // Enter title
        await tester.enterText(
          find.byType(AppTextField),
          'Direct Mentor Doubt With isAskAi',
        );
        await tester.pumpAndSettle();

        // Enter quill description
        final editorField = tester.widget<ForumEditorField>(
          find.byType(ForumEditorField),
        );
        editorField.controller.document.insert(0, 'Detailed question text');
        await tester.pumpAndSettle();

        // Select topic
        final topicChip = find.text('General');
        expect(topicChip, findsOneWidget);
        await tester.tap(topicChip);
        await tester.pumpAndSettle();

        // Tap Next button
        final nextButton = find.widgetWithText(AppButton, 'Next');
        await tester.tap(nextButton);
        await tester.pumpAndSettle();

        // Options sheet should NOT be shown
        expect(find.text('How would you like to ask?'), findsNothing);
        expect(find.text('Ask AI'), findsNothing);

        // Verify direct submission to mentor and replacement navigation to detail
        expect(fakeRepo.lastCreatedQueryType, DoubtQueryType.mentor);
        expect(find.text('Doubt Detail: doubt_1'), findsOneWidget);

        // Flush toast timer
        await tester.pump(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'keeps form open with input intact and allows retry when submission fails',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppConfig.enableAiDoubtOverride = false;
        fakeRepo.shouldThrowOnCreate = true;

        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(AppTextField), 'Failing Doubt');
        await tester.pumpAndSettle();

        final editorField = tester.widget<ForumEditorField>(
          find.byType(ForumEditorField),
        );
        editorField.controller.document.insert(0, 'Detailed question text');
        await tester.pumpAndSettle();

        await tester.tap(find.text('General'));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(AppButton, 'Next'));
        await tester.pumpAndSettle();

        // Form stays open with typed input intact and loading overlay cleared.
        expect(find.byType(AskDoubtFormScreen), findsOneWidget);
        expect(find.text('Failing Doubt'), findsOneWidget);
        expect(find.byType(AppLoadingIndicator), findsNothing);
        expect(find.text('Doubt Detail: doubt_1'), findsNothing);

        // Flush error toast timer, then retry successfully.
        await tester.pump(const Duration(seconds: 3));
        fakeRepo.shouldThrowOnCreate = false;

        await tester.tap(find.widgetWithText(AppButton, 'Next'));
        await tester.pumpAndSettle();

        expect(fakeRepo.lastCreatedQueryType, DoubtQueryType.mentor);
        expect(find.text('Doubt Detail: doubt_1'), findsOneWidget);

        // Flush success toast timer
        await tester.pump(const Duration(seconds: 3));
      },
    );
  });

  group('AskDoubtFormScreen image picking and cropping', () {
    testWidgets(
      'picks images from gallery, crops each, and attaches cropped files',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final fakePicker = _FakeImagePicker();
        final fakeCropper = _FakeAppImageCropper();
        fakePicker.multiImages = [XFile('img1.png'), XFile('img2.png')];

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        final galleryButton = find.byIcon(LucideIcons.image);
        expect(galleryButton, findsOneWidget);
        await tester.tap(galleryButton);
        await tester.pumpAndSettle();

        expect(fakeCropper.cropCallCount, 2);
        expect(fakeCropper.croppedPaths, ['img1.png', 'img2.png']);

        final preview = tester.widget<ForumAttachmentPreview>(
          find.byType(ForumAttachmentPreview),
        );
        expect(preview.imageUrls, ['img1.png_cropped', 'img2.png_cropped']);
      },
    );

    testWidgets(
      'picks image from camera, crops it, and attaches cropped file',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final fakePicker = _FakeImagePicker();
        final fakeCropper = _FakeAppImageCropper();
        fakePicker.cameraImage = XFile('camera.png');

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        final cameraButton = find.byIcon(LucideIcons.camera);
        expect(cameraButton, findsOneWidget);
        await tester.tap(cameraButton);
        await tester.pumpAndSettle();

        expect(fakeCropper.cropCallCount, 1);
        expect(fakeCropper.croppedPaths, ['camera.png']);

        final preview = tester.widget<ForumAttachmentPreview>(
          find.byType(ForumAttachmentPreview),
        );
        expect(preview.imageUrls, ['camera.png_cropped']);
      },
    );

    testWidgets('does not attach image if cropping is cancelled', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakePicker = _FakeImagePicker();
      final fakeCropper = _FakeAppImageCropper();
      fakePicker.cameraImage = XFile('camera.png');
      fakeCropper.onCrop = (_) => null; // cancelled

      await tester.pumpWidget(
        buildScreen(picker: fakePicker, cropper: fakeCropper),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      final cameraButton = find.byIcon(LucideIcons.camera);
      await tester.tap(cameraButton);
      await tester.pumpAndSettle();

      expect(fakeCropper.cropCallCount, 1);
      expect(find.byType(ForumAttachmentPreview), findsNothing);
    });

    testWidgets(
      'displays loading overlay while image cropping is in progress',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final fakePicker = _FakeImagePicker();
        final fakeCropper = _FakeAppImageCropper();
        fakePicker.cameraImage = XFile('camera.png');

        final completer = Completer<String?>();
        fakeCropper.onCrop = (_) => completer.future;

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        final cameraButton = find.byIcon(LucideIcons.camera);
        await tester.tap(cameraButton);
        await tester.pump(); // Start async cropping

        // Overlay should be visible
        expect(find.byType(AppLoadingIndicator), findsOneWidget);

        completer.complete('cropped.png');
        await tester.pumpAndSettle();

        // Overlay dismissed and image attached
        expect(find.byType(AppLoadingIndicator), findsNothing);
        expect(find.byType(ForumAttachmentPreview), findsOneWidget);
      },
    );

    testWidgets(
      'caps attachments at 3 when multi-image selection exceeds limit',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final fakePicker = _FakeImagePicker();
        final fakeCropper = _FakeAppImageCropper();
        fakePicker.multiImages = [
          XFile('1.png'),
          XFile('2.png'),
          XFile('3.png'),
          XFile('4.png'),
        ];

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        final galleryButton = find.byIcon(LucideIcons.image);
        await tester.tap(galleryButton);
        await tester.pumpAndSettle();

        // Should only process up to 3 attachments
        expect(fakeCropper.cropCallCount, 3);
        final preview = tester.widget<ForumAttachmentPreview>(
          find.byType(ForumAttachmentPreview),
        );
        expect(preview.imageUrls.length, 3);
      },
    );

    testWidgets(
      'aborts subsequent crops in batch if user cancels cropping an image',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final fakePicker = _FakeImagePicker();
        final fakeCropper = _FakeAppImageCropper();
        fakePicker.multiImages = [
          XFile('1.png'),
          XFile('2.png'),
          XFile('3.png'),
        ];

        // First image cropped, second image cancelled
        fakeCropper.onCrop = (path) {
          if (path.contains('1.png')) return '${path}_cropped';
          return null;
        };

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        final galleryButton = find.byIcon(LucideIcons.image);
        await tester.tap(galleryButton);
        await tester.pumpAndSettle();

        // Stopped after canceling the 2nd image; 3rd image is never launched
        expect(fakeCropper.cropCallCount, 2);
        expect(fakeCropper.croppedPaths, ['1.png', '2.png']);

        final preview = tester.widget<ForumAttachmentPreview>(
          find.byType(ForumAttachmentPreview),
        );
        expect(preview.imageUrls, ['1.png_cropped']);
      },
    );

    testWidgets(
      'prevents concurrent image picking while a picker or crop operation is in progress',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final fakePicker = _FakeImagePicker();
        final fakeCropper = _FakeAppImageCropper();
        final completer = Completer<List<XFile>>();
        fakePicker.onPickMultiImage = () => completer.future;

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        final galleryButton = find.byIcon(LucideIcons.image);
        await tester.tap(galleryButton);
        await tester
            .pump(); // Starts first pickImages, _isProcessingImage = true

        expect(fakePicker.pickMultiImageCallCount, 1);
        expect(find.byType(AppLoadingIndicator), findsOneWidget);

        // While first pick is pending, tapping camera or gallery again should be ignored
        final cameraButton = find.byIcon(LucideIcons.camera);
        await tester.tap(cameraButton, warnIfMissed: false);
        await tester.pump();

        expect(fakePicker.pickImageCallCount, 0);

        completer.complete([XFile('1.png')]);
        await tester.pumpAndSettle();

        expect(fakeCropper.cropCallCount, 1);
      },
    );
  });

  group('AskDoubtFormScreen submit-time validation', () {
    testWidgets(
      'shows inline errors only on Next tap and clears each error on input',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppConfig.enableAiDoubtOverride = true;

        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        const titleError =
            'This field is required. Please enter a title describing your doubt.';
        const descError =
            'This field is required. Please enter a detailed description of your doubt.';
        const topicError = 'This field is required. Please select a topic.';

        // Moving focus from title to description without typing does not show errors
        await tester.tap(find.byType(AppTextField));
        await tester.pump();
        await tester.tap(find.byType(ForumEditorField));
        await tester.pump();

        expect(find.text(titleError), findsNothing);
        expect(find.text(descError), findsNothing);
        expect(find.text(topicError), findsNothing);

        // Tapping Next validates all required fields
        await tester.tap(find.widgetWithText(AppButton, 'Next'));
        await tester.pumpAndSettle();

        expect(find.text(titleError), findsOneWidget);
        expect(find.text(descError), findsOneWidget);
        expect(find.text(topicError), findsOneWidget);
        expect(find.text('How would you like to ask?'), findsNothing);

        // Entering title clears title error only
        await tester.enterText(find.byType(AppTextField), 'My doubt');
        await tester.pumpAndSettle();
        expect(find.text(titleError), findsNothing);
        expect(find.text(descError), findsOneWidget);
        expect(find.text(topicError), findsOneWidget);

        // Entering description clears description error only
        final editorField = tester.widget<ForumEditorField>(
          find.byType(ForumEditorField),
        );
        editorField.controller.replaceText(
          0,
          0,
          'Details here',
          const TextSelection.collapsed(offset: 12),
        );
        await tester.pumpAndSettle();
        expect(find.text(descError), findsNothing);
        expect(find.text(topicError), findsOneWidget);

        // Selecting topic clears topic error
        await tester.tap(find.text('General'));
        await tester.pumpAndSettle();
        expect(find.text(topicError), findsNothing);

        // Tapping Next now opens the submit options sheet
        await tester.tap(find.widgetWithText(AppButton, 'Next'));
        await tester.pumpAndSettle();
        expect(find.text('How would you like to ask?'), findsOneWidget);
      },
    );

    testWidgets(
      'attaching an image clears description error and passes validation without text',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        AppConfig.enableAiDoubtOverride = true;
        final fakePicker = _FakeImagePicker()..multiImages = [XFile('1.png')];
        final fakeCropper = _FakeAppImageCropper();

        await tester.pumpWidget(
          buildScreen(picker: fakePicker, cropper: fakeCropper),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Form'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(AppTextField), 'Image doubt');
        await tester.tap(find.text('General'));
        await tester.pumpAndSettle();

        // Tap Next without description or image -> shows description error
        await tester.tap(find.widgetWithText(AppButton, 'Next'));
        await tester.pumpAndSettle();
        const descError =
            'This field is required. Please enter a detailed description of your doubt.';
        expect(find.text(descError), findsOneWidget);

        // Attach an image -> clears description error
        await tester.tap(find.byIcon(LucideIcons.image));
        await tester.pumpAndSettle();
        expect(find.text(descError), findsNothing);

        // Tapping Next now opens the submit options sheet
        await tester.tap(find.widgetWithText(AppButton, 'Next'));
        await tester.pumpAndSettle();
        expect(find.text('How would you like to ask?'), findsOneWidget);
      },
    );
  });
}
