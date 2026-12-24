import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_domain/mano_domain.dart';

void main() {
  late List<http.Request> sent;

  SupertokensAccountDeletion deletionWith(
    Future<http.Response> Function() answer, {
    String? token = 'access-1',
  }) {
    sent = [];
    return SupertokensAccountDeletion(
      SuperTokensFdi(
        apiDomain: Uri.parse('http://auth.test'),
        tokens: InMemoryTokenStore(),
        httpClient: MockClient((request) {
          sent.add(request);
          return answer();
        }),
      ),
      accessToken: () async => token,
    );
  }

  test('posts to /account/delete with the session, in header mode', () async {
    final deletion = deletionWith(
      () async => http.Response('{"status":"OK"}', 200),
    );

    final result = await deletion.deleteAccount();

    expect(result.isOk, isTrue);
    expect(sent.single.method, 'POST');
    expect(sent.single.url, Uri.parse('http://auth.test/account/delete'));
    expect(sent.single.headers['st-auth-mode'], 'header');
    expect(sent.single.headers['Authorization'], 'Bearer access-1');
  });

  test('a refused session is SessionExpired', () async {
    final deletion = deletionWith(() async => http.Response('', 401));

    expect(
      (await deletion.deleteAccount()).failureOrNull,
      isA<SessionExpired>(),
    );
  });

  test('without a session nothing is sent', () async {
    final deletion = deletionWith(
      () async => http.Response('', 200),
      token: null,
    );

    expect(
      (await deletion.deleteAccount()).failureOrNull,
      isA<SessionExpired>(),
    );
    expect(sent, isEmpty);
  });

  test('any other answer, or no answer, is AuthUnavailable', () async {
    final down = deletionWith(() async => http.Response('', 500));
    expect((await down.deleteAccount()).failureOrNull, isA<AuthUnavailable>());

    final unreachable = deletionWith(
      () async => throw http.ClientException('no route'),
    );
    expect(
      (await unreachable.deleteAccount()).failureOrNull,
      isA<AuthUnavailable>(),
    );
  });
}
