import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:mano_domain/mano_domain.dart';

/// [PushNotifications] on Firebase Messaging.
///
/// Android registers an FCM token; iOS registers the APNs token, because the
/// backend sends iOS directly through APNs. Both platforms need their native
/// Firebase config file: `google-services.json` on Android and
/// `GoogleService-Info.plist` on iOS.
final class FirebasePushNotifications implements PushNotifications {
  FirebaseMessaging? _messaging;
  Future<FirebaseMessaging>? _readyFuture;
  bool _unavailable = false;

  Future<FirebaseMessaging> _ready() {
    if (_unavailable) return Future.error(const _FirebaseUnavailable());
    return _readyFuture ??= _initialize();
  }

  Future<FirebaseMessaging> _initialize() async {
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      final messaging = _messaging ??= FirebaseMessaging.instance;
      try {
        await messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      } on Object {
        // Android does not implement foreground presentation options.
      }
      return messaging;
    } on Object catch (error) {
      _unavailable = true;
      debugPrint('push: Firebase is not configured: $error');
      throw const _FirebaseUnavailable();
    }
  }

  @override
  Future<PushPermission> requestPermission() async {
    try {
      final messaging = await _ready();
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      return _permission(settings.authorizationStatus);
    } on Object {
      return PushPermission.unavailable;
    }
  }

  @override
  Future<PushToken?> token() async {
    try {
      final messaging = await _ready();
      if (Platform.isIOS) return await _apnsToken(messaging);
      // ignore: deprecated_member_use
      final value = await messaging.getToken();
      if (value == null || value.isEmpty) return null;
      return PushToken(value: value, platform: PushPlatform.android);
    } on Object {
      return null;
    }
  }

  @override
  Stream<PushToken> get tokenRefreshes async* {
    try {
      final messaging = await _ready();
      if (Platform.isIOS) return;
      // ignore: deprecated_member_use
      await for (final value in messaging.onTokenRefresh) {
        if (value.isNotEmpty) {
          yield PushToken(value: value, platform: PushPlatform.android);
        }
      }
    } on Object {
      return;
    }
  }

  @override
  Stream<PushNotification> get foregroundMessages async* {
    try {
      await _ready();
      await for (final message in FirebaseMessaging.onMessage) {
        yield _toNotification(message);
      }
    } on Object {
      return;
    }
  }

  @override
  Stream<PushNotification> get notificationTaps async* {
    try {
      final messaging = await _ready();
      final initial = await messaging.getInitialMessage();
      if (initial != null) yield _toNotification(initial);
      await for (final message in FirebaseMessaging.onMessageOpenedApp) {
        yield _toNotification(message);
      }
    } on Object {
      return;
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      final messaging = await _ready();
      // ignore: deprecated_member_use
      await messaging.deleteToken();
    } on Object {
      return;
    }
  }

  Future<PushToken?> _apnsToken(FirebaseMessaging messaging) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final value = await messaging.getAPNSToken();
      if (value != null && value.isNotEmpty) {
        return PushToken(
          value: value,
          platform: PushPlatform.ios,
          apnsEnvironment: kReleaseMode || kProfileMode
              ? PushEnvironment.production
              : PushEnvironment.sandbox,
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    return null;
  }

  PushPermission _permission(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
    AuthorizationStatus.denied => PushPermission.denied,
    AuthorizationStatus.authorized => PushPermission.authorized,
    AuthorizationStatus.provisional => PushPermission.provisional,
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
  };

  PushNotification _toNotification(RemoteMessage message) {
    final data = <String, String>{};
    for (final entry in message.data.entries) {
      data[entry.key] = '${entry.value}';
    }

    final rawMano = message.data['mano'];
    data.remove('mano');
    final mano = _manoObject(rawMano);
    if (mano != null) {
      final nestedData = mano.remove('data');
      if (nestedData is Map) {
        for (final entry in nestedData.entries) {
          data['${entry.key}'] = '${entry.value}';
        }
      }
      for (final entry in mano.entries) {
        data[entry.key] = '${entry.value}';
      }
    }

    final notification = message.notification;
    return PushNotification(
      title: notification?.title ?? data.remove('title') ?? '',
      body: notification?.body ?? data.remove('body') ?? '',
      kind: data.remove('kind') ?? data.remove('type'),
      deepLink: data.remove('deepLink'),
      data: data,
    );
  }

  Map<String, dynamic>? _manoObject(Object? raw) {
    if (raw is Map) return raw.cast<String, dynamic>();
    if (raw is! String || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return decoded.cast<String, dynamic>();
    } on FormatException {
      return null;
    }
    return null;
  }
}

final class _FirebaseUnavailable implements Exception {
  const _FirebaseUnavailable();
}
