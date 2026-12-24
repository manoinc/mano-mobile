import 'package:mano_domain/mano_domain.dart';

/// Offline stand-in for [ProviderOnboardingRepository]; a name is the one thing it insists on.
final class MockProviderOnboardingRepository
    implements ProviderOnboardingRepository {
  @override
  Future<Result<void, DataFailure>> submit(WorkerProfileDraft draft) async =>
      draft.displayName.trim().isEmpty
      ? const Err(DataRejected(reason: 'a name is required'))
      : const Ok(null);
}
