import 'package:flutter_test/flutter_test.dart';
import 'package:mano_data/src/notifications/push_payload.dart';

void main() {
  test('reads the nested mano JSON and its data map', () {
    final n = pushNotificationFromData({
      'mano': '{"title":"Hola","body":"Nuevo trabajo","kind":"job","deepLink":"/jobs/1","data":{"jobId":"1"}}',
      'extra': 'x',
    });

    expect(n.title, 'Hola');
    expect(n.body, 'Nuevo trabajo');
    expect(n.kind, 'job');
    expect(n.deepLink, '/jobs/1');
    expect(n.data, {'jobId': '1', 'extra': 'x'});
  });

  test('accepts mano as a map', () {
    final n = pushNotificationFromData({
      'mano': {'deepLink': '/chat'},
    });
    expect(n.deepLink, '/chat');
  });

  test('malformed mano JSON falls back to the flat data', () {
    final n = pushNotificationFromData({
      'mano': '{nope',
      'title': 'T',
      'body': 'B',
      'type': 'review',
    });

    expect(n.title, 'T');
    expect(n.body, 'B');
    expect(n.kind, 'review');
    expect(n.data, isEmpty);
  });

  test('the notification block wins over data for title and body', () {
    final n = pushNotificationFromData(
      {'title': 'data title'},
      title: 'shown title',
      body: 'shown body',
    );
    expect(n.title, 'shown title');
    expect(n.body, 'shown body');
    expect(n.data, {'title': 'data title'});
  });
}
