import '../result.dart';
import '../shared/data_failure.dart';

/// What a professional answers at sign-up; only what the backend stores.
final class WorkerProfileDraft {
  const WorkerProfileDraft({
    required this.displayName,
    required this.phone,
    required this.workZone,
  });

  final String displayName;
  final String phone;
  final String workZone;

  @override
  bool operator ==(Object other) =>
      other is WorkerProfileDraft &&
      other.displayName == displayName &&
      other.phone == phone &&
      other.workZone == workZone;

  @override
  int get hashCode => Object.hash(displayName, phone, workZone);

  @override
  String toString() => 'WorkerProfileDraft($displayName, $workZone)';
}

/// Files a professional's application; their identity goes through `IdentityVerificationPort`.
abstract interface class ProviderOnboardingRepository {
  Future<Result<void, DataFailure>> submit(WorkerProfileDraft draft);
}
