import 'package:http/http.dart' as http;
import 'package:mano_domain/mano_domain.dart';

import 'supertokens_fdi.dart';

/// [AccountDeletion] over mano-auth's own `/account/delete`, beside the `/auth` routes.
final class SupertokensAccountDeletion implements AccountDeletion {
  const SupertokensAccountDeletion(this._fdi, {required this.accessToken});

  final SuperTokensFdi _fdi;

  /// The session's token, renewed when about to expire; null when there is none.
  final Future<String?> Function() accessToken;

  @override
  Future<Result<void, AuthFailure>> deleteAccount() async {
    final bearer = await accessToken();
    if (bearer == null) return const Err(SessionExpired());

    final http.Response response;
    try {
      response = await _fdi.postToDomain('/account/delete', bearer: bearer);
    } on Object catch (error) {
      return Err(SuperTokensFdi.unreachable(error));
    }
    return switch (response.statusCode) {
      200 => const Ok(null),
      401 => const Err(SessionExpired()),
      final status => Err(
        AuthUnavailable(detail: 'account/delete returned $status'),
      ),
    };
  }
}
