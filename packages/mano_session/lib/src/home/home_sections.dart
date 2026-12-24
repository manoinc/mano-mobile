import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_domain/mano_domain.dart';

import '../marketplace_providers.dart';

/// One horizontal rail on the requester Home: a category and what it offers.
final class HomeSection {
  const HomeSection({required this.category, required this.services});

  final ServiceCategory category;
  final List<JobService> services;
}

/// A rail per known category that has services, in the catalog's category order.
List<HomeSection> homeSections(List<JobService> services) => [
  for (final category in ServiceCategories.all)
    if ([
          for (final s in services)
            if (s.category == category.id) s,
        ]
        case final own when own.isNotEmpty)
      HomeSection(category: category, services: own),
];

// No auto-retry: Home offers an explicit "Reintentar" instead of a silent spinner.
final homeSectionsProvider = FutureProvider<List<HomeSection>>(
  (ref) async =>
      homeSections(await ref.watch(serviceCatalogProvider).search()),
  retry: (_, _) => null,
);
