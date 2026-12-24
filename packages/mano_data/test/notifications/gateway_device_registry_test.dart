import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_domain/mano_domain.dart';
import 'package:test/test.dart';

void main() {
  late List<Map<String, dynamic>> sent;

  GatewayDeviceRegistry registryFor(
    String role, {
    Object data = const {
      'registerDevice': {'id': 'd-1'},
      'unregisterDevice': true,
    },
    int status = 200,
  }) {
    sent = [];
    final config = ManoConfig(
      gatewayGraphQlUrl: 'http://gw/graphql',
      appRole: role,
    );
    return GatewayDeviceRegistry(
      GatewayTransport(
        config,
        httpClient: MockClient((request) async {
          sent.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response(jsonEncode({'data': data}), status);
        }),
      ),
      appRole: role,
    );
  }

  test('an Android token goes without an APNs environment', () async {
    final result = await registryFor(
      ManoRole.requester,
    ).register(const PushToken(value: 'fcm-1', platform: PushPlatform.android));

    expect(result.valueOrNull, 'd-1');
    expect((sent.single['variables'] as Map)['input'], {
      'platform': 'ANDROID',
      'token': 'fcm-1',
      'app': 'REQUESTER',
    });
  });

  test('an iOS token names its APNs environment', () async {
    await registryFor(ManoRole.provider).register(
      const PushToken(
        value: 'apns-1',
        platform: PushPlatform.ios,
        apnsEnvironment: PushEnvironment.production,
      ),
    );

    expect((sent.single['variables'] as Map)['input'], {
      'platform': 'IOS',
      'token': 'apns-1',
      'app': 'PROVIDER',
      'apnsEnvironment': 'PRODUCTION',
    });
  });

  test('unregister sends the device id', () async {
    final result = await registryFor(ManoRole.requester).unregister('d-1');

    expect(result.isOk, isTrue);
    expect(sent.single['query'], contains('unregisterDevice'));
    expect(sent.single['variables'], {'deviceId': 'd-1'});
  });

  test('a failing gateway is a DataFailure', () async {
    final result = await registryFor(
      ManoRole.requester,
      status: 500,
    ).register(const PushToken(value: 'fcm-1', platform: PushPlatform.android));

    expect(result.isOk, isFalse);
  });
}
