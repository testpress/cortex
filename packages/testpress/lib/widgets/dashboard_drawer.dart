import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:profile/profile.dart';
import 'package:courses/courses.dart';
import 'package:core/data/data.dart';

import 'christmas_decorations.dart';
import 'festive_occasion_meta.dart';
import 'festive_sidebar_card.dart';
import 'forum_password_gate.dart';

class DashboardDrawer extends ConsumerStatefulWidget {
  const DashboardDrawer({super.key, this.isLandscape = false});

  final bool isLandscape;

  @override
  ConsumerState<DashboardDrawer> createState() => _DashboardDrawerState();
}

class _DashboardDrawerState extends ConsumerState<DashboardDrawer> {
  static const int _themeToggleTarget = 2;
  static const Duration _themeToggleTimeout = Duration(seconds: 10);
  static const int _versionTapTarget = 7;
  static const Duration _versionTapTimeout = Duration(seconds: 2);

  int _themeToggleCount = 0;
  DateTime? _lastThemeToggleAt;
  int _versionTapCount = 0;
  DateTime? _lastVersionTapAt;

  void _handleThemeToggle() {
    final now = DateTime.now();
    if (_lastThemeToggleAt == null ||
        now.difference(_lastThemeToggleAt!) > _themeToggleTimeout) {
      _themeToggleCount = 0;
    }
    _lastThemeToggleAt = now;
    _themeToggleCount++;
    _versionTapCount = 0;
    _lastVersionTapAt = null;

    final currentMode = ref.read(designModeProvider);
    final newMode = currentMode == DesignMode.dark
        ? DesignMode.light
        : DesignMode.dark;
    ref.read(appearanceSettingsNotifierProvider.notifier).updateMode(newMode);
  }

  void _handleVersionTap() {
    final now = DateTime.now();
    if (_themeToggleCount < _themeToggleTarget ||
        _lastThemeToggleAt == null ||
        now.difference(_lastThemeToggleAt!) > _themeToggleTimeout) {
      _themeToggleCount = 0;
      _versionTapCount = 0;
      return;
    }

    if (_lastVersionTapAt == null ||
        now.difference(_lastVersionTapAt!) > _versionTapTimeout) {
      _versionTapCount = 0;
    }
    _lastVersionTapAt = now;
    _versionTapCount++;

    if (_versionTapCount < _versionTapTarget) return;

    _themeToggleCount = 0;
    _lastThemeToggleAt = null;
    _versionTapCount = 0;
    _lastVersionTapAt = null;
    final isBlocked = ref.read(screenshotBlockProvider.notifier).toggle();
    final design = Design.of(context);
    AppToast.show(
      context,
      message: isBlocked
          ? 'Screenshot protection enabled'
          : 'Screenshot protection disabled',
      icon: isBlocked ? LucideIcons.shieldCheck : LucideIcons.shieldOff,
      iconColor: isBlocked ? design.colors.success : design.colors.textTertiary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final isOpen = ref.watch(isHomeDrawerOpenProvider);

    final l10n = L10n.of(context);
    final version = ref.watch(appVersionProvider).value ?? '...';
    final settings = ref.watch(instituteSettingsProvider);
    final enableCustomTest = settings?.enableCustomTest ?? false;
    final postsEnabled = settings?.postsEnabled ?? false;
    final forumEnabled = settings?.forumEnabled ?? false;
    final bookmarksEnabled = settings?.bookmarksEnabled ?? false;
    final helpdeskEnabled = settings?.helpdeskEnabled ?? false;
    final messagesEnabled = settings?.messagesEnabled ?? false;
    final studentNotesEnabled = settings?.studentNotesEnabled ?? false;
    final enableStudentReport = !(settings?.disableStudentReport ?? false);
    final analyticsEnabled = !(settings?.disableStudentAnalytics ?? false);
    final qotdEnabled = settings?.qotdEnabled ?? false;

    final bookmarksLabel = settings?.bookmarksLabel?.trim();
    final displayBookmarksLabel =
        (bookmarksLabel != null && bookmarksLabel.isNotEmpty)
        ? bookmarksLabel
        : l10n.drawerBookmark;

    final postsLabel = settings?.postsLabel?.trim();
    final displayPostsLabel = (postsLabel != null && postsLabel.isNotEmpty)
        ? postsLabel
        : l10n.drawerPosts;

    final forumLabel = settings?.forumLabel?.trim();
    final displayForumLabel = (forumLabel != null && forumLabel.isNotEmpty)
        ? forumLabel
        : l10n.drawerForum;

    final messagesLabel = settings?.messagesLabel?.trim();
    final displayMessagesLabel =
        (messagesLabel != null && messagesLabel.isNotEmpty)
        ? messagesLabel
        : l10n.drawerMessages;

    final studentNotesLabel = settings?.studentNotesLabel?.trim();
    final displayStudentNotesLabel =
        (studentNotesLabel != null && studentNotesLabel.isNotEmpty)
        ? studentNotesLabel
        : l10n.notes;

    final activeOccasion = ref.watch(activeFestiveOccasionProvider);
    final isChristmas = activeOccasion == 'christmas';

    return AppDrawer(
      isOpen: isOpen,
      fullPage: false,
      slideFromRight: false,
      title: l10n.drawerMenuTitle,
      edgeOverlayBuilder: isChristmas
          ? (_) => DashboardDrawerSanta(isOpen: isOpen)
          : null,
      footer: activeOccasion != null && !isChristmas
          ? FestiveSidebarCard(occasion: activeOccasion, isOpen: isOpen)
          : null,
      onClose: () {
        ref.read(isHomeDrawerOpenProvider.notifier).state = false;
      },
      sections: [
        AppDrawerSection(
          items: [
            if (studentNotesEnabled)
              AppDrawerItem(
                icon: LucideIcons.penSquare,
                label: displayStudentNotesLabel,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/student-notes');
                },
              ),
            if (bookmarksEnabled)
              AppDrawerItem(
                icon: LucideIcons.bookmark,
                label: displayBookmarksLabel,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/bookmarks');
                },
              ),
            if (postsEnabled)
              AppDrawerItem(
                icon: LucideIcons.fileText,
                label: displayPostsLabel,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/home/posts');
                },
              ),
            if (AppConfig.showBrilliantPalaAnnouncements)
              AppDrawerItem(
                icon: LucideIcons.bell,
                label: l10n.drawerBrilliantPalaAnnouncements,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/brilliant-pala/announcements');
                },
              ),

            if (AppConfig.enableLiveClasses)
              AppDrawerItem(
                icon: LucideIcons.radio,
                label: l10n.drawerLiveClasses,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/live-classes');
                },
              ),

            if (analyticsEnabled)
              AppDrawerItem(
                icon: LucideIcons.pieChart,
                label: l10n.drawerAnalytics,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/exams/analytics');
                },
              ),
            if (forumEnabled)
              AppDrawerItem(
                icon: LucideIcons.messageSquare,
                label: displayForumLabel,
                action: () async {
                  final router = GoRouter.of(context);
                  final stepUpAuth = ref.read(stepUpAuthProvider.notifier);
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  if (!context.mounted) return;
                  final verified = await ensureForumAccess(
                    context,
                    stepUpAuth: stepUpAuth,
                  );
                  if (verified) {
                    router.go('/home/discussions/forum');
                  }
                },
              ),
            if (helpdeskEnabled)
              AppDrawerItem(
                icon: LucideIcons.messageCircleQuestionMark,
                label: l10n.drawerDoubts,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.go('/home/discussions/doubts');
                },
              ),
            if (enableStudentReport)
              AppDrawerItem(
                icon: LucideIcons.fileChartColumn,
                label: l10n.drawerMyReport,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/my-report');
                },
              ),
            if (qotdEnabled)
              AppDrawerItem(
                icon: LucideIcons.calendar,
                label: l10n.qotdTitle,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/qotd');
                },
              ),
            if (AppConfig.showExamResults)
              AppDrawerItem(
                icon: LucideIcons.chartNoAxesColumn,
                label: l10n.drawerMyResults,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/my-results');
                },
              ),
            if (enableCustomTest)
              AppDrawerItem(
                icon: LucideIcons.wandSparkles,
                label: l10n.drawerCustomExam,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/exams/create-custom-exam');
                },
              ),

            if (AppConfig.enableOfflineExams)
              AppDrawerItem(
                icon: LucideIcons.clipboardCheck,
                label: l10n.drawerOfflineExams,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/exams/offline');
                },
              ),

            AppDrawerItem(
              icon: LucideIcons.download,
              label: l10n.downloadsTitle,
              action: () {
                ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                context.push('/downloads');
              },
            ),
          ],
        ),
        AppDrawerSection(
          items: [
            if (!AppConfig.showProfileTab)
              AppDrawerItem(
                icon: LucideIcons.user,
                label: l10n.drawerProfile,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/profile');
                },
              ),
            AppDrawerItem(
              icon: LucideIcons.settings,
              label: l10n.drawerSettings,
              action: () {
                ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                context.push('/profile/settings');
              },
            ),
            AppDrawerItem(
              icon: LucideIcons.lock,
              label: l10n.drawerLoginActivity,
              action: () {
                ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                context.push('/profile/login-activity');
              },
            ),
            if (ref.watch(isAuthenticatedProvider))
              AppDrawerItem(
                icon: LucideIcons.logOut,
                label: l10n.drawerLogout,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  ref.read(isLogoutSheetOpenProvider.notifier).state = true;
                },
                isRed: true,
              )
            else
              AppDrawerItem(
                icon: LucideIcons.logIn,
                label: l10n.loginButton,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  final currentLocation = GoRouterState.of(
                    context,
                  ).uri.toString();
                  final encoded = Uri.encodeComponent(currentLocation);
                  context.push('/login?redirect=$encoded');
                },
              ),
          ],
        ),
        AppDrawerSection(
          items: [
            if (messagesEnabled)
              AppDrawerItem(
                icon: LucideIcons.messagesSquare,
                label: displayMessagesLabel,
                action: () {
                  ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                  context.push('/messages');
                },
              ),
            AppDrawerItem(
              icon: LucideIcons.shield,
              label: l10n.drawerPrivacy,
              action: () {
                ref.read(isHomeDrawerOpenProvider.notifier).state = false;
                Navigator.of(
                  context,
                  rootNavigator: true,
                ).push(AppRoute(page: const PrivacyPolicyScreen()));
              },
            ),
            AppDrawerItem(
              icon: design.isDark ? LucideIcons.sun : LucideIcons.moon,
              label: design.isDark
                  ? l10n.drawerThemeLight
                  : l10n.drawerThemeDark,
              action: _handleThemeToggle,
              keepMenuOpen: true,
            ),
            AppDrawerItem(
              icon: LucideIcons.info,
              label: l10n.drawerVersion(version),
              action: _handleVersionTap,
              isMuted: true,
              keepMenuOpen: true,
            ),
          ],
        ),
      ],
    );
  }
}
