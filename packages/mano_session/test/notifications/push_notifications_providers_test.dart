import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_session/mano_session.dart';

final class _FakePushNotifications implements PushNotifications {
  _FakePushNotifications();

  PushPermission permission = PushPermission.authorized;
  PushToken? currentToken = const PushToken(
    value: 'token-1',
    platform: PushPlatform.android,
  );
  int requests = 0;
  final _refreshes = StreamController<PushToken>.broadcast();

  void emit(PushToken token) {
    currentToken = token;
    _refreshes.add(token);
  }

  @override
  Future<PushPermission> requestPermission() async {
    requests++;
    return permission;
  }

  @override
  Future<PushToken?> token() async => currentToken;

  @override
  Stream<PushToken> get tokenRefreshes => _refreshes.stream;

  @override
  Stream<PushNotification> get foregroundMessages => const Stream.empty();

  final taps = StreamController<PushNotification>.broadcast();

  @override
  Stream<PushNotification> get notificationTaps => taps.stream;

  @override
  Future<void> deleteToken() async {}
}

ManoConfig _config({required bool push}) => ManoConfig(
  gatewayGraphQlUrl: 'http://gw/graphql',
  appRole: ManoRole.requester,
  pushNotificationsEnabled: push,
);

ProviderContainer _container(
  _FakePushNotifications push, {
  required bool enabled,
}) => ProviderContainer.test(
  overrides: [
    manoConfigProvider.overrideWithValue(_config(push: enabled)),
    pushNotificationsServiceProvider.overrideWithValue(push),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('disabled builds do not touch Firebase or ask permission', () async {
    final push = _FakePushNotifications();
    final c = _container(push, enabled: false);
    addTearDown(c.dispose);

    final permission = await c
        .read(pushNotificationsProvider.notifier)
        .requestPermission();

    expect(permission, PushPermission.unavailable);
    expect(push.requests, 0);
    expect(c.read(pushNotificationsProvider).token, isNull);
  });

  test('authorized permission stores the current token', () async {
    final push = _FakePushNotifications();
    final c = _container(push, enabled: true);
    addTearDown(c.dispose);

    final permission = await c
        .read(pushNotificationsProvider.notifier)
        .requestPermission();

    expect(permission, PushPermission.authorized);
    expect(push.requests, 1);
    expect(
      c.read(pushNotificationsProvider).permission,
      PushPermission.authorized,
    );
    expect(c.read(pushNotificationsProvider).token?.value, 'token-1');
  });

  test('start follows token refreshes', () async {
    final push = _FakePushNotifications();
    final c = _container(push, enabled: true);
    addTearDown(c.dispose);

    await c.read(pushNotificationsProvider.notifier).start();
    expect(c.read(pushNotificationsProvider).token?.value, 'token-1');

    push.emit(
      const PushToken(value: 'token-2', platform: PushPlatform.android),
    );
    await Future<void>.delayed(Duration.zero);

    expect(c.read(pushNotificationsProvider).token?.value, 'token-2');
  });

  test('push deep links keep only in-app routes', () async {
    final push = _FakePushNotifications();
    final c = _container(push, enabled: true);
    addTearDown(c.dispose);
    final links = <String>[];
    c.listen(pushDeepLinksProvider, (_, next) {
      if (next case AsyncData(:final value)) links.add(value);
    });
    await Future<void>.delayed(Duration.zero);

    for (final link in ['/jobs/1', '//evil.com/x', 'https://evil.com', null]) {
      push.taps.add(PushNotification(title: '', body: '', deepLink: link));
    }
    push.taps.addError(Exception('boom'));
    await Future<void>.delayed(Duration.zero);

    expect(links, ['/jobs/1']);
  });
}
