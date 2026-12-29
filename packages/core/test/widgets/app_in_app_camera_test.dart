import 'dart:async';

import 'package:camera/camera.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeCameraController extends ValueNotifier<CameraValue>
    implements CameraController {
  final Future<void> Function()? onInitialize;
  final Future<void> Function()? onDispose;
  final Future<XFile> Function()? onTakePicture;
  int takePictureCalls = 0;
  int disposeCalls = 0;

  _FakeCameraController(
    CameraDescription description, {
    this.onInitialize,
    this.onDispose,
    this.onTakePicture,
  }) : super(CameraValue.uninitialized(description));

  @override
  CameraDescription get description => value.description;

  @override
  Future<void> initialize() async {
    if (onInitialize != null) {
      await onInitialize!();
    }
    value = value.copyWith(
      isInitialized: true,
      previewSize: const Size(1280, 720),
    );
  }

  @override
  Widget buildPreview() => const SizedBox(key: Key('fake_camera_preview'));

  @override
  Future<XFile> takePicture() async {
    takePictureCalls++;
    if (onTakePicture != null) {
      return await onTakePicture!();
    }
    return XFile('/tmp/captured_doubt.jpg');
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
    if (onDispose != null) {
      await onDispose!();
    }
    super.dispose();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const frontCamera = CameraDescription(
    name: 'front',
    lensDirection: CameraLensDirection.front,
    sensorOrientation: 270,
  );
  const backCamera = CameraDescription(
    name: 'back',
    lensDirection: CameraLensDirection.back,
    sensorOrientation: 90,
  );

  Widget wrap(Widget child) {
    return DesignProvider(
      config: DesignConfig.defaults(),
      child: LocalizationProvider(
        child: Builder(
          builder: (context) {
            final locale = LocalizationProvider.of(context).locale;
            return WidgetsApp(
              color: Design.of(context).colors.canvas,
              locale: locale,
              localizationsDelegates: LocalizationProvider.delegates,
              pageRouteBuilder:
                  <T>(RouteSettings settings, WidgetBuilder builder) =>
                      PageRouteBuilder<T>(
                        settings: settings,
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            builder(context),
                      ),
              home: child,
            );
          },
        ),
      ),
    );
  }

  group('AppInAppCamera', () {
    testWidgets(
      'returns null and shows permission toast when camera permission is denied',
      (tester) async {
        var camerasLoaded = false;
        late BuildContext capturedContext;

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox();
              },
            ),
          ),
        );

        final camera = AppInAppCamera(
          requestPermission: () async => false,
          loadCameras: () async {
            camerasLoaded = true;
            return const [backCamera];
          },
        );

        String? result;
        unawaited(
          camera.capture(capturedContext).then((value) => result = value),
        );
        await tester.pump();
        await tester.pump();

        expect(camerasLoaded, isFalse);
        expect(find.byType(InAppCameraScreen), findsNothing);
        expect(
          find.text('Camera permission is required to take a photo.'),
          findsOneWidget,
        );

        // Allow FToast timer to finish cleanly.
        await tester.pump(const Duration(seconds: 3));
        expect(result, isNull);
      },
    );

    testWidgets(
      'prefers back camera, guards shutter double-tap, and returns captured path',
      (tester) async {
        CameraDescription? selectedDescription;
        late _FakeCameraController fakeController;
        final captureCompleter = Completer<XFile>();
        late BuildContext capturedContext;

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox();
              },
            ),
          ),
        );

        final camera = AppInAppCamera(
          requestPermission: () async => true,
          loadCameras: () async => const [frontCamera, backCamera],
          createController: (description) {
            selectedDescription = description;
            fakeController = _FakeCameraController(
              description,
              onTakePicture: () => captureCompleter.future,
            );
            return fakeController;
          },
        );

        String? result;
        unawaited(
          camera.capture(capturedContext).then((value) => result = value),
        );
        await tester.pumpAndSettle();

        expect(selectedDescription, equals(backCamera));
        expect(find.byKey(const Key('fake_camera_preview')), findsOneWidget);

        final shutterFinder = find.bySemanticsLabel('Capture photo');
        expect(shutterFinder, findsOneWidget);

        // Double tap rapidly before takePicture resolves.
        await tester.tap(shutterFinder);
        await tester.pump();
        await tester.tap(shutterFinder);
        await tester.pump();

        expect(fakeController.takePictureCalls, equals(1));

        captureCompleter.complete(XFile('/tmp/doubt_photo.jpg'));
        await tester.pumpAndSettle();

        expect(result, equals('/tmp/doubt_photo.jpg'));
        expect(find.byType(InAppCameraScreen), findsNothing);
      },
    );

    testWidgets('returns null when close button is tapped', (tester) async {
      late _FakeCameraController fakeController;
      late BuildContext capturedContext;

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      );

      final camera = AppInAppCamera(
        requestPermission: () async => true,
        loadCameras: () async => const [backCamera],
        createController: (description) {
          fakeController = _FakeCameraController(description);
          return fakeController;
        },
      );

      String? result = 'sentinel';
      unawaited(
        camera.capture(capturedContext).then((value) => result = value),
      );
      await tester.pumpAndSettle();

      final closeFinder = find.byIcon(LucideIcons.x);
      expect(closeFinder, findsOneWidget);
      final closeBox = tester.getSize(
        find.ancestor(of: closeFinder, matching: find.byType(SizedBox)).first,
      );
      expect(closeBox.width, greaterThanOrEqualTo(48));
      expect(closeBox.height, greaterThanOrEqualTo(48));

      await tester.tap(closeFinder);
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.byType(InAppCameraScreen), findsNothing);
      expect(fakeController.disposeCalls, greaterThanOrEqualTo(1));
    });

    testWidgets('shows error toast and closes when no cameras are available', (
      tester,
    ) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      );

      final camera = AppInAppCamera(
        requestPermission: () async => true,
        loadCameras: () async => const [],
      );

      String? result = 'sentinel';
      unawaited(
        camera.capture(capturedContext).then((value) => result = value),
      );
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.byType(InAppCameraScreen), findsNothing);
      expect(
        find.text('Unable to capture photo. Please try again.'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('shows error toast and closes when capture fails', (
      tester,
    ) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      );

      final camera = AppInAppCamera(
        requestPermission: () async => true,
        loadCameras: () async => const [backCamera],
        createController: (description) => _FakeCameraController(
          description,
          onTakePicture: () async => throw Exception('Camera hardware error'),
        ),
      );

      String? result = 'sentinel';
      unawaited(
        camera.capture(capturedContext).then((value) => result = value),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Capture photo'));
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.byType(InAppCameraScreen), findsNothing);
      expect(
        find.text('Unable to capture photo. Please try again.'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets(
      'exposes single button semantics on close and shutter targets',
      (tester) async {
        late BuildContext capturedContext;

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox();
              },
            ),
          ),
        );

        final camera = AppInAppCamera(
          requestPermission: () async => true,
          loadCameras: () async => const [backCamera],
          createController: _FakeCameraController.new,
        );

        unawaited(camera.capture(capturedContext));
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(find.bySemanticsLabel('Close camera')),
          matchesSemantics(
            label: 'Close camera',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Capture photo')),
          matchesSemantics(
            label: 'Capture photo',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );

        await tester.tap(find.bySemanticsLabel('Close camera'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets('disposes controller on inactive and reinitializes on resume', (
      tester,
    ) async {
      final createdControllers = <_FakeCameraController>[];
      late BuildContext capturedContext;

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      );

      final camera = AppInAppCamera(
        requestPermission: () async => true,
        loadCameras: () async => const [backCamera],
        createController: (description) {
          final controller = _FakeCameraController(description);
          createdControllers.add(controller);
          return controller;
        },
      );

      unawaited(camera.capture(capturedContext));
      await tester.pumpAndSettle();

      expect(createdControllers, hasLength(1));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();

      expect(createdControllers.first.disposeCalls, equals(1));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(createdControllers, hasLength(2));
      expect(find.byKey(const Key('fake_camera_preview')), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Close camera'));
      await tester.pumpAndSettle();
    });

    testWidgets(
      'disposes controller initialized while backgrounded and recovers on resume',
      (tester) async {
        final createdControllers = <_FakeCameraController>[];
        final initCompleter = Completer<void>();
        var initAttempt = 0;
        late BuildContext capturedContext;

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox();
              },
            ),
          ),
        );

        final camera = AppInAppCamera(
          requestPermission: () async => true,
          loadCameras: () async => const [backCamera],
          createController: (description) {
            initAttempt++;
            final controller = _FakeCameraController(
              description,
              onInitialize: initAttempt == 1
                  ? () => initCompleter.future
                  : null,
            );
            createdControllers.add(controller);
            return controller;
          },
        );

        unawaited(camera.capture(capturedContext));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(createdControllers, hasLength(1));

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump();

        initCompleter.complete();
        await tester.pump();
        await tester.pump();

        expect(createdControllers.first.disposeCalls, equals(1));
        expect(find.byKey(const Key('fake_camera_preview')), findsNothing);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();

        expect(createdControllers, hasLength(2));
        expect(find.byKey(const Key('fake_camera_preview')), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Close camera'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'restarts initialization when resumed arrives while backgrounded disposal is pending',
      (tester) async {
        final createdControllers = <_FakeCameraController>[];
        final initCompleter = Completer<void>();
        final disposeCompleter = Completer<void>();
        var initAttempt = 0;
        late BuildContext capturedContext;

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox();
              },
            ),
          ),
        );

        final camera = AppInAppCamera(
          requestPermission: () async => true,
          loadCameras: () async => const [backCamera],
          createController: (description) {
            initAttempt++;
            final controller = _FakeCameraController(
              description,
              onInitialize: initAttempt == 1
                  ? () => initCompleter.future
                  : null,
              onDispose: initAttempt == 1
                  ? () => disposeCompleter.future
                  : null,
            );
            createdControllers.add(controller);
            return controller;
          },
        );

        unawaited(camera.capture(capturedContext));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(createdControllers, hasLength(1));

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump();

        initCompleter.complete();
        await tester.pump();

        // Disposal of controller #1 is pending when resumed arrives.
        expect(createdControllers.first.disposeCalls, equals(1));

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();

        disposeCompleter.complete();
        await tester.pumpAndSettle();

        expect(createdControllers, hasLength(2));
        expect(find.byKey(const Key('fake_camera_preview')), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Close camera'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'does not close screen when camera init fails while backgrounded',
      (tester) async {
        final initCompleter = Completer<void>();
        var initAttempt = 0;
        late BuildContext capturedContext;

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox();
              },
            ),
          ),
        );

        final camera = AppInAppCamera(
          requestPermission: () async => true,
          loadCameras: () async => const [backCamera],
          createController: (description) {
            initAttempt++;
            return _FakeCameraController(
              description,
              onInitialize: initAttempt == 1
                  ? () => initCompleter.future
                  : null,
            );
          },
        );

        unawaited(camera.capture(capturedContext));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump();

        initCompleter.completeError(Exception('Backgrounded init failed'));
        await tester.pump();
        await tester.pump();

        expect(find.byType(InAppCameraScreen), findsOneWidget);
        expect(
          find.text('Unable to capture photo. Please try again.'),
          findsNothing,
        );

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('fake_camera_preview')), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Close camera'));
        await tester.pumpAndSettle();
      },
    );
  });
}
