/// Cortex Core Package
///
/// Platform-neutral UI primitives and design system for the Cortex SDK.
/// This package provides first-principles components that work identically
/// across all platforms without Material or Cupertino dependencies.
library;

// Design system (runtime)
export 'design/design_config.dart';
export 'design/design_context.dart';
export 'design/design_provider.dart';

// Icons
export 'package:lucide_icons_flutter/lucide_icons.dart';
export 'package:font_awesome_flutter/font_awesome_flutter.dart';
export 'package:package_info_plus/package_info_plus.dart';

// Widgets
export 'widgets/app_text.dart';
export 'widgets/app_markdown.dart';
export 'widgets/app_html.dart';
export 'widgets/app_html_v2.dart';
export 'widgets/app_button.dart';
export 'widgets/app_icon_button.dart';
export 'widgets/app_card.dart';
export 'widgets/app_header.dart';
export 'widgets/app_back_button.dart';
export 'widgets/app_scroll.dart';
export 'widgets/app_refresh_indicator.dart';
export 'widgets/app_badge.dart';
export 'widgets/app_search_bar.dart';
export 'widgets/app_text_field.dart';
export 'widgets/app_otp_input.dart';
export 'widgets/app_tab_bar.dart';
export 'widgets/app_navigation_rail.dart';
export 'widgets/app_subject_chip.dart';
export 'widgets/app_chip.dart';
export 'widgets/typography_gallery_screen.dart';
export 'widgets/app_carousel.dart';
export 'widgets/horizontal_three_tile_row.dart';
export 'widgets/app_loading_indicator.dart';
export 'widgets/app_pdf_viewer.dart';
export 'widgets/app_screenshot_guard.dart';
export 'widgets/app_drawer.dart';
export 'widgets/app_bottom_sheet.dart';
export 'widgets/app_bottom_surface.dart';
export 'widgets/app_error_view.dart';
export 'widgets/app_webview.dart';
export 'widgets/app_iframe_view.dart';
export 'widgets/section_header.dart';
export 'widgets/dashboard_header.dart';
export 'widgets/lesson_detail_shell.dart';
export 'widgets/bookmark_folders_sheet.dart';
export 'widgets/app_toast.dart';
export 'widgets/session_expired_dialog.dart';
export 'widgets/app_confirmation_dialog.dart';
export 'widgets/verify_password_dialog.dart';
export 'widgets/ai_chat_canvas.dart';
export 'widgets/ai_suggestion_card.dart';
export 'widgets/ai_composer.dart';
export 'widgets/ai_attachment_thumbnail.dart';
export 'widgets/ai_attachment_picker_sheet.dart';
export 'widgets/ai_chat_header.dart';
export 'widgets/ai_user_message_bubble.dart';
export 'widgets/ai_assistant_card.dart';
export 'widgets/donut_chart.dart';
export 'widgets/content_notice_view.dart';
export 'widgets/image_cropper/app_image_cropper.dart';
export 'widgets/custom_form/custom_form_upload.dart';
export 'widgets/custom_form/custom_form_file_picker.dart';
export 'widgets/custom_form/custom_form_toggle.dart';
export 'widgets/custom_form/custom_form_consent_label.dart';
export 'widgets/custom_form/custom_form_select_field.dart';

// Shell
export 'shell/app_shell.dart';

// Screens
export 'screens/ai_screen.dart';
export 'screens/ai_chat_immersive_screen.dart';
export 'screens/ai_chat_history_screen.dart';
export 'screens/bp_elearn_announcements_screen.dart';
export 'screens/bp_elearn_my_results_screen.dart';
export 'screens/privacy_policy_screen.dart';

// Navigation
export 'navigation/app_route.dart';
export 'navigation/route_names.dart';
export 'navigation/lesson_router.dart';
export 'package:go_router/go_router.dart';
export 'package:url_launcher/url_launcher.dart';

// Accessibility
export 'accessibility/app_semantics.dart';
export 'accessibility/app_focus.dart';
export 'accessibility/app_focusable.dart';
export 'accessibility/accessibility_guard.dart';

// Motion
export 'motion/accessibility_motion.dart';

// Network
export 'network/api_endpoints.dart';
export 'network/dio_provider.dart';
export 'network/file_downloader.dart';
export 'network/network_utils.dart';
export 'network/learnlens_network_client.dart';
export 'network/sse_parser.dart';
export 'network/learnlens_session_manager.dart';
export 'data/exceptions/learnlens_exception.dart';
export 'data/providers/generic_ai_chat_provider.dart';

// Utils
export 'utils/color_utils.dart';
export 'utils/date_formatter.dart';
export 'utils/time_formatter.dart';
export 'utils/lesson_type_icon_x.dart';
export 'utils/watermark_params.dart';
export 'utils/html_to_plain_text.dart';
export 'utils/device_orientation_helper.dart';
export 'utils/webview_fullscreen_helper.dart';
export 'utils/ai_chat_actions.dart';
export 'utils/ai_attachment_utils.dart';

// Localization
export 'localization/localization_provider.dart';
export 'localization/l10n_helper.dart';
export 'localization/language_display_name.dart';
export 'generated/l10n/app_localizations.dart';

// Payment
export 'payment/payment.dart';
export 'data/models/store_models.dart';
export 'data/models/product_custom_form_dto.dart';

// User State
export 'data/providers/user_provider.dart';
export 'data/repositories/user_repository.dart';
export 'data/models/festive_campaign_dto.dart';
export 'data/repositories/festive_campaign_repository.dart';
export 'data/providers/festive_campaign_provider.dart';

// Services
export 'services/meeting_service.dart';
export 'services/otp_auto_read_service.dart';
export 'services/phone_number_hint_service.dart';
export 'services/apple_iap_service.dart';
export 'services/apple_iap_recovery_controller.dart';
export 'data/services/sentry_service.dart';

// Integrations
export 'data/integrations/bp_elearn/bp_elearn_provider.dart';
export 'data/integrations/bp_elearn/bp_elearn_performance_provider.dart';
export 'data/integrations/bp_elearn/models/bp_elearn_announcement_dto.dart';
export 'data/integrations/bp_elearn/models/bp_elearn_paginated_response_dto.dart';
export 'data/integrations/bp_elearn/models/bp_elearn_performance_dto.dart';
