import 'package:core/data/config/institute_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/navigation/deep_link_handler.dart';

void main() {
  group('DeepLinkHandler.resolve', () {
    test('returns /home for null, empty, or whitespace strings', () {
      expect(DeepLinkHandler.resolve(null), '/home');
      expect(DeepLinkHandler.resolve(''), '/home');
      expect(DeepLinkHandler.resolve('   '), '/home');
    });

    test('returns /home for root path or dashboard aliases', () {
      expect(DeepLinkHandler.resolve('/'), '/home');
      expect(DeepLinkHandler.resolve('/home'), '/home');
      expect(DeepLinkHandler.resolve('/home/'), '/home');
      expect(DeepLinkHandler.resolve('https://staging.testpress.in'), '/home');
      expect(DeepLinkHandler.resolve('/dashboard'), '/home');
      expect(DeepLinkHandler.resolve('/dashboard/'), '/home');
      expect(DeepLinkHandler.resolve('/learn'), '/home');
      expect(DeepLinkHandler.resolve('/leaderboard'), '/home');
      expect(
        DeepLinkHandler.resolve(
          'https://staging.testpress.in/dashboard?ref=fcm',
        ),
        '/home',
      );
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/learn/'),
        '/home',
      );
    });

    test('resolves authentication and registration URLs', () {
      expect(DeepLinkHandler.resolve('/login'), '/login');
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/login'),
        '/login',
      );
      expect(DeepLinkHandler.resolve('/activate'), '/signup');
      expect(DeepLinkHandler.resolve('/register'), '/signup');
      expect(DeepLinkHandler.resolve('/register/'), '/signup');
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/register/'),
        '/signup',
      );
      expect(DeepLinkHandler.resolve('/signup'), '/signup');
      expect(DeepLinkHandler.resolve('/otp_login'), '/mobile-login');
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/otp_login/'),
        '/mobile-login',
      );
      expect(DeepLinkHandler.resolve('/password/reset'), '/forgot-password');
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/password/reset/'),
        '/forgot-password',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://staging.testpress.in/password/reset/confirm/MQ/set-password/',
        ),
        '/forgot-password',
      );
    });

    test('resolves chapter content and lesson deep links', () {
      expect(
        DeepLinkHandler.resolve('/exams/chapter_content/2054'),
        '/study/lesson/2054',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://staging.testpress.in/exams/chapter_content/2054/?content_detail_v2=true&use_htmx_for_partial_views=true',
        ),
        '/study/lesson/2054',
      );
      expect(
        DeepLinkHandler.resolve('/courses/12/contents/999'),
        '/study/lesson/999',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://staging.testpress.in/courses/12/contents/999?preview=true',
        ),
        '/study/lesson/999',
      );
      expect(
        DeepLinkHandler.resolve(
          '/courses/python/getting-stated-with-python/2063',
        ),
        '/study/lesson/2063',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://staging.testpress.in/courses/python/getting-stated-with-python/2063/',
        ),
        '/study/lesson/2063',
      );
      expect(
        DeepLinkHandler.resolve('/chapters/getting-stated-with-python/2071/'),
        '/study/lesson/2071',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://staging.testpress.in/chapters/getting-stated-with-python/2071/',
        ),
        '/study/lesson/2071',
      );
    });

    test('resolves course and chapter hierarchy links', () {
      expect(DeepLinkHandler.resolve('/courses'), '/study');
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/courses/'),
        '/study',
      );
      expect(
        DeepLinkHandler.resolve('/courses/15'),
        '/study/course/15/chapters',
      );
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/learn/536'),
        '/study/course/536/chapters',
      );
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/learn/536/'),
        '/study/course/536/chapters',
      );
      expect(
        DeepLinkHandler.resolve('/learn/536/chapters/12'),
        '/study/course/536/chapters/12',
      );
      expect(
        DeepLinkHandler.resolve('/learn/536/contents/99'),
        '/study/lesson/99',
      );
      expect(
        DeepLinkHandler.resolve('/courses/15/chapters/22'),
        '/study/course/15/chapters/22',
      );
      expect(DeepLinkHandler.resolve('/courses/contents'), '/study');
      expect(DeepLinkHandler.resolve('/courses/chapters'), '/study');
      expect(DeepLinkHandler.resolve('/courses/chapters/5'), '/study');
    });

    test('resolves product and store deep links', () {
      expect(DeepLinkHandler.resolve('/products'), '/store');
      expect(DeepLinkHandler.resolve('/store'), '/store');
      expect(
        DeepLinkHandler.resolve('/products/upsc-test-series'),
        '/store/product/upsc-test-series',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://staging.testpress.in/products/neet-crash-course?coupon=SAVE20',
        ),
        '/store/product/neet-crash-course',
      );
      expect(
        DeepLinkHandler.resolve('/store/product/neet-crash-course'),
        '/store/product/neet-crash-course',
      );
    });

    test('resolves post and announcement deep links', () {
      expect(
        DeepLinkHandler.resolve('/p/neet-2026-strategy-guide'),
        '/home/posts/neet-2026-strategy-guide?is_short_link=true',
      );
      expect(
        DeepLinkHandler.resolve('/posts/physics-formula-cheatsheet'),
        '/home/posts/physics-formula-cheatsheet',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://staging.testpress.in/p/announcements-june-2026?utm_source=fcm',
        ),
        '/home/posts/announcements-june-2026?is_short_link=true',
      );
      expect(DeepLinkHandler.resolve('/p'), '/home/posts');
      expect(DeepLinkHandler.resolve('/posts'), '/home/posts');
    });

    test('resolves exam list and sub-paths', () {
      expect(DeepLinkHandler.resolve('/exams'), '/exams');
      expect(DeepLinkHandler.resolve('/exams/available'), '/exams');
      expect(DeepLinkHandler.resolve('/exams/upcoming'), '/exams');
      expect(DeepLinkHandler.resolve('/exams/history'), '/exams');
      expect(
        DeepLinkHandler.resolve('https://staging.testpress.in/exams/'),
        '/exams',
      );
    });

    test('handles custom application schemes', () {
      expect(DeepLinkHandler.resolve('testpress://dashboard'), '/home');
      expect(
        DeepLinkHandler.resolve('testpress://study/lesson/1'),
        '/study/lesson/1',
      );
      expect(
        DeepLinkHandler.resolve('testpress://exams/chapter_content/2054'),
        '/study/lesson/2054',
      );
      expect(
        DeepLinkHandler.resolve('cortex://products/test-bundle'),
        '/store/product/test-bundle',
      );
    });

    test('resolves white-labeled tenant URLs when appHost is configured', () {
      const tenantA = 'portal.alpha.example';
      const tenantB = 'learn.beta.example';

      expect(
        DeepLinkHandler.resolve('https://$tenantA/', appHost: tenantA),
        '/home',
      );
      expect(
        DeepLinkHandler.resolve('https://$tenantA', appHost: tenantA),
        '/home',
      );
      expect(
        DeepLinkHandler.resolve('https://$tenantA/login', appHost: tenantA),
        '/login',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://$tenantA/courses/8/contents/3899?preview=true',
          appHost: tenantA,
        ),
        '/study/lesson/3899',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://$tenantA/courses/python/chapter-1/2063',
          appHost: tenantA,
        ),
        '/study/lesson/2063',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://$tenantB/p/welcome-post',
          appHost: tenantB,
        ),
        '/home/posts/welcome-post?is_short_link=true',
      );
      expect(
        DeepLinkHandler.resolve(
          'https://$tenantB/products/neet-2026',
          appHost: tenantB,
        ),
        '/store/product/neet-2026',
      );
      expect(
        DeepLinkHandler.isExternalUrl('https://$tenantA/', appHost: tenantA),
        isFalse,
      );
      expect(
        DeepLinkHandler.isExternalUrl(
          'https://$tenantA/courses/8/contents/3899',
          appHost: tenantA,
        ),
        isFalse,
      );
    });

    test('extracts the configured tenant host from institute settings', () {
      final settings = InstituteSettings.fromJson({
        'domain_url': 'https://portal.alpha.example/some/path',
      });

      expect(DeepLinkHandler.extractAppHost(settings), 'portal.alpha.example');
      expect(DeepLinkHandler.extractAppHost(null), isNull);
    });

    test('rejects spoofed host suffixes for configured tenant hosts', () {
      const tenant = 'portal.alpha.example';

      expect(
        DeepLinkHandler.tryResolve(
          'https://$tenant.evil.test/courses/8/contents/3899',
          appHost: tenant,
        ),
        isNull,
      );
      expect(
        DeepLinkHandler.tryResolve(
          'https://evil$tenant/courses/8/contents/3899',
          appHost: tenant,
        ),
        isNull,
      );
      expect(
        DeepLinkHandler.isExternalUrl(
          'https://$tenant.evil.test/courses/8/contents/3899',
          appHost: tenant,
        ),
        isTrue,
      );
      expect(
        DeepLinkHandler.tryResolve(
          'https://sub.$tenant/courses/8',
          appHost: tenant,
        ),
        '/study/course/8/chapters',
      );
    });

    test(
      'falls back safely to /home for unknown, malformed, or arbitrary URLs',
      () {
        expect(
          DeepLinkHandler.resolve(
            'https://staging.testpress.in/unknown/nonexistent/path',
          ),
          '/home',
        );
        expect(DeepLinkHandler.resolve('not-a-valid-known-path'), '/home');
        expect(DeepLinkHandler.resolve('/random/path/test'), '/home');
      },
    );

    test(
      'validates study paths and safely falls back on invalid sub-routes',
      () {
        expect(DeepLinkHandler.resolve('/study'), '/study');
        expect(
          DeepLinkHandler.resolve('/study/lesson/456'),
          '/study/lesson/456',
        );
        expect(
          DeepLinkHandler.resolve('/study/course/12/chapters/34'),
          '/study/course/12/chapters/34',
        );
        expect(
          DeepLinkHandler.resolve('/study/course/12/chapters'),
          '/study/course/12/chapters',
        );
        expect(DeepLinkHandler.resolve('/study/garbage'), '/study');
        expect(DeepLinkHandler.resolve('/study/lesson'), '/study');
        expect(
          DeepLinkHandler.resolve('testpress://study/lesson/123'),
          '/study/lesson/123',
        );
      },
    );

    test('validates discussions routes and maps sub-paths safely', () {
      expect(
        DeepLinkHandler.resolve('/discussions/doubts/12'),
        '/home/discussions/doubts/12',
      );
      expect(
        DeepLinkHandler.resolve('/discussions/doubts'),
        '/home/discussions/doubts',
      );
      expect(
        DeepLinkHandler.resolve('/discussions/forum/posts/test-slug'),
        '/home/discussions/forum/posts/test-slug',
      );
      expect(
        DeepLinkHandler.resolve('/discussions/forum'),
        '/home/discussions/forum',
      );
      expect(
        DeepLinkHandler.resolve('/discussions/unknown_subpath'),
        '/home/discussions/forum',
      );
    });

    test('validates profile and ai routes', () {
      expect(DeepLinkHandler.resolve('/profile'), '/profile');
      expect(
        DeepLinkHandler.resolve('/profile/notifications'),
        '/profile/notifications',
      );
      expect(DeepLinkHandler.resolve('/profile/settings'), '/profile/settings');
      expect(DeepLinkHandler.resolve('/profile/unknown'), '/profile');
      expect(DeepLinkHandler.resolve('/ai'), '/ai');
      expect(DeepLinkHandler.resolve('/ai/chat'), '/ai/chat');
      expect(DeepLinkHandler.resolve('/ai/history'), '/ai/history');
      expect(DeepLinkHandler.resolve('/ai/unknown'), '/ai');
    });
  });

  group('DeepLinkHandler.filterRouteByAvailability', () {
    test(
      'falls back to /study when exam tab is disabled and /study is active',
      () {
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/exams',
            showExamTab: false,
          ),
          '/study',
        );
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/exams/available',
            showExamTab: false,
          ),
          '/study',
        );
      },
    );

    test('retains /exams when exam tab is enabled', () {
      expect(
        DeepLinkHandler.filterRouteByAvailability('/exams', showExamTab: true),
        '/exams',
      );
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/exams/available',
          showExamTab: true,
        ),
        '/exams/available',
      );
    });

    test(
      'falls back to /home when store is disabled in institute settings',
      () {
        final disabledSettings = InstituteSettings.fromJson({
          'domain_url': 'https://test.com',
          'store_enabled': false,
        });
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/store/product/upsc-2026',
            settings: disabledSettings,
          ),
          '/home',
        );
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/store',
            settings: disabledSettings,
          ),
          '/home',
        );
      },
    );

    test(
      'retains store routes when store is enabled in institute settings',
      () {
        final enabledSettings = InstituteSettings.fromJson({
          'domain_url': 'https://test.com',
          'store_enabled': true,
        });
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/store/product/upsc-2026',
            settings: enabledSettings,
          ),
          '/store/product/upsc-2026',
        );
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/store',
            settings: enabledSettings,
          ),
          '/store',
        );
      },
    );

    test(
      'falls back to /home when AI tab is disabled in institute settings',
      () {
        final disabledSettings = InstituteSettings.fromJson({
          'domain_url': 'https://test.com',
          'enable_ai_chatbot': false,
        });
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/ai/chat',
            settings: disabledSettings,
          ),
          '/home',
        );
      },
    );

    test('retains AI routes when AI tab is enabled in institute settings', () {
      final enabledSettings = InstituteSettings.fromJson({
        'domain_url': 'https://test.com',
        'enable_ai_chatbot': true,
      });
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/ai/chat',
          settings: enabledSettings,
        ),
        '/ai/chat',
      );
    });

    test('falls back to /profile when certificates is disabled', () {
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/profile/certificates',
          showCertificate: false,
        ),
        '/profile',
      );
    });

    test('retains certificates when enabled', () {
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/profile/certificates',
          showCertificate: true,
        ),
        '/profile/certificates',
      );
    });

    test('falls back to /home when profile tab is disabled', () {
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/profile',
          showProfileTab: false,
        ),
        '/home',
      );
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/profile/settings',
          showProfileTab: false,
        ),
        '/home',
      );
    });

    test('retains profile routes when profile tab is enabled', () {
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/profile',
          showProfileTab: true,
        ),
        '/profile',
      );
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/profile/settings',
          showProfileTab: true,
        ),
        '/profile/settings',
      );
    });

    test(
      'falls back to /home when posts is disabled in institute settings',
      () {
        final disabledSettings = InstituteSettings.fromJson({
          'domain_url': 'https://test.com',
          'posts_enabled': false,
        });
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/home/posts/physics-notes',
            settings: disabledSettings,
          ),
          '/home',
        );
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/home/posts/fseznr?is_short_link=true',
            settings: disabledSettings,
          ),
          '/home',
        );
        expect(
          DeepLinkHandler.filterRouteByAvailability(
            '/home/posts',
            settings: disabledSettings,
          ),
          '/home',
        );
      },
    );

    test('retains post routes when posts is enabled in institute settings', () {
      final enabledSettings = InstituteSettings.fromJson({
        'domain_url': 'https://test.com',
        'posts_enabled': true,
      });
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/home/posts/physics-notes',
          settings: enabledSettings,
        ),
        '/home/posts/physics-notes',
      );
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/home/posts/fseznr?is_short_link=true',
          settings: enabledSettings,
        ),
        '/home/posts/fseznr?is_short_link=true',
      );
    });

    test('retains post routes on cold start when settings are null', () {
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/home/posts/physics-notes',
          settings: null,
        ),
        '/home/posts/physics-notes',
      );
      expect(
        DeepLinkHandler.filterRouteByAvailability(
          '/home/posts/fseznr?is_short_link=true',
          settings: null,
        ),
        '/home/posts/fseznr?is_short_link=true',
      );
    });
  });

  group('DeepLinkRule pattern matching', () {
    test('substitutes single parameter accurately', () {
      final rule = DeepLinkRule(
        '/courses/:courseId/contents/:id',
        '/study/lesson/:id',
      );
      expect(
        rule.match(['courses', '101', 'contents', '202']),
        '/study/lesson/202',
      );
      expect(rule.match(['courses', '101', 'contents']), isNull);
    });

    test('encodes special characters in substituted parameters', () {
      final rule = DeepLinkRule('/products/:slug', '/store/product/:slug');
      expect(
        rule.match(['products', 'upsc/test']),
        '/store/product/upsc%2Ftest',
      );
    });

    test('enforces allowed parameters constraint', () {
      final rule = DeepLinkRule(
        '/ai/:sub',
        '/ai/:sub',
        allowedParams: {
          ':sub': {'chat', 'history'},
        },
      );
      expect(rule.match(['ai', 'chat']), '/ai/chat');
      expect(rule.match(['ai', 'unknown']), isNull);
    });

    test('enforces excluded parameters constraint', () {
      final rule = DeepLinkRule(
        '/courses/:courseId',
        '/study/course/:courseId/chapters',
        excludedParams: {
          ':courseId': {'chapters', 'contents'},
        },
      );
      expect(
        rule.match(['courses', 'math-101']),
        '/study/course/math-101/chapters',
      );
      expect(rule.match(['courses', 'chapters']), isNull);
    });

    test('resolves standalone chapter URLs', () {
      expect(DeepLinkHandler.resolve('/chapters/45'), '/study');
      expect(
        DeepLinkHandler.resolve('https://tenant.testpress.in/chapters/45'),
        '/study',
      );
    });

    test('resolves checklist URL test cases', () {
      // Course content (video / lecture / pdf / exam)
      expect(
        DeepLinkHandler.resolve(
          'https://learn.siddhiprep.com/courses/8/contents/3899/?content_detail_v2=true',
          appHost: 'learn.siddhiprep.com',
        ),
        '/study/lesson/3899',
      );
      // Course module
      expect(
        DeepLinkHandler.resolve('/courses/8/chapters/25'),
        '/study/course/8/chapters/25',
      );
      // Course curriculum
      expect(DeepLinkHandler.resolve('/courses/8'), '/study/course/8/chapters');
      // Product
      expect(
        DeepLinkHandler.resolve('/products/neet-2026'),
        '/store/product/neet-2026',
      );
      // Blog posts
      expect(
        DeepLinkHandler.resolve('/posts/welcome-post'),
        '/home/posts/welcome-post',
      );
      expect(
        DeepLinkHandler.resolve('/p/w123'),
        '/home/posts/w123?is_short_link=true',
      );
      // Auth & dashboard
      expect(DeepLinkHandler.resolve('/login'), '/login');
      expect(DeepLinkHandler.resolve('/register'), '/signup');
      expect(DeepLinkHandler.resolve('/activate'), '/signup');
      expect(DeepLinkHandler.resolve('/learn'), '/home');
      expect(DeepLinkHandler.resolve('/dashboard'), '/home');
    });

    test('distinguishes external web URLs from internal app routes', () {
      // External URLs
      expect(DeepLinkHandler.isExternalUrl('https://google.com'), isTrue);
      expect(
        DeepLinkHandler.isExternalUrl('https://forms.google.com/d/e/1FAIpQLSc'),
        isTrue,
      );
      expect(
        DeepLinkHandler.isExternalUrl('http://example.org/survey'),
        isTrue,
      );
      expect(
        DeepLinkHandler.isExternalUrl('https://www.youtube.com/watch?v=123'),
        isTrue,
      );

      // External URLs that share path shapes with internal routes
      expect(
        DeepLinkHandler.isExternalUrl('https://evil.com/courses/8'),
        isTrue,
      );
      expect(
        DeepLinkHandler.isExternalUrl('https://udemy.com/courses/8'),
        isTrue,
      );
      expect(
        DeepLinkHandler.isExternalUrl(
          'https://learn.siddhiprep.com/posts/welcome-post',
        ),
        isTrue,
        reason: 'Treated as external when appHost is not configured',
      );
      expect(
        DeepLinkHandler.isExternalUrl(
          'https://learn.siddhiprep.com/posts/welcome-post',
          appHost: 'learn.siddhiprep.com',
        ),
        isFalse,
        reason: 'Treated as internal when appHost matches configured tenant',
      );

      // Internal routes and deep links
      expect(
        DeepLinkHandler.isExternalUrl('https://staging.testpress.in/courses/8'),
        isFalse,
      );
      expect(
        DeepLinkHandler.isExternalUrl('https://staging.testpress.in'),
        isFalse,
      );
      expect(DeepLinkHandler.isExternalUrl('/courses/8'), isFalse);
      expect(DeepLinkHandler.isExternalUrl('/home'), isFalse);
      expect(
        DeepLinkHandler.isExternalUrl('mailto:support@testpress.in'),
        isFalse,
      );
      expect(DeepLinkHandler.isExternalUrl(null), isFalse);
      expect(DeepLinkHandler.isExternalUrl(''), isFalse);
    });

    test(
      'tryResolve returns internal route or null for external destinations',
      () {
        expect(DeepLinkHandler.tryResolve('/login'), '/login');
        expect(
          DeepLinkHandler.tryResolve('https://staging.testpress.in/courses/8'),
          '/study/course/8/chapters',
        );
        expect(DeepLinkHandler.tryResolve('https://google.com'), isNull);
        expect(
          DeepLinkHandler.tryResolve('https://forms.google.com/xyz'),
          isNull,
        );
        expect(
          DeepLinkHandler.tryResolve('https://evil.com/courses/8'),
          isNull,
        );
        expect(
          DeepLinkHandler.tryResolve(
            'https://learn.siddhiprep.com/posts/welcome-post',
            appHost: 'learn.siddhiprep.com',
          ),
          '/home/posts/welcome-post',
        );
        expect(DeepLinkHandler.tryResolve(null), isNull);
        expect(DeepLinkHandler.tryResolve('   '), isNull);
      },
    );

    test(
      'rejects evil host / suffix spoofing domains and classifies them as external',
      () {
        // Domains that end with 'testpress.in' but are not testpress.in or a subdomain of it
        const evilDomains = [
          'https://eviltestpress.in',
          'https://nottestpress.in',
          'https://faketestpress.in',
          'https://attacker-testpress.in',
        ];

        for (final evilUrl in evilDomains) {
          expect(
            DeepLinkHandler.tryResolve(evilUrl),
            isNull,
            reason: '$evilUrl should not resolve to internal route',
          );
          expect(
            DeepLinkHandler.isExternalUrl(evilUrl),
            isTrue,
            reason: '$evilUrl should be treated as external URL',
          );
        }

        // Legitimate testpress hosts resolve to defaultRoute
        expect(DeepLinkHandler.tryResolve('https://testpress.in'), '/home');
        expect(
          DeepLinkHandler.tryResolve('https://demo.testpress.in'),
          '/home',
        );
        expect(
          DeepLinkHandler.tryResolve('https://staging.testpress.in'),
          '/home',
        );
      },
    );

    test(
      'resolves tenant domain root URL to defaultRoute and not external',
      () {
        const tenantHost = 'custom.tenant.com';

        // Both with and without trailing slash
        expect(
          DeepLinkHandler.tryResolve(
            'https://custom.tenant.com',
            appHost: tenantHost,
          ),
          '/home',
        );
        expect(
          DeepLinkHandler.tryResolve(
            'https://custom.tenant.com/',
            appHost: tenantHost,
          ),
          '/home',
        );
        expect(
          DeepLinkHandler.isExternalUrl(
            'https://custom.tenant.com',
            appHost: tenantHost,
          ),
          isFalse,
        );
        expect(
          DeepLinkHandler.isExternalUrl(
            'https://custom.tenant.com/',
            appHost: tenantHost,
          ),
          isFalse,
        );
      },
    );
  });
}
