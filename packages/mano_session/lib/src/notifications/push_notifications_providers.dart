import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_domain/mano_domain.dart';

import '../session_providers.dart';
import 'device_registration.dart';

/// The Firebase Messaging adapter; tests override this.
final pushNotificationsServiceProvider = Provider<PushNotifications>(
  (ref) => FirebasePushNotifications(),
);

/// What the app knows about this device's push permission and token.
final class PushNotificationsState {
  const PushNotificationsState({
    this.permission = PushPermission.notDetermined,
    this.token,
  });

  final PushPermission permission;
  final PushToken? token;

  PushNotificationsState copyWith({
    PushPermission? permission,
    PushToken? token,
  }) => PushNotificationsState(
    permission: permission ?? this.permission,
    token: token ?? this.token,
  );
}

final class PushNotificationsController
    extends Notifier<PushNotificationsState> {
  StreamSubscription<PushToken>? _refreshes;
  AppLifecycleListener? _lifecycle;
  bool _started = false;

  bool get _enabled => ref.read(manoConfigProvider).pushNotificationsEnabled;

  @override
  PushNotificationsState build() {
    ref.onDispose(() {
      unawaited(_refreshes?.cancel());
      _lifecycle?.dispose();
    });
    return const PushNotificationsState();
  }

  /// Initializes Firebase and watches token changes. Does not ask permission.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    if (!_enabled) return;

    final service = ref.read(pushNotificationsServiceProvider);
    _refreshes = service.tokenRefreshes.listen(
      (token) => state = state.copyWith(token: token),
      onError: (Object e) => debugPrint('Push token refresh failed: $e'),
    );
    // iOS does not expose APNs token refreshes; re-read it on resume.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_refreshToken()),
    );
    await _refreshToken();
  }

  /// Shows the OS permission prompt and stores the resulting token.
  Future<PushPermission> requestPermission() async {
    if (!_enabled) return PushPermission.unavailable;
    final permission = await ref
        .read(pushNotificationsServiceProvider)
        .requestPermission();
    state = state.copyWith(permission: permission);
    await _refreshToken();
    return permission;
  }

  Future<void> _refreshToken() async {
    if (!_enabled) return;
    final token = await ref.read(pushNotificationsServiceProvider).token();
    if (token != null) state = state.copyWith(token: token);
  }
}

final pushNotificationsProvider =
    NotifierProvider<PushNotificationsController, PushNotificationsState>(
      PushNotificationsController.new,
    );

/// Starts the controller once; the app roots watch it when push is enabled.
final pushNotificationsStartupProvider = Provider<void>((ref) {
  if (!ref.watch(manoConfigProvider).pushNotificationsEnabled) return;
  unawaited(ref.read(pushNotificationsProvider.notifier).start());
  ref.watch(deviceRegistrationProvider);
});

/// Notifications received in the foreground.
final pushForegroundMessagesProvider = StreamProvider<PushNotification>((ref) {
  if (!ref.watch(manoConfigProvider).pushNotificationsEnabled) {
    return const Stream.empty();
  }
  return ref.watch(pushNotificationsServiceProvider).foregroundMessages;
});

/// In-app deep links from the notification that opened the app, then from taps.
final pushDeepLinksProvider = StreamProvider<String>((ref) {
  if (!ref.watch(manoConfigProvider).pushNotificationsEnabled) {
    return const Stream.empty();
  }
  return ref
      .watch(pushNotificationsServiceProvider)
      .notificationTaps
      .map((tap) => tap.deepLink)
      .where((l) => l != null && l.startsWith('/') && !l.startsWith('//'))
      .cast<String>();
});
