import 'package:mano_domain/mano_domain.dart';

import '../gateway/gateway_failure.dart';
import '../gateway/gateway_transport.dart';

/// [DeviceRegistry] backed by the gateway, for the app of [appRole].
final class GatewayDeviceRegistry implements DeviceRegistry {
  const GatewayDeviceRegistry(this._transport, {required this.appRole});

  final GatewayTransport _transport;

  /// A `ManoRole` value; each app has its own push topic.
  final String appRole;

  static const _register = r'''
mutation RegisterDevice($input: RegisterDeviceInput!) {
  registerDevice(input: $input) { id }
}''';

  static const _unregister = r'''
mutation UnregisterDevice($deviceId: ID!) {
  unregisterDevice(deviceId: $deviceId)
}''';

  @override
  Future<Result<String, DataFailure>> register(PushToken token) =>
      guardGateway(() async {
        final data = await _transport.run(
          _register,
          variables: {
            'input': {
              'platform': switch (token.platform) {
                PushPlatform.android => 'ANDROID',
                PushPlatform.ios => 'IOS',
              },
              'token': token.value,
              'app': appRole == ManoRole.provider ? 'PROVIDER' : 'REQUESTER',
              if (token.apnsEnvironment case final environment?)
                'apnsEnvironment': switch (environment) {
                  PushEnvironment.sandbox => 'SANDBOX',
                  PushEnvironment.production => 'PRODUCTION',
                },
            },
          },
        );
        return (data['registerDevice'] as Map<String, dynamic>)['id'] as String;
      });

  @override
  Future<Result<void, DataFailure>> unregister(String deviceId) =>
      guardGateway(() async {
        await _transport.run(_unregister, variables: {'deviceId': deviceId});
      });
}
