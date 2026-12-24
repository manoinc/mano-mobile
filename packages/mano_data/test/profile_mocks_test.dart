import 'package:flutter_test/flutter_test.dart';
import 'package:mano_data/mano_data.dart';
import 'package:mano_data/src/mock/mock_fixtures.dart';
import 'package:mano_domain/mano_domain.dart';

void main() {
  final now = DateTime(2026, 10, 14, 10);

  group('MockProviderProfileRepository', () {
    final repo = MockProviderProfileRepository(now: () => now);

    test('the profile is the first mock professional', () async {
      final profile = await repo.profile();
      expect(profile.party, mockProviders.first);
      expect(profile.verified, isTrue);
    });

    test('reviews are newest first and stats agree on the count', () async {
      final reviews = await repo.reviews();
      final stats = await repo.stats();
      expect(reviews, isNotEmpty);
      expect(reviews.first.date.isAfter(reviews.last.date), isTrue);
      expect(stats.reviewCount, greaterThanOrEqualTo(reviews.length));
    });

    test('the referral has a code and counts colleagues', () async {
      final referral = await repo.referral();
      expect(referral.code, isNotEmpty);
      expect(referral.invited, 2);
      expect(referral.verified, 1);
    });

    test('a seeded profile replaces the fixture', () async {
      const blank = ProviderProfile(
        party: Party(id: '', displayName: '', photoUrl: ''),
        bio: '',
        zones: [],
        yearsExperience: 0,
        verified: false,
      );
      final seeded = MockProviderProfileRepository(initial: blank);
      expect((await seeded.profile()).party.displayName, isEmpty);
    });
  });
}
