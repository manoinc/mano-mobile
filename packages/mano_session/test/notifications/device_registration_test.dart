import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_session/mano_session.dart';

final class _Push implements PushNotifications {
  final refreshes = StreamController<PushToken>.broadcast();

  @override
  Future<PushPermission> requestPermission() async => PushPermission.authorized;

  @override
  Future<PushToken?> token() async => _token('t-1');

  @override
  Stream<PushToken> get tokenRefreshes => refreshes.stream;

  @override
  Stream<PushNotification> get foregroundMessages => const Stream.empty();

  @override
  Stream<PushNotification> get notificationTaps => const Stream.empty();

  @override
  Future<void> deleteToken() async {}
}

final class _Registry implements DeviceRegistry {
  _Registry(this.log, {this.hangs = false, this.fails = false});

  final List<String> log;
  final bool hangs;
  final bool fails;

  @override
  Future<Result<String, DataFailure>> register(PushToken token) async {
    log.add('register ${token.value}');
    return fails ? const Err(DataUnavailable()) : Ok('d-${token.value}');
  }

  @override
  Future<Result<void, DataFailure>> unregister(String deviceId) {
    log.add('unregister $deviceId');
    return hangs ? Completer<Never>().future : Future.value(const Ok(null));
  }
}

final class _Sessions extends Fake implements SessionRepository {
  _Sessions(this.log);

  final List<String> log;

  @override
  Future<Result<Session?, AuthFailure>> restore() async => const Ok(null);

  @override
  Future<void> signOut() async => log.add('sign out');
}

PushToken _token(String value) =>
    PushToken(value: value, platform: PushPlatform.android);

Session _session(String subject, {String access = 'access-1'}) => Session(
  user: AuthenticatedUser(subject: subject, roles: const {}),
  accessToken: access,
  expiresAt: DateTime.now().add(const Duration(minutes: 5)),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> log;
  late _Push push;

  Future<ProviderContainer> started({
    bool hangs = false,
    bool fails = false,
  }) async {
    log = [];
    push = _Push();
    final c = ProviderContainer.test(
      overrides: [
        manoConfigProvider.overrideWithValue(
          const ManoConfig(
            gatewayGraphQlUrl: 'http://gw/graphql',
            appRole: ManoRole.requester,
            pushNotificationsEnabled: true,
          ),
        ),
        pushNotificationsServiceProvider.overrideWithValue(push),
        deviceRegistryProvider.overrideWithValue(
          _Registry(log, hangs: hangs, fails: fails),
        ),
        sessionRepositoryProvider.overrideWithValue(_Sessions(log)),
      ],
    );
    await c.read(sessionProvider.future);
    c.listen(pushNotificationsStartupProvider, (_, _) {});
    await pumpEventQueue();
    return c;
  }

  test('nobody signed in, nothing is registered', () async {
    await started();

    expect(log, isEmpty);
  });

  test('signing in registers the device, once per account', () async {
    final c = await started();
    final session = c.read(sessionProvider.notifier);

    session.adopt(_session('u-1'));
    await pumpEventQueue();
    // A renewed token is the same person.
    session.adopt(_session('u-1', access: 'access-2'));
    await pumpEventQueue();

    expect(log, ['register t-1']);
  });

  test('a new token is registered again', () async {
    final c = await started();
    c.read(sessionProvider.notifier).adopt(_session('u-1'));
    await pumpEventQueue();

    push.refreshes.add(_token('t-2'));
    await pumpEventQueue();

    expect(log, ['register t-1', 'register t-2']);
  });

  test('signing out unregisters while the session still counts', () async {
    final c = await started();
    c.read(sessionProvider.notifier).adopt(_session('u-1'));
    await pumpEventQueue();
    log.clear();

    await c.read(sessionProvider.notifier).signOut();

    expect(log, ['unregister d-t-1', 'sign out']);
    expect(c.read(sessionProvider).value, isA<SignedOut>());
  });

  test('a device that never registered has nothing to unregister', () async {
    final c = await started(fails: true);
    c.read(sessionProvider.notifier).adopt(_session('u-1'));
    await pumpEventQueue();
    log.clear();

    await c.read(sessionProvider.notifier).signOut();

    expect(log, ['sign out']);
  });

  testWidgets('a gateway that never answers does not hold the sign-out', (
    tester,
  ) async {
    late ProviderContainer c;
    await tester.runAsync(() async {
      c = await started(hangs: true);
      c.read(sessionProvider.notifier).adopt(_session('u-1'));
      await pumpEventQueue();
    });

    unawaited(c.read(sessionProvider.notifier).signOut());
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();

    expect(log.last, 'sign out');
    expect(c.read(sessionProvider).value, isA<SignedOut>());
  });
}
