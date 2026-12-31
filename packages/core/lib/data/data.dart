/// Unified Foundation for the Cortex App.
/// This barrel file re-exports all shared models, database infrastructure,
/// auth providers, and repositories.
library;

// Config
export 'config/app_config.dart';
export 'config/sdk_initialization.dart';
export 'config/institute_settings.dart';

// DTOs
export 'models/course_dto.dart';
export 'models/chapter_dto.dart';
export 'models/course_curriculum_dto.dart';
export 'models/lesson_dto.dart';
export 'models/live_class_dto.dart';
export 'models/forum_thread_dto.dart';
export 'models/user_progress_dto.dart';
export 'models/user_dto.dart';
export 'models/settings_models.dart';
export 'models/study_momentum_dto.dart';
export 'models/store_models.dart';
export 'models/product_custom_form_dto.dart';
export '../widgets/custom_form/custom_form_upload.dart' show CustomFormUpload;
export 'models/paginated_response_dto.dart';
export 'models/dashboard_dto.dart';
export 'models/exam_dto.dart';
export 'models/attempt_dto.dart';
export 'models/review_models.dart';
export 'models/section_dto.dart';
export 'models/question_dto.dart';
export 'models/answer_dto.dart';
export 'models/download_item.dart';
export 'models/doubt_dto.dart';
export 'models/bookmark_dto.dart';
export 'models/login_activity_dto.dart';
export 'models/post_dto.dart';
export 'models/quiz_review_result_dto.dart';
export 'models/custom_test_config_dto.dart';
export 'models/custom_exam_generation_dto.dart';
export 'models/custom_exam_attempt_dto.dart';
export 'models/learnlens_dto.dart';
export 'models/qotd_dto.dart';
export 'models/festive_campaign_dto.dart';

// Database
export 'db/tables/dashboard_tables.dart';
export 'db/tables/leaderboard_tables.dart';
export 'db/tables/subject_analytics_table.dart';
export 'db/app_database.dart';
export 'repositories/dashboard_repository.dart';
export 'repositories/downloads_repository.dart';
export 'services/pdf_downloader.dart';
export 'repositories/leaderboard_repository.dart';
export 'db/database_provider.dart';

// Auth
export 'auth/auth_provider.dart';
export 'auth/step_up_auth_provider.dart';
export 'auth/auth_local_data_source.dart';
export 'auth/types/auth_exception.dart';
export 'auth/types/registration_field.dart';
export 'auth/types/otp_delivery_channel.dart';

// Sources
export 'sources/data_source.dart';
export 'sources/mock_data_source.dart';
export 'sources/http_data_source.dart';
export 'sources/data_source_provider.dart';
export 'sources/study_momentum_provider.dart';
export 'sources/institute_settings_remote_data_source.dart';
export 'sources/institute_settings_local_data_source.dart';

// Exceptions
export 'exceptions/api_exception.dart';
export 'exceptions/learnlens_exception.dart';

// Network Endpoints
export '../network/api_endpoints.dart';

// Repositories
export 'repositories/user_progress_repository.dart';
export 'repositories/bookmark_repository.dart';
export 'repositories/doubt_repository.dart';
export 'repositories/live_classes_repository.dart';
export 'repositories/repository_providers.dart';
export 'repositories/institute_settings_repository.dart';
export 'repositories/festive_campaign_repository.dart';
export 'repositories/learnlens_repository.dart';
export 'repositories/qotd_repository.dart';
export 'utils/sso_url_builder.dart';
export 'providers/bookmark_provider.dart';
export 'providers/announcements_provider.dart';
export 'providers/institute_settings_provider.dart';
export 'providers/festive_campaign_provider.dart';
export 'providers/doubt_providers.dart';
export 'providers/qotd_provider.dart';

//service
export 'services/downloads_service.dart';
export 'services/pagination_service.dart';
export 'services/sentry_service.dart';
export 'services/webview_session_service.dart';

// Infra & Mocks
export 'sources/mock_data.dart';
export 'providers/offline_exams_provider.dart';
export 'providers/playback_settings_provider.dart';
export 'providers/playback_speed_prompt_provider.dart';
export 'providers/screenshot_block_provider.dart';
export 'providers/shared_preferences_provider.dart';
