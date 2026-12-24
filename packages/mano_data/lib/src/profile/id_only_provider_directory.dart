import 'package:mano_domain/mano_domain.dart';

/// [ProviderDirectory] until the gateway serves `workerProfile(id)`: the id, and nothing made up.
final class IdOnlyProviderDirectory implements ProviderDirectory {
  const IdOnlyProviderDirectory();

  @override
  Future<Result<PublicProviderProfile, DataFailure>> profile(
    String providerId,
  ) async => Ok(
    PublicProviderProfile(
      party: Party(id: providerId, displayName: '', photoUrl: ''),
      bio: '',
      verified: false,
    ),
  );
}
