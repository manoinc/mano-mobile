import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mano_session/mano_session.dart'
    show EarningsPeriod, projectsEnabledProvider;

import '../features/agenda/agenda_job_screen.dart';
import '../features/agenda/agenda_screen.dart';
import '../features/chat/chat_screen.dart';
import '../features/chat/provider_inbox_screen.dart';
import '../features/home/provider_home_screen.dart';
import '../features/identity/identity_screen.dart';
import '../features/projects/lead_detail_screen.dart';
import '../features/payouts/payout_screen.dart';
import '../features/profile/earnings_breakdown_screen.dart';
import '../features/profile/edit/edit_profile_screen.dart';
import '../features/profile/provider_profile_screen.dart';
import '../features/profile/reviews_section.dart';
import '../features/services/my_services_screen.dart';
import '../features/services/offer_editor_screen.dart';
import '../features/support/support_screen.dart';
import '../features/support/support_thread_screen.dart';
import '../features/wallet/earnings_wallet_screen.dart';
import '../features/wallet/wallet_screen.dart';
import 'provider_nav_shell.dart';

/// The provider's tabs and each module's routes (docs/modules/index.md).
/// Built once, not per rebuild, so each tab keeps its navigation state.
final providerRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/home',
    redirect: (context, state) =>
        legacyRedirect(ref.read(projectsEnabledProvider), state.uri.path),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ProviderNavShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const ProviderHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'project/:id',
                    builder: (context, state) => LeadDetailScreen(
                      projectId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/agenda',
                builder: (context, state) => AgendaScreen(
                  initialTab: state.uri.queryParameters['tab'] == 'availability'
                      ? AgendaTab.availability
                      : AgendaTab.calendar,
                ),
                routes: [
                  GoRoute(
                    path: 'job/:id',
                    builder: (context, state) =>
                        AgendaJobScreen(jobId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inbox',
                builder: (context, state) => const ProviderInboxScreen(),
                routes: [
                  GoRoute(
                    path: ':conversationId',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => ChatScreen(
                      conversationId: state.pathParameters['conversationId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                builder: (context, state) => ref.watch(projectsEnabledProvider)
                    ? const WalletScreen()
                    : const EarningsWalletScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProviderProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'earnings',
                    builder: (context, state) => EarningsBreakdownScreen(
                      period: EarningsPeriod.values.firstWhere(
                        (p) => p.name == state.uri.queryParameters['period'],
                        orElse: () => EarningsPeriod.week,
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'reviews',
                    builder: (context, state) => const ReviewsScreen(),
                  ),
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'support',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const SupportScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => SupportThreadScreen(
                          ticketId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'identity',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const IdentityScreen(),
                  ),
                  GoRoute(
                    path: 'payout',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const PayoutScreen(),
                  ),
                  GoRoute(
                    path: 'services',
                    builder: (context, state) => const MyServicesScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => const OfferEditorScreen(),
                      ),
                      GoRoute(
                        path: 'offer/:id',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => OfferEditorScreen(
                          offerId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

/// Where an old link, or a project link with projects off, goes; null leaves it be.
String? legacyRedirect(bool projectsEnabled, String path) => switch (path) {
  _ when !projectsEnabled && path.startsWith('/home/project/') => '/home',
  '/requests' => '/home',
  '/agenda/availability' ||
  '/services/availability' => '/agenda?tab=availability',
  _ when path.startsWith('/services') => '/profile$path',
  _ => null,
};
