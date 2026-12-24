import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import 'activity_card.dart';
import 'load_error.dart';

const _emptyMessages = {
  ActivityBucket.pending: 'No tienes nada pendiente.',
  ActivityBucket.active: 'Nada está en curso ahora.',
  ActivityBucket.history: 'Aún no tienes historial.',
};

/// Actividad's one list: requests and jobs in [bucket], newest first.
class ActivityList extends ConsumerWidget {
  const ActivityList({required this.bucket, super.key});

  final ActivityBucket bucket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = ref.watch(activityProvider(bucket));
    return ManoPullToRefresh(
      onRefresh: () => Future.wait([
        ref.refresh(myServiceRequestsProvider.future),
        ref.refresh(myJobsProvider.future),
      ]),
      child: switch (activity) {
        _ when activity.hasError => ActivityLoadError(
          message: 'No pudimos cargar tu actividad.',
          onRetry: () => ref
            ..invalidate(myServiceRequestsProvider)
            ..invalidate(myJobsProvider),
        ),
        _ when !activity.hasValue => const ManoSkeletonList(),
        _ when activity.requireValue.isEmpty => ManoEmptyState(
          icon: Icons.event_note_outlined,
          message: _emptyMessages[bucket]!,
        ),
        _ => ListView(
          padding: const EdgeInsets.only(bottom: ManoSpacing.lg),
          children: [
            for (final item in activity.requireValue)
              Padding(
                padding: const EdgeInsets.only(bottom: ManoSpacing.sm),
                child: ActivityCard(item: item),
              ),
          ],
        ),
      },
    );
  }
}
