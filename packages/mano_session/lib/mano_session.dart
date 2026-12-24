/// The seam between Mano's framework-free core and the two apps that render
/// it.
///
/// This is the only package permitted to depend on Riverpod. It constructs the
/// adapters in `mano_data`, binds them to the ports in `mano_domain`, and
/// publishes the result as providers. Everything below is testable with plain
/// `dart test`; everything above only draws.
///
/// Keeping composition in one place is what stops the framework leaking
/// downward. A repository that reached for `ref` would be a repository that
/// could not be used outside Flutter.
library;

// Re-exported so the apps can declare their configuration without depending
// on `mano_data` directly. An app that could import the adapters could also
// construct one, and the composition seam would stop being a seam.
export 'package:mano_data/mano_data.dart'
    show
        DiditLauncher,
        DiditOutcome,
        AppearanceStore,
        InMemoryAppearanceStore,
        InMemoryPasswordlessAuth,
        InMemorySavedAddressStore,
        InMemorySessionRepository,
        InMemorySocialAuth,
        ManoConfig,
        manoEnvironment,
        NoInstallReferrer,
        NoInviteLinks;

// The domain's vocabulary -- Session, AuthFailure and its cases,
// AuthenticatedUser, ManoRole -- re-exported in full, unlike mano_data above.
// Screens legitimately need these to render a session and map a failure to
// copy; hiding them would just force every app to depend on mano_domain
// directly, which is the arrow this package exists to be the only shortcut
// past.
export 'package:mano_domain/mano_domain.dart';

export 'src/account/account_email.dart';
export 'src/account/dark_mode.dart';
export 'src/account/delete_account.dart';
export 'src/account/address_book_providers.dart';
export 'src/account/client_profile_providers.dart';
export 'src/account/notification_preferences.dart';
export 'src/account/order_history_provider.dart';
export 'src/activity/activity_providers.dart';
export 'src/activity/party_names.dart';
export 'src/agenda/agenda_providers.dart';
export 'src/auth_copy.dart';
export 'src/agenda/hour_log.dart';
export 'src/availability/availability_providers.dart';
export 'src/booking/booking_notifier.dart';
export 'src/chat/chat_thread_item.dart';
export 'src/chat/conversation_actions.dart';
export 'src/chat/conversation_preview.dart';
export 'src/chat/photo_caption.dart';
export 'src/chat/chat_thread_notifier.dart';
export 'src/conversation_providers.dart';
export 'src/explore/service_search.dart';
export 'src/gateway_subscription_provider.dart';
export 'src/home/greeting_name.dart';
export 'src/home/home_sections.dart';
export 'src/links/external_links.dart';
export 'src/links/legal_links.dart';
export 'src/links/text_sharer.dart';
export 'src/marketplace_providers.dart';
export 'src/media/media_providers.dart';
export 'src/media/photo_attachment.dart';
export 'src/media/photo_attachments_notifier.dart';
export 'src/notifications/device_registration.dart';
export 'src/notifications/push_notifications_providers.dart';
export 'src/observability/error_reporting.dart';
export 'src/offline_marketplace_provider.dart';
export 'src/offers/offer_pricing_filter.dart';
export 'src/onboarding/onboarding_flow.dart';
export 'src/onboarding/onboarding_notifier.dart';
export 'src/onboarding/registration_providers.dart';
export 'src/payments/job_checkout_controller.dart';
export 'src/payments/job_checkout_flow.dart';
export 'src/payments/job_payment_providers.dart';
export 'src/payments/payment_copy.dart';
export 'src/phone_sign_in/phone_sign_in_notifier.dart';
export 'src/payouts/payout_providers.dart';
export 'src/profile/profile_editing.dart';
export 'src/profile/profile_providers.dart';
export 'src/profile/referral_providers.dart';
export 'src/projects/amount_entry.dart';
export 'src/projects/lead_actions.dart';
export 'src/projects/project_actions.dart';
export 'src/projects/project_providers.dart';
export 'src/projects/provider_categories.dart';
export 'src/projects/quote_arrangement.dart';
export 'src/referrals/invite_providers.dart';
export 'src/referrals/referral_invite.dart';
export 'src/projects/quote_copy.dart';
export 'src/provider_onboarding/provider_onboarding_notifier.dart';
export 'src/provider_onboarding/provider_profile_validation.dart';
export 'src/refresh/marketplace_refresh.dart';
export 'src/requests/request_actions.dart';
export 'src/reviews/my_reviews.dart';
export 'src/reviews/rating_flow.dart';
export 'src/reviews/review_copy.dart';
export 'src/reviews/provider_profile_view.dart';
export 'src/reviews/provider_reviews_feed.dart';
export 'src/reviews/review_providers.dart';
export 'src/services/my_offers_provider.dart';
export 'src/services/offer_editor_notifier.dart';
export 'src/session_notifier.dart';
export 'src/session_providers.dart';
export 'src/session_state.dart';
export 'src/support/content_report.dart';
export 'src/support/support_copy.dart';
export 'src/support/support_desk_provider.dart';
export 'src/verification/identity_flow.dart';
export 'src/verification/identity_verification_providers.dart';
export 'src/wallet/billing_config.dart';
export 'src/wallet/coin_purchase_controller.dart';
export 'src/wallet/coin_purchase_flow.dart';
export 'src/wallet/wallet_providers.dart';
