import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mano_session/mano_session.dart';

JobService _service(String id, String category) =>
    JobService(id: id, category: category, title: id, description: '');

final class _Catalog implements ServiceCatalog {
  @override
  Future<List<JobService>> search({String? category, String? text}) async => [
    _service('c1', 'cleaning'),
  ];

  @override
  Future<JobService?> service(String id) async => null;

  @override
  Future<ServiceOffer?> offer(String id) async => null;

  @override
  Future<List<ServiceOffer>> offersFor(String jobServiceId) async => const [];
}

void main() {
  test('an empty catalog gives no sections', () {
    expect(homeSections(const []), isEmpty);
  });

  test('groups services by category, leaving out the empty ones', () {
    final sections = homeSections([
      _service('p1', 'plumbing'),
      _service('c1', 'cleaning'),
      _service('c2', 'cleaning'),
    ]);

    expect([for (final s in sections) s.category.label], [
      'Limpieza',
      'Plomería',
    ]);
    expect([for (final s in sections.first.services) s.id], ['c1', 'c2']);
  });

  test('a category we do not know stays out of Home', () {
    expect(homeSections([_service('x', 'Mudanzas')]), isEmpty);
  });

  test('the sections come from the service catalog', () async {
    final container = ProviderContainer.test(
      overrides: [serviceCatalogProvider.overrideWithValue(_Catalog())],
    );

    final sections = await container.read(homeSectionsProvider.future);

    expect(sections.single.services.single.id, 'c1');
  });
}
