import 'package:mano_domain/mano_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ReferralProgram', () {
    test('a fresh program has the code and no colleagues yet', () {
      const program = ReferralProgram(code: 'RP-1a2b3c4d');
      expect(program.invited, 0);
      expect(program.verified, 0);
    });
  });

  group('ProviderStats', () {
    test('completion percent rounds the served rate', () {
      expect(ProviderStats.percentOf(0.756), 76);
      expect(ProviderStats.percentOf(null), isNull);
    });

    test('what the backend does not serve stays unknown', () {
      const stats = ProviderStats(reviewCount: 0);
      expect(stats.rating, isNull);
      expect(stats.jobsCompleted, isNull);
      expect(stats.responseRatePct, isNull);
      expect(stats.completionRatePct, isNull);
    });
  });

  test('firstName is the first word of the display name', () {
    const profile = ProviderProfile(
      party: Party(id: 'p', displayName: 'Carlos Mejía', photoUrl: 'u'),
      bio: '',
      zones: [],
      yearsExperience: 1,
      verified: true,
    );
    expect(profile.firstName, 'Carlos');
  });
}
