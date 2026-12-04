import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/auth_redirect_helper.dart';

void main() {
  group('sanitizeRedirectTarget', () {
    test('returns valid relative paths and query strings', () {
      expect(sanitizeRedirectTarget('/store/product/x'), '/store/product/x');
      expect(
        sanitizeRedirectTarget('/store/product/x?a=b'),
        '/store/product/x?a=b',
      );
    });

    test(
      'rejects missing, protocol-relative, backslash, and absolute URLs',
      () {
        expect(sanitizeRedirectTarget(null), isNull);
        expect(sanitizeRedirectTarget(''), isNull);
        expect(sanitizeRedirectTarget('//evil.com'), isNull);
        expect(sanitizeRedirectTarget(r'/\evil.com'), isNull);
        expect(sanitizeRedirectTarget('https://evil.com'), isNull);
      },
    );
  });

  group('resolveAuthRedirectTarget', () {
    Future<String> resolveFromLocation(
      WidgetTester tester,
      String initialLocation,
    ) async {
      late String resolved;
      final router = GoRouter(
        initialLocation: initialLocation,
        routes: [
          GoRoute(
            path: '/login',
            builder: (context, _) {
              resolved = resolveAuthRedirectTarget(context);
              return const SizedBox.shrink();
            },
          ),
        ],
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: WidgetsApp.router(
            color: const Color(0xFFFFFFFF),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return resolved;
    }

    testWidgets('returns valid path from ?redirect=', (tester) async {
      final result = await resolveFromLocation(
        tester,
        '/login?redirect=%2Fstore%2Fproduct%2Fx',
      );
      expect(result, '/store/product/x');
    });

    testWidgets('returns query-string redirect such as /store/product/x?a=b', (
      tester,
    ) async {
      final result = await resolveFromLocation(
        tester,
        '/login?redirect=%2Fstore%2Fproduct%2Fx%3Fa%3Db',
      );
      expect(result, '/store/product/x?a=b');
    });

    testWidgets('falls back to /home for //host', (tester) async {
      final result = await resolveFromLocation(
        tester,
        '/login?redirect=%2F%2Fevil.com',
      );
      expect(result, '/home');
    });

    testWidgets(r'falls back to /home for /\evil.com', (tester) async {
      final result = await resolveFromLocation(
        tester,
        '/login?redirect=%2F%5Cevil.com',
      );
      expect(result, '/home');
    });

    testWidgets('falls back to /home for absolute URL', (tester) async {
      final result = await resolveFromLocation(
        tester,
        '/login?redirect=https%3A%2F%2Fevil.com',
      );
      expect(result, '/home');
    });

    testWidgets('falls back to /home when param is missing', (tester) async {
      final result = await resolveFromLocation(tester, '/login');
      expect(result, '/home');
    });
  });
}
