import 'package:flutter_test/flutter_test.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_domain/mano_domain.dart';

void main() {
  group('MockClientProfileRepository', () {
    test('starts from the seed and keeps what is saved', () async {
      final repo = MockClientProfileRepository(
        initial: const ClientProfile(displayName: 'Ana'),
      );
      expect((await repo.profile()).displayName, 'Ana');

      const next = ClientProfile(
        displayName: 'Ana Rojas',
        phone: '3001234567',
        email: 'ana@mano.co',
      );
      expect((await repo.update(next)).valueOrNull, next);
      expect(await repo.profile(), next);
    });

    test('a new photo is kept without validating the rest', () async {
      final repo = MockClientProfileRepository();
      final result = await repo.updatePhoto(
        const MediaAttachment(id: 'm1', url: 'https://cdn/avatar.png'),
      );
      expect(result.valueOrNull!.photoUrl, 'https://cdn/avatar.png');
      expect((await repo.profile()).photoUrl, 'https://cdn/avatar.png');
    });

    test('refuses a profile with problems', () async {
      final repo = MockClientProfileRepository();
      final result = await repo.update(const ClientProfile());
      expect(result.failureOrNull, isA<DataRejected>());
    });
  });
}
