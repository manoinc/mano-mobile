import 'package:mano_domain/mano_domain.dart';

import '../gateway/gateway_failure.dart';
import '../gateway/gateway_transport.dart';

/// [ProviderOnboardingRepository] over D2's `updateWorkerProfile`.
final class GatewayProviderOnboardingRepository
    implements ProviderOnboardingRepository {
  const GatewayProviderOnboardingRepository(this._transport);

  final GatewayTransport _transport;

  static const _submit = r'''
mutation SubmitWorkerProfile($input: UpdateWorkerProfileInput!) {
  updateWorkerProfile(input: $input) { id }
}''';

  @override
  Future<Result<void, DataFailure>> submit(WorkerProfileDraft draft) =>
      guardGateway(() async {
        await _transport.run(
          _submit,
          variables: {
            'input': {
              'displayName': draft.displayName,
              'phone': draft.phone,
              'workZone': draft.workZone,
            },
          },
        );
      });
}
