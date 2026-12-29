import 'package:core/utils/webview_fullscreen_helper.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter/webview_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WebViewFullscreenHelper', () {
    setUpAll(() {
      WebViewPlatform.instance = _FakeWebViewPlatform();
    });

    testWidgets(
      'enters landscape on FullscreenChannel enter and restores portrait on exit',
      (tester) async {
        final platformCalls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              platformCalls.add(call);
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        // Phone-sized viewport (< 600dp shortest side).
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final helper = WebViewFullscreenHelper();
        late BuildContext capturedContext;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        _FakePlatformWebViewController.lastFullscreenChannel = null;
        final controller = WebViewController();
        helper.attach(
          controller,
          getContext: () => capturedContext,
          isMounted: () => true,
        );

        final channel = _FakePlatformWebViewController.lastFullscreenChannel;
        expect(channel, isNotNull);
        expect(channel!.name, WebViewFullscreenHelper.fullscreenChannelName);

        // Enter fullscreen -> allow video orientations (portrait + landscape).
        channel.onMessageReceived(const JavaScriptMessage(message: 'enter'));
        await tester.pump();

        final enterCall = platformCalls.lastWhere(
          (c) => c.method == 'SystemChrome.setPreferredOrientations',
        );
        expect(
          enterCall.arguments,
          equals([
            'DeviceOrientation.portraitUp',
            'DeviceOrientation.landscapeLeft',
            'DeviceOrientation.landscapeRight',
          ]),
        );

        // Exit fullscreen -> restore portrait-only on phone.
        platformCalls.clear();
        channel.onMessageReceived(const JavaScriptMessage(message: 'exit'));
        await tester.pump();

        final exitCall = platformCalls.lastWhere(
          (c) => c.method == 'SystemChrome.setPreferredOrientations',
        );
        expect(exitCall.arguments, equals(['DeviceOrientation.portraitUp']));

        helper.dispose();
      },
    );

    testWidgets('dispose restores default orientation if still in fullscreen', (
      tester,
    ) async {
      final platformCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            platformCalls.add(call);
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final helper = WebViewFullscreenHelper();
      late BuildContext capturedContext;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      _FakePlatformWebViewController.lastFullscreenChannel = null;
      final controller = WebViewController();
      helper.attach(
        controller,
        getContext: () => capturedContext,
        isMounted: () => true,
      );

      _FakePlatformWebViewController.lastFullscreenChannel!.onMessageReceived(
        const JavaScriptMessage(message: 'enter'),
      );
      await tester.pump();

      platformCalls.clear();
      helper.dispose();
      await tester.pump();

      final restoreCall = platformCalls.lastWhere(
        (c) => c.method == 'SystemChrome.setPreferredOrientations',
      );
      expect(restoreCall.arguments, equals(['DeviceOrientation.portraitUp']));
    });

    testWidgets(
      'onPageStarted restores default orientation if still in fullscreen',
      (tester) async {
        final platformCalls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              platformCalls.add(call);
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final helper = WebViewFullscreenHelper();
        late BuildContext capturedContext;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        _FakePlatformWebViewController.lastFullscreenChannel = null;
        final controller = WebViewController();
        helper.attach(
          controller,
          getContext: () => capturedContext,
          isMounted: () => true,
        );

        _FakePlatformWebViewController.lastFullscreenChannel!.onMessageReceived(
          const JavaScriptMessage(message: 'enter'),
        );
        await tester.pump();

        platformCalls.clear();
        helper.onPageStarted();
        await tester.pump();

        final restoreCall = platformCalls.lastWhere(
          (c) => c.method == 'SystemChrome.setPreferredOrientations',
        );
        expect(restoreCall.arguments, equals(['DeviceOrientation.portraitUp']));

        helper.dispose();
      },
    );
  });
}

class _FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return _FakePlatformWebViewController(params);
  }
}

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params) : super.implementation();

  static JavaScriptChannelParams? lastFullscreenChannel;

  @override
  Future<void> addJavaScriptChannel(
    JavaScriptChannelParams javaScriptChannelParams,
  ) async {
    if (javaScriptChannelParams.name ==
        WebViewFullscreenHelper.fullscreenChannelName) {
      lastFullscreenChannel = javaScriptChannelParams;
    }
  }
}
