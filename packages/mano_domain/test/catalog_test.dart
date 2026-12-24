import 'package:mano_domain/mano_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ServiceCategory', () {
    test('two categories with different field values are unequal', () {
      final cat1 = ServiceCategory(
        id: 'cat1',
        label: 'Limpieza',
        iconKey: 'cleaning',
      );
      final cat2 = ServiceCategory(
        id: 'cat2',
        label: 'Plomería',
        iconKey: 'plumbing',
      );

      expect(cat1 == cat2, isFalse);
    });

    test('two categories with identical field values are equal and share a hashCode', () {
      final cat1 = ServiceCategory(
        id: 'cat1',
        label: 'Limpieza',
        iconKey: 'cleaning',
      );
      final cat2 = ServiceCategory(
        id: 'cat1',
        label: 'Limpieza',
        iconKey: 'cleaning',
      );

      expect(cat1 == cat2, isTrue);
      expect(cat1.hashCode == cat2.hashCode, isTrue);
    });

    test('toString is non-empty and mentions the id', () {
      final cat = ServiceCategory(
        id: 'cat1',
        label: 'Limpieza',
        iconKey: 'cleaning',
      );

      expect(cat.toString(), isNotEmpty);
      expect(cat.toString(), contains('cat1'));
    });
  });
}
