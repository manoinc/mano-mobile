import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_session/mano_session.dart';

import 'provider_router.dart';

/// The nav shell, embedded inside the app's outer tree; the root has already decided we belong here.
class ProviderShell extends ConsumerWidget {
  const ProviderShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(providerRouterProvider);
    ref.listen(pushNotificationTapsProvider, (_, next) {
      final link = next.value?.deepLink;
      if (link != null && link.startsWith('/')) router.go(link);
    });
    return Router<Object>.withConfig(config: router);
  }
}
