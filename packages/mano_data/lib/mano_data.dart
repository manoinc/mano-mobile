/// Adapters: the concrete implementations of the ports `mano_domain` declares.
///
/// Everything that knows about a protocol, a plugin or a wire format lives
/// here — the keystore, HTTP, GraphQL. The domain above knows none of it, and
/// the dependency arrow points one way only.
///
/// Each adapter takes its collaborators as interfaces through its constructor,
/// so the pieces that would otherwise demand a device — platform channels,
/// sockets — can be replaced with fakes in an ordinary test.
library;

export 'src/config/mano_config.dart';
export 'src/config/mano_environment.dart';
export 'src/account/gateway_client_profile_repository.dart';
export 'src/account/gateway_registration_repository.dart';
export 'src/catalog/gateway_offer_management.dart';
export 'src/catalog/gateway_service_catalog.dart';
export 'src/gateway/gateway_client.dart';
export 'src/gateway/gateway_failure.dart';
export 'src/gateway/gateway_transport.dart';
export 'src/media/gateway_media_uploader.dart';
export 'src/media/image_picker_media_picker.dart';
export 'src/notifications/firebase_push_notifications.dart';
export 'src/notifications/gateway_device_registry.dart';
export 'src/projects/gateway_lead_repository.dart';
export 'src/projects/gateway_project_repository.dart';
export 'src/scheduling/gateway_availability_repository.dart';
export 'src/gateway/subscription_client.dart';
export 'src/messaging/gateway_chat_repository.dart';
export 'src/messaging/gateway_conversation_repository.dart';
export 'src/jobs/gateway_job_repository.dart';
export 'src/requests/gateway_service_request_repository.dart';
export 'src/payouts/gateway_payout_accounts.dart';
export 'src/profile/gateway_provider_profile_repository.dart';
export 'src/profile/gateway_referral_linker.dart';
export 'src/reviews/gateway_review_repository.dart';
export 'src/session/in_memory_passwordless_auth.dart';
export 'src/session/in_memory_session_repository.dart';
export 'src/session/supertokens_account_deletion.dart';
export 'src/session/supertokens_fdi.dart';
export 'src/session/supertokens_passwordless_auth.dart';
export 'src/session/supertokens_session_repository.dart';
export 'src/session/supertokens_social_auth.dart';
export 'src/session/native_id_tokens.dart';
export 'src/preferences/appearance_store.dart';
export 'src/session/token_store.dart';
export 'src/wallet/gateway_wallet_repository.dart';
export 'src/verification/didit_launcher.dart';
export 'src/verification/gateway_identity_verification.dart';

// Mock implementations pending real gateway-backed adapters.
export 'src/account/mock_client_profile_repository.dart';
export 'src/account/saved_address_store.dart';
export 'src/account/stored_address_book.dart';
export 'src/catalog/mock_offer_management.dart';
export 'src/earnings/mock_earnings_repository.dart';
export 'src/jobs/mock_job_repository.dart';
export 'src/media/mock_media_library.dart';
export 'src/media/mock_media_uploader.dart';
export 'src/profile/id_only_provider_directory.dart';
export 'src/profile/mock_provider_directory.dart';
export 'src/profile/mock_provider_profile_repository.dart';
export 'src/profile/mock_referral_linker.dart';
export 'src/referrals/gateway_worker_referral_redeemer.dart';
export 'src/referrals/app_links_invite_link_source.dart';
export 'src/referrals/mock_worker_referral_redeemer.dart';
export 'src/referrals/no_invite_sources.dart';
export 'src/referrals/play_install_referrer_source.dart';
export 'src/projects/mock_lead_repository.dart';
export 'src/projects/mock_project_board.dart';
export 'src/projects/mock_project_repository.dart';
export 'src/messaging/mock_chat_repository.dart';
export 'src/messaging/mock_conversation_repository.dart';
export 'src/onboarding/gateway_provider_onboarding_repository.dart';
export 'src/onboarding/mock_provider_onboarding_repository.dart';
export 'src/payments/gateway_job_payment_repository.dart';
export 'src/payments/mock_job_payment_repository.dart';
export 'src/payouts/mock_payout_accounts.dart';
export 'src/requests/mock_service_request_repository.dart';
export 'src/reviews/mock_review_repository.dart';
export 'src/scheduling/mock_availability_repository.dart';
export 'src/support/gateway_support_desk.dart';
export 'src/support/mock_support_desk.dart';
export 'src/verification/mock_identity_verification.dart';
export 'src/wallet/mock_wallet_repository.dart';
