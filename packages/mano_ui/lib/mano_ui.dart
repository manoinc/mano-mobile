/// Mano's design system.
///
/// Theme, spacing, and presentational widgets shared by both apps.
///
/// This package depends on Flutter and nothing else. It cannot see
/// `mano_domain`, so no widget here can accept a `Session`, an
/// `AuthenticatedUser` or a failure: components take strings, booleans and
/// callbacks, and screens do the mapping.
///
/// That is not pedantry. A widget that cannot reach application state has to
/// receive everything it draws, which is exactly what makes it reusable
/// between two apps and testable without a provider in sight.
library;

export 'src/brand/mano_arch_motif.dart';
export 'src/brand/mano_lockup.dart';
export 'src/brand/mano_logo_paths.g.dart';
export 'src/brand/mano_monogram.dart';
export 'src/brand/mano_opening.dart';
export 'src/brand/mano_wordmark.dart';
export 'src/icons/mano_envelope_icon.dart';
export 'src/platform/mano_keyboard_restorer.dart';
export 'src/format/mano_format.dart';
export 'src/theme/mano_motion.dart';
export 'src/theme/mano_theme.dart';
export 'src/theme/mano_typography.dart';
export 'src/widgets/mano_activity_tile.dart';
export 'src/widgets/mano_address_pill.dart';
export 'src/widgets/mano_amount_pad.dart';
export 'src/widgets/mano_avatar.dart';
export 'src/widgets/mano_avatar_editor.dart';
export 'src/widgets/mano_bar_chart.dart';
export 'src/widgets/mano_balance_hero.dart';
export 'src/widgets/mano_booking_card.dart';
export 'src/widgets/mano_bottom_nav_bar.dart';
export 'src/widgets/mano_brand_button.dart';
export 'src/widgets/mano_brand_pill_row.dart';
export 'src/widgets/mano_category_chip.dart';
export 'src/widgets/mano_category_rail.dart';
export 'src/widgets/mano_category_tile.dart';
export 'src/widgets/mano_chat_bubble.dart';
export 'src/widgets/mano_choice_chip.dart';
export 'src/widgets/mano_receipt_mark.dart';
export 'src/widgets/mano_chat_header.dart';
export 'src/widgets/mano_chat_thread.dart';
export 'src/widgets/mano_conversation_tile.dart';
export 'src/widgets/mano_country_picker_sheet.dart';
export 'src/widgets/mano_account_needed_sheet.dart';
export 'src/widgets/mano_credentials_sheet.dart';
export 'src/widgets/mano_date_strip.dart';
export 'src/widgets/mano_detail_row.dart';
export 'src/widgets/mano_dialog.dart';
export 'src/widgets/mano_emphasis_text.dart';
export 'src/widgets/mano_empty_state.dart';
export 'src/widgets/mano_greeting_header.dart';
export 'src/widgets/mano_image_viewer.dart';
export 'src/widgets/mano_hero_scaffold.dart';
export 'src/widgets/mano_illustrated_step.dart';
export 'src/widgets/mano_intro_carousel.dart';
export 'src/widgets/mano_initials_avatar.dart';
export 'src/widgets/mano_info_card.dart';
export 'src/widgets/mano_integration_row.dart';
export 'src/widgets/mano_labelled_field.dart';
export 'src/widgets/mano_lead_card.dart';
export 'src/widgets/mano_listing_card.dart';
export 'src/widgets/mano_listing_carousel.dart';
export 'src/widgets/mano_message_composer.dart';
export 'src/widgets/mano_method_option.dart';
export 'src/widgets/mano_method_row.dart';
export 'src/widgets/mano_month_calendar.dart';
export 'src/widgets/mano_notice.dart';
export 'src/widgets/mano_offer_card.dart';
export 'src/widgets/mano_otp_field.dart';
export 'src/widgets/mano_outline_button.dart';
export 'src/widgets/mano_pack_option.dart';
export 'src/widgets/mano_payment_logo.dart';
export 'src/widgets/mano_payment_status.dart';
export 'src/widgets/mano_page_indicator.dart';
export 'src/widgets/mano_photo_gallery.dart';
export 'src/widgets/mano_phone_field.dart';
export 'src/widgets/mano_phone_sign_in_screen.dart';
export 'src/widgets/mano_platform_sign_in_button.dart';
export 'src/widgets/mano_person_row.dart';
export 'src/widgets/mano_press_scale.dart';
export 'src/widgets/mano_price_breakdown.dart';
export 'src/widgets/mano_question_step.dart';
export 'src/widgets/mano_profile_sheet.dart';
export 'src/widgets/mano_media_source_sheet.dart';
export 'src/widgets/mano_photo_picker_grid.dart';
export 'src/widgets/mano_price_tag.dart';
export 'src/widgets/mano_primary_button.dart';
export 'src/widgets/mano_profile_header.dart';
export 'src/widgets/mano_project_card.dart';
export 'src/widgets/mano_project_filter_tabs.dart';
export 'src/widgets/mano_project_summary_card.dart';
export 'src/widgets/mano_prompt_sheet.dart';
export 'src/widgets/mano_quote_card.dart';
export 'src/widgets/mano_quiet_button.dart';
export 'src/widgets/mano_pull_to_refresh.dart';
export 'src/widgets/mano_refresh_list.dart';
export 'src/widgets/mano_rating_sheet.dart';
export 'src/widgets/mano_rating_badge.dart';
export 'src/widgets/mano_rating_summary.dart';
export 'src/widgets/mano_referral_card.dart';
export 'src/widgets/mano_request_card.dart';
export 'src/widgets/mano_resend_timer.dart';
export 'src/widgets/mano_review_tile.dart';
export 'src/widgets/mano_search_field.dart';
export 'src/widgets/mano_search_pill.dart';
export 'src/widgets/mano_section_header.dart';
export 'src/widgets/mano_sheet.dart';
export 'src/widgets/mano_skeleton.dart';
export 'src/widgets/mano_spinner.dart';
export 'src/widgets/mano_sign_in_layout.dart';
export 'src/widgets/mano_slot_grid.dart';
export 'src/widgets/mano_stat_tile.dart';
export 'src/widgets/mano_support_form.dart';
export 'src/widgets/mano_support_thread.dart';
export 'src/widgets/mano_support_ticket_tile.dart';
export 'src/widgets/mano_status_chip.dart';
export 'src/widgets/mano_star_input.dart';
export 'src/widgets/mano_step_scaffold.dart';
export 'src/widgets/mano_step_transition.dart';
export 'src/widgets/mano_text_action.dart';
export 'src/widgets/mano_text_field.dart';
export 'src/widgets/mano_toggle_row.dart';
export 'src/widgets/mano_time_range_picker.dart';
export 'src/widgets/mano_tip_list.dart';
export 'src/widgets/mano_weekday_picker.dart';
export 'src/widgets/mano_welcome_actions.dart';
