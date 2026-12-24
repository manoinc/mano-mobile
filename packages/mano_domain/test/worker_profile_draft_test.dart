import 'package:mano_domain/mano_domain.dart';
import 'package:test/test.dart';

WorkerProfileDraft _draft({String workZone = 'Chapinero'}) =>
    WorkerProfileDraft(
      displayName: 'Ana',
      phone: '3001234567',
      workZone: workZone,
    );

void main() {
  test('two drafts with the same answers are equal', () {
    expect(_draft(), _draft());
    expect(_draft().hashCode, _draft().hashCode);
    expect(_draft(workZone: 'Usaquén'), isNot(_draft()));
  });
}
