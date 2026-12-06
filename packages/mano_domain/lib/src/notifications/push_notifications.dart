/// What the operating system allows the app to show.
enum PushPermission {
  notDetermined,
  denied,
  authorized,
  provisional,
  unavailable,
}

/// The platform a device token belongs to.
enum PushPlatform { android, ios }

/// The APNs environment a token belongs to; null for Android.
enum PushEnvironment { sandbox, production }

/// A notification shown while the app is open or opened from a tap.
final class PushNotification {
  const PushNotification({
    required this.title,
    required this.body,
    this.kind,
    this.deepLink,
    this.data = const {},
  });

  final String title;
  final String body;
  final String? kind;
  final String? deepLink;
  final Map<String, String> data;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PushNotification &&
          title == other.title &&
          body == other.body &&
          kind == other.kind &&
          deepLink == other.deepLink &&
          _sameData(data, other.data);

  @override
  int get hashCode => Object.hash(title, body, kind, deepLink, data.length);

  @override
  String toString() => 'PushNotification(kind: $kind, deepLink: $deepLink)';
}

/// A token the backend can use to reach this device.
final class PushToken {
  const PushToken({
    required this.value,
    required this.platform,
    this.apnsEnvironment,
  });

  final String value;
  final PushPlatform platform;
  final PushEnvironment? apnsEnvironment;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PushToken &&
          value == other.value &&
          platform == other.platform &&
          apnsEnvironment == other.apnsEnvironment;

  @override
  int get hashCode => Object.hash(value, platform, apnsEnvironment);

  @override
  String toString() => 'PushToken(platform: $platform)';
}

/// The device's push capability: permission, tokens and incoming messages.
abstract interface class PushNotifications {
  /// Asks the OS for permission; safe to call again after a denial.
  Future<PushPermission> requestPermission();

  /// The current APNs token on iOS, FCM registration token on Android.
  Future<PushToken?> token();

  /// Token changes; Android only, since APNs does not expose a refresh stream.
  Stream<PushToken> get tokenRefreshes;

  /// Notifications received while the app is in the foreground.
  Stream<PushNotification> get foregroundMessages;

  /// The notification that opened the app, then taps while it is running.
  Stream<PushNotification> get notificationTaps;

  /// Removes the FCM token; safe when no token exists.
  Future<void> deleteToken();
}

bool _sameData(Map<String, String> a, Map<String, String> b) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) return false;
  }
  return true;
}
