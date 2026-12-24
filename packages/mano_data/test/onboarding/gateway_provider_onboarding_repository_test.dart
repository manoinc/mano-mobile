import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_domain/mano_domain.dart';
import 'package:test/test.dart';

const _draft = WorkerProfileDraft(
  displayName: 'Ana Gómez',
  phone: '3001234567',
  workZone: 'Chapinero',
);

GatewayProviderOnboardingRepository _repository(MockClientHandler handler) =>
    GatewayProviderOnboardingRepository(
      GatewayTransport(
        const ManoConfig(
          gatewayGraphQlUrl: 'http://gw/graphql',
          appRole: ManoRole.provider,
        ),
        httpClient: MockClient(handler),
      ),
    );

void main() {
  test('submit writes every answer to the worker profile', () async {
    late Map<String, dynamic> body;
    final repository = _repository((request) async {
      body = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'data': {
            'updateWorkerProfile': {'id': 'w1'},
          },
        }),
        200,
      );
    });

    final result = await repository.submit(_draft);

    expect(result.isOk, isTrue);
    expect(body['query'], contains('updateWorkerProfile'));
    expect((body['variables'] as Map)['input'], {
      'displayName': 'Ana Gómez',
      'phone': '3001234567',
      'workZone': 'Chapinero',
    });
  });

  test('a refusal is a DataFailure', () async {
    final repository = _repository(
      (_) async => http.Response(
        jsonEncode({
          'errors': [
            {'message': 'invalid phone'},
          ],
        }),
        200,
      ),
    );

    expect((await repository.submit(_draft)).isOk, isFalse);
  });

  test('an unreachable gateway is a DataFailure', () async {
    final repository = _repository(
      (_) async => throw http.ClientException('no route'),
    );

    expect(
      (await repository.submit(_draft)).failureOrNull,
      isA<DataUnavailable>(),
    );
  });
}
