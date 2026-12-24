import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_session/mano_session.dart';

final class _Deletion implements AccountDeletion {
  _Deletion(this.result);

  final Result<void, AuthFailure> result;
  int calls = 0;

  @override
  Future<Result<void, AuthFailure>> deleteAccount() async {
    calls++;
    return result;
  }
}

void main() {
  late InMemorySessionRepository sessions;

  Future<ProviderContainer> signedIn(AccountDeletion deletion) async {
    sessions = InMemorySessionRepository(
      onRestore: () async => Ok(
        Session(
          user: const AuthenticatedUser(subject: 'user-1', roles: {}),
          accessToken: 'access-1',
          expiresAt: DateTime.now().add(const Duration(minutes: 5)),
        ),
      ),
    );
    final container = ProviderContainer.test(
      overrides: [
        sessionRepositoryProvider.overrideWithValue(sessions),
        accountDeletionProvider.overrideWithValue(deletion),
        savedAddressStoreProvider.overrideWithValue(
          InMemorySavedAddressStore(),
        ),
      ],
    );
    await container.read(sessionProvider.future);
    return container;
  }

  test('a deleted account is signed out on this device', () async {
    final deletion = _Deletion(const Ok(null));
    final container = await signedIn(deletion);

    final failure = await container.read(deleteAccountProvider)();

    expect(failure, isNull);
    expect(deletion.calls, 1);
    expect(sessions.signOutCalls, 1);
    expect(container.read(sessionProvider).value, isA<SignedOut>());
  });

  test('a refusal keeps the session and says why', () async {
    final container = await signedIn(_Deletion(const Err(AuthUnavailable())));

    final failure = await container.read(deleteAccountProvider)();

    expect(failure, isA<AuthUnavailable>());
    expect(sessions.signOutCalls, 0);
    expect(container.read(sessionProvider).value, isA<SignedIn>());
  });

  test('without an auth domain it reports AuthUnavailable', () async {
    final container = ProviderContainer.test(
      overrides: [
        manoConfigProvider.overrideWithValue(
          const ManoConfig(
            gatewayGraphQlUrl: 'http://localhost:8082/graphql',
            appRole: ManoRole.requester,
          ),
        ),
      ],
    );

    final result = await container
        .read(accountDeletionProvider)
        .deleteAccount();

    expect(result.failureOrNull, isA<AuthUnavailable>());
  });
}
