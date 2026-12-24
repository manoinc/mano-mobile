import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_domain/mano_domain.dart';

import '../session_notifier.dart';
import '../session_providers.dart';
import 'push_notifications_providers.dart';

final deviceRegistryProvider = Provider<DeviceRegistry>(
  (ref) => GatewayDeviceRegistry(
    ref.watch(gatewayTransportProvider),
    appRole: ref.watch(manoConfigProvider).appRole,
  ),
);

/// Keeps this device registered to whoever is signed in, and drops it as they leave.
final deviceRegistrationProvider = Provider<void>((ref) {
  final subject = ref.watch(currentUserProvider.select((u) => u?.subject));
  final token = ref.watch(pushNotificationsProvider.select((s) => s.token));
  if (subject == null || token == null) return;

  final registry = ref.watch(deviceRegistryProvider);
  final registration = registry.register(token);
  Future<void> unregister() async {
    if (await registration case Ok(:final value)) {
      await registry.unregister(value);
    }
  }

  final session = ref.read(sessionProvider.notifier);
  session.beforeSignOut = unregister;
  ref.onDispose(() {
    if (session.beforeSignOut == unregister) session.beforeSignOut = null;
  });
});
