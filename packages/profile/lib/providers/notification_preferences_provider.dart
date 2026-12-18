import 'dart:developer' as dev;

import 'package:core/data/data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum NotificationPreferenceType {
  liveClassReminders,
  testAssessmentAlerts,
  announcementsUpdates,
  achievementsBadges,
}

@immutable
class NotificationPreferencesState {
  const NotificationPreferencesState({
    required this.liveClassReminders,
    required this.testAssessmentAlerts,
    required this.announcementsUpdates,
    required this.achievementsBadges,
  });

  const NotificationPreferencesState.defaults()
    : liveClassReminders = true,
      testAssessmentAlerts = true,
      announcementsUpdates = false,
      achievementsBadges = true;

  factory NotificationPreferencesState.fromStorage(SharedPreferences storage) {
    return const NotificationPreferencesState.defaults().copyWith(
      liveClassReminders: _read(
        storage,
        NotificationPreferenceType.liveClassReminders,
      ),
      testAssessmentAlerts: _read(
        storage,
        NotificationPreferenceType.testAssessmentAlerts,
      ),
      announcementsUpdates: _read(
        storage,
        NotificationPreferenceType.announcementsUpdates,
      ),
      achievementsBadges: _read(
        storage,
        NotificationPreferenceType.achievementsBadges,
      ),
    );
  }

  /// Reads native storage when called outside the app's Riverpod scope.
  static Future<NotificationPreferencesState> loadFromDisk() async {
    final storage = await SharedPreferences.getInstance();
    await storage.reload();
    return NotificationPreferencesState.fromStorage(storage);
  }

  final bool liveClassReminders;
  final bool testAssessmentAlerts;
  final bool announcementsUpdates;
  final bool achievementsBadges;

  bool isEnabled(NotificationPreferenceType type) => switch (type) {
    NotificationPreferenceType.liveClassReminders => liveClassReminders,
    NotificationPreferenceType.testAssessmentAlerts => testAssessmentAlerts,
    NotificationPreferenceType.announcementsUpdates => announcementsUpdates,
    NotificationPreferenceType.achievementsBadges => achievementsBadges,
  };

  NotificationPreferencesState toggle(NotificationPreferenceType type) {
    return switch (type) {
      NotificationPreferenceType.liveClassReminders => copyWith(
        liveClassReminders: !liveClassReminders,
      ),
      NotificationPreferenceType.testAssessmentAlerts => copyWith(
        testAssessmentAlerts: !testAssessmentAlerts,
      ),
      NotificationPreferenceType.announcementsUpdates => copyWith(
        announcementsUpdates: !announcementsUpdates,
      ),
      NotificationPreferenceType.achievementsBadges => copyWith(
        achievementsBadges: !achievementsBadges,
      ),
    };
  }

  NotificationPreferencesState copyWith({
    bool? liveClassReminders,
    bool? testAssessmentAlerts,
    bool? announcementsUpdates,
    bool? achievementsBadges,
  }) {
    return NotificationPreferencesState(
      liveClassReminders: liveClassReminders ?? this.liveClassReminders,
      testAssessmentAlerts: testAssessmentAlerts ?? this.testAssessmentAlerts,
      announcementsUpdates: announcementsUpdates ?? this.announcementsUpdates,
      achievementsBadges: achievementsBadges ?? this.achievementsBadges,
    );
  }
}

class NotificationPreferencesNotifier
    extends StateNotifier<NotificationPreferencesState> {
  NotificationPreferencesNotifier(this._storage)
    : super(NotificationPreferencesState.fromStorage(_storage));

  final SharedPreferences _storage;
  Future<void> _pendingWrite = Future.value();

  Future<void> toggle(NotificationPreferenceType type) {
    // Calculate the next value after the previous write has settled.
    return _pendingWrite = _pendingWrite.then((_) async {
      if (!mounted) return;
      final updated = state.toggle(type);
      try {
        final saved = await _storage.setBool(
          _key(type),
          updated.isEnabled(type),
        );
        if (!saved) throw StateError('Notification preference write failed');
        if (mounted) state = updated;
      } catch (error, stackTrace) {
        dev.log(
          'Failed to save notification preference',
          name: 'NotificationPreferencesNotifier',
          error: error,
          stackTrace: stackTrace,
        );
      }
    });
  }
}

String _key(NotificationPreferenceType type) =>
    'notification_preferences.${type.name}';

bool? _read(SharedPreferences storage, NotificationPreferenceType type) {
  final value = storage.get(_key(type));
  return value is bool ? value : null;
}

final notificationPreferencesProvider =
    StateNotifierProvider<
      NotificationPreferencesNotifier,
      NotificationPreferencesState
    >(
      (ref) =>
          NotificationPreferencesNotifier(ref.watch(sharedPreferencesProvider)),
    );
