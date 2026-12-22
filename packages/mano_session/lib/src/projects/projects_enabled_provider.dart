import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session_providers.dart';

/// Whether this build offers large projects and the coins that pay for their leads.
final projectsEnabledProvider = Provider<bool>(
  (ref) => ref.watch(manoConfigProvider).projectsEnabled,
);
