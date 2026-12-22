import '../../utils/time_formatter.dart';
import '../config/app_config.dart';
import 'exam_dto.dart';

/// Lesson content type.
enum LessonType {
  video,
  pdf,
  notes,
  embedContent,
  liveStream,
  attachment,
  test,
  assessment,
  videoConference,
  assignment,
  unknown,
}

/// Lesson progress status.
enum LessonProgressStatus { notStarted, inProgress, completed }

/// Lesson DTO — one content item within a chapter.
class LessonDto {
  final String id;
  final String chapterId;
  final String? courseId;
  final String? ancestorChapterIds;
  final String title;
  final LessonType type;
  final String duration; // e.g. "45 min"
  final LessonProgressStatus progressStatus;
  final bool isLocked;
  final int orderIndex;
  final String? chapterTitle;

  final String? uuid; // Root-level content UUID from json['uuid']
  final String? contentUrl;
  final String? subtitle;
  final String? subjectName;
  final int? subjectIndex;
  final int? lessonNumber;
  final int? totalLessons;
  final int? bookmarkId;
  final bool isRunning;
  final bool isUpcoming;
  final bool hasAttempts;
  final int pausedAttemptsCount;
  final bool disableAttemptResume;
  final bool allowRetake;
  final int maxRetakes;
  final String? image;
  final String? start;
  final String? end;
  final bool hasEnded;

  // New fields for sequential navigation and rich content (v2.4+)
  final String? nextContentId;
  final String? previousContentId;
  final String? htmlContent;
  final bool isDetailFetched;

  // Live Stream specific fields
  final String? chatEmbedUrl;
  final String? streamStatus;
  final bool showRecordedVideo;
  final String? liveStreamProvider;

  final bool isScheduled;
  final String? scheduledMessage;

  final String? attemptsUrl;
  final String? slug;
  final String? chapterSlug;
  final String? description;

  final bool enableTranscript;
  final String? videoSubtitleUrl;
  final bool isAiEnabled;
  final bool canEnableLearnlensAi;
  final String? learnlensAssetId;
  final String? learnlensAssetStatus;
  final String? aiNotesUrl;
  final String? lastWatchedDuration;
  final bool allowDownload;
  final bool watermarkBeforeDownload;
  final ExamDto? exam;

  // Video Conference specific fields
  final String? conferenceId;
  final String? password;
  final String? accessToken;
  final String? transcodingStatus;
  final bool isFreePreview;
  final bool isChapterContent;

  /// Whether solutions remain viewable after expiry (hasAttempts excludes paused-only attempts).
  bool get canViewSolutionsAfterExpiry =>
      (type == LessonType.test || type == LessonType.assessment) &&
      (progressStatus == LessonProgressStatus.completed || hasAttempts);

  /// Whether opening this lesson is blocked because access expired.
  bool get isExpired => hasEnded && !canViewSolutionsAfterExpiry;

  /// Formats [end] for expiry labels, or null when unavailable.
  String? get formattedEndDate {
    if (end == null) return null;
    final formatted = TimeFormatter.formatDate(end!);
    return (formatted != null && formatted.isNotEmpty) ? formatted : null;
  }

  /// Whether video transcoding is completed (or not set).
  bool get isTranscodingCompleted =>
      transcodingStatus == null ||
      transcodingStatus!.isEmpty ||
      transcodingStatus!.toLowerCase() == 'completed';

  /// Whether video is currently processing / transcoding.
  bool get isTranscodingProcessing =>
      type == LessonType.video && !isTranscodingCompleted;

  /// Whether LearnLens AI (Chat and Practice Quiz) is enabled and processed for this lesson.
  bool get isLearnlensAiAvailable =>
      isAiEnabled &&
      canEnableLearnlensAi &&
      learnlensAssetStatus?.toLowerCase() == 'completed';

  /// Whether LearnLens AI tabs should be exposed for this PDF lesson.
  bool get isPdfAiAvailable =>
      type == LessonType.pdf && AppConfig.enablePdfAi && isLearnlensAiAvailable;

  /// Whether this live stream or conference uses Zoom.
  bool get isZoom =>
      liveStreamProvider?.toLowerCase().contains('zoom') ?? false;

  /// Whether this Zoom lesson has a joinable conference ID or fallback URL.
  bool get hasJoinableZoomSource =>
      (conferenceId != null && conferenceId!.trim().isNotEmpty) ||
      (contentUrl != null && contentUrl!.trim().isNotEmpty);

  /// Whether this live stream or conference uses MS Teams.
  bool get isTeams =>
      liveStreamProvider?.toLowerCase().contains('teams') ?? false;

  /// Whether this live stream uses Jitsi/Fermion.
  bool get isFermion =>
      liveStreamProvider?.toLowerCase().contains('fermion') ?? false;

  /// Whether this live stream is completed/ended.
  bool get isStreamCompleted {
    final s = streamStatus?.toLowerCase();
    return s == 'completed' || s == 'ended';
  }

  /// Whether this live stream is currently running.
  bool get isStreamRunning {
    final s = streamStatus?.toLowerCase();
    return s == 'running' || s == 'live';
  }

  /// Checks if the lesson has enough metadata to be rendered without a specialized loader.
  bool get isComplete {
    if (isDetailFetched) return true;
    if (isScheduled) return true; // Scheduled lessons have their message ready

    switch (type) {
      case LessonType.video:
        if (isTranscodingProcessing) return true;
        return uuid != null && uuid!.isNotEmpty;
      case LessonType.liveStream:
        if (isFermion) {
          return contentUrl != null && contentUrl!.isNotEmpty;
        }
        return uuid != null && uuid!.isNotEmpty;
      case LessonType.notes:
      case LessonType.embedContent:
        return htmlContent != null && htmlContent!.isNotEmpty;
      case LessonType.pdf:
      case LessonType.attachment:
        return contentUrl != null && contentUrl!.isNotEmpty;
      case LessonType.assignment:
        return id.isNotEmpty;
      case LessonType.test:
      case LessonType.assessment:
        return exam != null;
      default:
        return true;
    }
  }

  const LessonDto({
    required this.id,
    required this.chapterId,
    this.courseId,
    this.ancestorChapterIds,
    required this.title,
    required this.type,
    required this.duration,
    required this.progressStatus,
    required this.isLocked,
    required this.orderIndex,
    this.chapterTitle,
    this.uuid,
    this.contentUrl,
    this.subtitle,
    this.subjectName,
    this.subjectIndex,
    this.lessonNumber,
    this.totalLessons,
    this.bookmarkId,
    this.isRunning = false,
    this.isUpcoming = false,
    this.hasAttempts = false,
    this.pausedAttemptsCount = 0,
    this.disableAttemptResume = false,
    this.allowRetake = true,
    this.maxRetakes = -1,
    this.image,
    this.start,
    this.end,
    this.hasEnded = false,
    this.nextContentId,
    this.previousContentId,
    this.htmlContent,
    this.isDetailFetched = false,
    this.chatEmbedUrl,
    this.streamStatus,
    this.showRecordedVideo = false,
    this.liveStreamProvider,
    this.isScheduled = false,
    this.scheduledMessage,
    this.attemptsUrl,
    this.slug,
    this.chapterSlug,
    this.description,
    this.enableTranscript = false,
    this.videoSubtitleUrl,
    this.isAiEnabled = false,
    this.canEnableLearnlensAi = false,
    this.learnlensAssetId,
    this.learnlensAssetStatus,
    this.aiNotesUrl,
    this.lastWatchedDuration,
    this.allowDownload = false,
    this.watermarkBeforeDownload = false,
    this.exam,
    this.conferenceId,
    this.password,
    this.accessToken,
    this.transcodingStatus,
    this.isFreePreview = false,
    this.isChapterContent = false,
  });

  LessonDto copyWith({
    bool? isScheduled,
    String? scheduledMessage,
    String? id,
    String? chapterId,
    String? courseId,
    String? ancestorChapterIds,
    String? title,
    LessonType? type,
    String? duration,
    LessonProgressStatus? progressStatus,
    bool? isLocked,
    int? orderIndex,
    String? chapterTitle,
    String? uuid,
    String? contentUrl,
    String? subtitle,
    String? subjectName,
    int? subjectIndex,
    int? lessonNumber,
    int? totalLessons,
    int? bookmarkId,
    bool? isRunning,
    bool? isUpcoming,
    bool? hasAttempts,
    int? pausedAttemptsCount,
    bool? disableAttemptResume,
    bool? allowRetake,
    int? maxRetakes,
    String? image,
    String? start,
    String? end,
    bool? hasEnded,
    String? description,
    String? nextContentId,
    String? previousContentId,
    String? htmlContent,
    bool? isDetailFetched,
    String? chatEmbedUrl,
    String? streamStatus,
    bool? showRecordedVideo,
    String? liveStreamProvider,
    String? attemptsUrl,
    String? slug,
    String? chapterSlug,
    bool? enableTranscript,
    String? videoSubtitleUrl,
    bool? isAiEnabled,
    bool? canEnableLearnlensAi,
    String? learnlensAssetId,
    String? learnlensAssetStatus,
    String? aiNotesUrl,
    String? lastWatchedDuration,
    bool? allowDownload,
    bool? watermarkBeforeDownload,
    ExamDto? exam,
    String? conferenceId,
    String? password,
    String? accessToken,
    String? transcodingStatus,
    bool? isFreePreview,
    bool? isChapterContent,
  }) {
    return LessonDto(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      courseId: courseId ?? this.courseId,
      ancestorChapterIds: ancestorChapterIds ?? this.ancestorChapterIds,
      title: title ?? this.title,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      progressStatus: progressStatus ?? this.progressStatus,
      isLocked: isLocked ?? this.isLocked,
      orderIndex: orderIndex ?? this.orderIndex,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      uuid: uuid ?? this.uuid,
      contentUrl: contentUrl ?? this.contentUrl,
      subtitle: subtitle ?? this.subtitle,
      subjectName: subjectName ?? this.subjectName,
      subjectIndex: subjectIndex ?? this.subjectIndex,
      lessonNumber: lessonNumber ?? this.lessonNumber,
      totalLessons: totalLessons ?? this.totalLessons,
      bookmarkId: bookmarkId ?? this.bookmarkId,
      isRunning: isRunning ?? this.isRunning,
      isUpcoming: isUpcoming ?? this.isUpcoming,
      hasAttempts: hasAttempts ?? this.hasAttempts,
      pausedAttemptsCount: pausedAttemptsCount ?? this.pausedAttemptsCount,
      disableAttemptResume: disableAttemptResume ?? this.disableAttemptResume,
      allowRetake: allowRetake ?? this.allowRetake,
      maxRetakes: maxRetakes ?? this.maxRetakes,
      image: image ?? this.image,
      start: start ?? this.start,
      end: end ?? this.end,
      hasEnded: hasEnded ?? this.hasEnded,
      description: description ?? this.description,
      nextContentId: nextContentId ?? this.nextContentId,
      previousContentId: previousContentId ?? this.previousContentId,
      htmlContent: htmlContent ?? this.htmlContent,
      isDetailFetched: isDetailFetched ?? this.isDetailFetched,
      chatEmbedUrl: chatEmbedUrl ?? this.chatEmbedUrl,
      streamStatus: streamStatus ?? this.streamStatus,
      showRecordedVideo: showRecordedVideo ?? this.showRecordedVideo,
      liveStreamProvider: liveStreamProvider ?? this.liveStreamProvider,
      isScheduled: isScheduled ?? this.isScheduled,
      scheduledMessage: scheduledMessage ?? this.scheduledMessage,
      attemptsUrl: attemptsUrl ?? this.attemptsUrl,
      slug: slug ?? this.slug,
      chapterSlug: chapterSlug ?? this.chapterSlug,
      enableTranscript: enableTranscript ?? this.enableTranscript,
      videoSubtitleUrl: videoSubtitleUrl ?? this.videoSubtitleUrl,
      isAiEnabled: isAiEnabled ?? this.isAiEnabled,
      canEnableLearnlensAi: canEnableLearnlensAi ?? this.canEnableLearnlensAi,
      learnlensAssetId: learnlensAssetId ?? this.learnlensAssetId,
      learnlensAssetStatus: learnlensAssetStatus ?? this.learnlensAssetStatus,
      aiNotesUrl: aiNotesUrl ?? this.aiNotesUrl,
      lastWatchedDuration: lastWatchedDuration ?? this.lastWatchedDuration,
      allowDownload: allowDownload ?? this.allowDownload,
      watermarkBeforeDownload:
          watermarkBeforeDownload ?? this.watermarkBeforeDownload,
      exam: exam ?? this.exam,
      conferenceId: conferenceId ?? this.conferenceId,
      password: password ?? this.password,
      accessToken: accessToken ?? this.accessToken,
      transcodingStatus: transcodingStatus ?? this.transcodingStatus,
      isFreePreview: isFreePreview ?? this.isFreePreview,
      isChapterContent: isChapterContent ?? this.isChapterContent,
    );
  }

  /// Merges this DTO with another (typically local cached) DTO to preserve
  /// rich metadata that might be missing in basic list API responses.
  LessonDto mergeWith(LessonDto? other) {
    if (other == null) return this;

    // Treat '0', '00:00', or '00:00:00' as effectively empty for duration merging
    bool isDurationEmpty(String? d) =>
        d == null ||
        d.isEmpty ||
        d == '0' ||
        d == '00:00' ||
        d == '00:00:00' ||
        d == '0:00:00';

    return copyWith(
      chapterId: (chapterId.isEmpty && other.chapterId.isNotEmpty)
          ? other.chapterId
          : chapterId,
      isChapterContent: isChapterContent || other.isChapterContent,
      title: (title.isEmpty && other.title.isNotEmpty) ? other.title : title,
      duration: (isDurationEmpty(duration) && !isDurationEmpty(other.duration))
          ? other.duration
          : duration,
      contentUrl: (contentUrl?.isEmpty ?? true) ? other.contentUrl : contentUrl,
      uuid: (uuid?.isEmpty ?? true) ? other.uuid : uuid,
      htmlContent: (htmlContent?.isEmpty ?? true)
          ? other.htmlContent
          : htmlContent,
      subtitle: (subtitle?.isEmpty ?? true) ? other.subtitle : subtitle,
      subjectName: (subjectName?.isEmpty ?? true)
          ? other.subjectName
          : subjectName,
      subjectIndex: subjectIndex ?? other.subjectIndex,
      lessonNumber: lessonNumber ?? other.lessonNumber,
      totalLessons: totalLessons ?? other.totalLessons,
      nextContentId: (nextContentId?.isEmpty ?? true)
          ? other.nextContentId
          : nextContentId,
      previousContentId: (previousContentId?.isEmpty ?? true)
          ? other.previousContentId
          : previousContentId,
      chapterTitle: (chapterTitle?.isEmpty ?? true)
          ? other.chapterTitle
          : chapterTitle,
      chapterSlug: (chapterSlug?.isEmpty ?? true)
          ? other.chapterSlug
          : chapterSlug,
      courseId: (courseId?.isEmpty ?? true) ? other.courseId : courseId,
      ancestorChapterIds: (ancestorChapterIds?.isEmpty ?? true)
          ? other.ancestorChapterIds
          : ancestorChapterIds,
      image: (image?.isEmpty ?? true) ? other.image : image,
      start: (start?.isEmpty ?? true) ? other.start : start,
      end: (end?.isEmpty ?? true) ? other.end : end,
      hasEnded: hasEnded || other.hasEnded,
      description: (description?.isEmpty ?? true)
          ? other.description
          : description,
      attemptsUrl: (attemptsUrl?.isEmpty ?? true)
          ? other.attemptsUrl
          : attemptsUrl,
      slug: (slug?.isEmpty ?? true) ? other.slug : slug,
      enableTranscript: enableTranscript || other.enableTranscript,
      videoSubtitleUrl: (videoSubtitleUrl?.isEmpty ?? true)
          ? other.videoSubtitleUrl
          : videoSubtitleUrl,
      isAiEnabled: isAiEnabled || other.isAiEnabled,
      canEnableLearnlensAi: canEnableLearnlensAi || other.canEnableLearnlensAi,
      learnlensAssetId: (learnlensAssetId?.isEmpty ?? true)
          ? other.learnlensAssetId
          : learnlensAssetId,
      learnlensAssetStatus: (learnlensAssetStatus?.isEmpty ?? true)
          ? other.learnlensAssetStatus
          : learnlensAssetStatus,
      aiNotesUrl: (aiNotesUrl?.isEmpty ?? true) ? other.aiNotesUrl : aiNotesUrl,
      lastWatchedDuration: (lastWatchedDuration?.isEmpty ?? true)
          ? other.lastWatchedDuration
          : lastWatchedDuration,
      isDetailFetched: isDetailFetched || other.isDetailFetched,
      bookmarkId: bookmarkId ?? other.bookmarkId,
      // Status flags: Prefer 'true' or more advanced progress
      isRunning: isRunning || other.isRunning,
      isUpcoming: isUpcoming || other.isUpcoming,
      hasAttempts: hasAttempts || other.hasAttempts,
      pausedAttemptsCount: pausedAttemptsCount > 0
          ? pausedAttemptsCount
          : other.pausedAttemptsCount,
      disableAttemptResume: disableAttemptResume || other.disableAttemptResume,
      allowRetake: allowRetake && other.allowRetake,
      maxRetakes: maxRetakes != -1 ? maxRetakes : other.maxRetakes,
      isLocked: isLocked,
      isFreePreview: isFreePreview,
      progressStatus: progressStatus != LessonProgressStatus.notStarted
          ? progressStatus
          : other.progressStatus,
      chatEmbedUrl: (chatEmbedUrl?.isEmpty ?? true)
          ? other.chatEmbedUrl
          : chatEmbedUrl,
      streamStatus: (streamStatus?.isEmpty ?? true)
          ? other.streamStatus
          : streamStatus,
      showRecordedVideo: showRecordedVideo || other.showRecordedVideo,
      liveStreamProvider: (liveStreamProvider?.isEmpty ?? true)
          ? other.liveStreamProvider
          : liveStreamProvider,
      isScheduled: isDetailFetched
          ? isScheduled
          : (isScheduled || other.isScheduled),
      scheduledMessage: isDetailFetched
          ? scheduledMessage
          : ((scheduledMessage?.isEmpty ?? true)
                ? other.scheduledMessage
                : scheduledMessage),
      allowDownload: allowDownload || other.allowDownload,
      watermarkBeforeDownload:
          watermarkBeforeDownload || other.watermarkBeforeDownload,
      exam: exam ?? other.exam,
      conferenceId: (conferenceId?.isEmpty ?? true)
          ? other.conferenceId
          : conferenceId,
      password: (password?.isEmpty ?? true) ? other.password : password,
      accessToken: (accessToken?.isEmpty ?? true)
          ? other.accessToken
          : accessToken,
      transcodingStatus: (transcodingStatus?.isEmpty ?? true)
          ? other.transcodingStatus
          : transcodingStatus,
      // Preserve specialized types (e.g. Attachment promoted to PDF, or Video promoted to Embed)
      type: (() {
        // If they are different, prefer the more specific one if one is 'attachment' or 'video'
        if (type == other.type) return type;

        // Promotion: Preference for PDF/Embed/Notes over generic Attachment/Video
        if (type == LessonType.attachment && other.type == LessonType.pdf) {
          return LessonType.pdf;
        }
        if (other.type == LessonType.attachment && type == LessonType.pdf) {
          return LessonType.pdf;
        }

        if (type == LessonType.video && other.type == LessonType.embedContent) {
          return LessonType.embedContent;
        }
        if (other.type == LessonType.video && type == LessonType.embedContent) {
          return LessonType.embedContent;
        }

        if (type == LessonType.video && other.type == LessonType.notes) {
          return LessonType.notes;
        }
        if (other.type == LessonType.video && type == LessonType.notes) {
          return LessonType.notes;
        }

        if (type == LessonType.assignment && other.type == LessonType.unknown) {
          return LessonType.assignment;
        }
        if (other.type == LessonType.assignment && type == LessonType.unknown) {
          return LessonType.assignment;
        }

        return type;
      })(),
    );
  }

  factory LessonDto.fromJson(Map<String, dynamic> json) {
    final type = _identifyLessonType(json);

    switch (type) {
      case LessonType.video:
        return _parseVideoLesson(json);
      case LessonType.embedContent:
        return _parseEmbedLesson(json);
      case LessonType.pdf:
        return _parsePdfLesson(json);
      case LessonType.notes:
        return _parseNotesLesson(json);
      case LessonType.attachment:
        return _parseAttachmentLesson(json);
      case LessonType.liveStream:
        return _parseLiveStreamLesson(json);
      case LessonType.videoConference:
        return _parseVideoConferenceLesson(json);
      case LessonType.test:
      case LessonType.assessment:
        return _parseExamLesson(json, type);
      case LessonType.assignment:
        return _parseAssignmentLesson(json);
      case LessonType.unknown:
        return _parseBase(json, type);
    }
  }

  static LessonType _identifyLessonType(Map<String, dynamic> json) {
    if (json['live_stream'] != null || json['live_stream_url'] != null) {
      return LessonType.liveStream;
    }

    final String providerVal = (json['provider'] ?? '')
        .toString()
        .toLowerCase();
    final bool isFlatLiveClass =
        json.containsKey('detail_url') ||
        json.containsKey('is_chapter_content') ||
        json.containsKey('meeting_id');

    if (isFlatLiveClass) {
      if (providerVal.contains('zoom')) {
        return LessonType.videoConference;
      }
      return LessonType.liveStream;
    }

    final String contentType =
        (json['content_type'] ?? json['type'] ?? json['kind'])
            ?.toString()
            .toLowerCase() ??
        '';

    if (json['video_conference'] != null ||
        contentType.contains('conference') ||
        contentType.contains('videoconference')) {
      return LessonType.videoConference;
    }

    if (contentType.contains('live')) {
      return LessonType.liveStream;
    }

    // Video vs Embed
    if (contentType.contains('video')) {
      final video = json['video'] as Map<String, dynamic>?;
      final bool isEmbedded =
          json['is_embedded_content'] as bool? ??
          video?['is_embedded_content'] as bool? ??
          false;
      return isEmbedded ? LessonType.embedContent : LessonType.video;
    }

    // Notes / Html
    if (contentType.contains('html') || contentType.contains('notes')) {
      return LessonType.notes;
    }

    // PDF vs Attachment
    if (contentType.contains('pdf')) return LessonType.pdf;
    if (contentType.contains('attachment')) {
      final attachment = json['attachment'] as Map<String, dynamic>?;
      final isRenderable = attachment?['is_renderable'] as bool? ?? false;
      return isRenderable ? LessonType.pdf : LessonType.attachment;
    }

    // Exams / Assessments
    if (contentType.contains('quiz') || contentType.contains('assessment')) {
      return LessonType.assessment;
    }
    if (contentType.contains('exam') ||
        contentType.contains('test') ||
        json['exam'] != null) {
      return LessonType.test;
    }

    // Assignment
    if (contentType.contains('assignment') || json['assignment'] != null) {
      return LessonType.assignment;
    }

    return LessonType.unknown; // Fallback
  }

  static LessonDto _parseAssignmentLesson(Map<String, dynamic> json) {
    final base = _parseBase(json, LessonType.assignment);

    final rawUrl = json['content_url'] as String? ?? json['url'] as String?;
    final webUrl = (rawUrl != null && !rawUrl.contains('/api/'))
        ? rawUrl
        : null;

    return base.copyWith(contentUrl: webUrl);
  }

  static LessonDto _parseVideoLesson(Map<String, dynamic> json) {
    final base = _parseBase(json, LessonType.video);

    return base.copyWith(contentUrl: null);
  }

  static LessonDto _parseEmbedLesson(Map<String, dynamic> json) {
    final base = _parseBase(json, LessonType.embedContent);
    final video = json['video'] as Map<String, dynamic>?;

    return base.copyWith(
      contentUrl:
          json['uuid']?.toString() ??
          video?['url']?.toString() ??
          json['url']?.toString(),
      htmlContent:
          video?['embed_code']?.toString() ??
          json['embed_code']?.toString() ??
          '',
      description:
          json['description']?.toString() ??
          video?['description']?.toString() ??
          base.description,
    );
  }

  static LessonDto _parsePdfLesson(Map<String, dynamic> json) {
    final base = _parseBase(json, LessonType.pdf);
    final attachment = json['attachment'] as Map<String, dynamic>?;

    return base.copyWith(
      contentUrl:
          json['content_url'] as String? ??
          attachment?['attachment_url'] as String? ??
          json['url'] as String?,
    );
  }

  static LessonDto _parseNotesLesson(Map<String, dynamic> json) {
    final base = _parseBase(json, LessonType.notes);
    final htmlContentData = json['html_content'] as Map<String, dynamic>?;

    return base.copyWith(
      contentUrl: json['html_content_url'] as String? ?? json['url'] as String?,
      htmlContent: htmlContentData?['text_html'] as String?,
    );
  }

  static LessonDto _parseAttachmentLesson(Map<String, dynamic> json) {
    final base = _parseBase(json, LessonType.attachment);
    final attachment = json['attachment'] as Map<String, dynamic>?;

    return base.copyWith(
      contentUrl:
          attachment?['attachment_url'] as String? ?? json['url'] as String?,
    );
  }

  static LessonDto _parseLiveStreamLesson(Map<String, dynamic> json) {
    final base = _parseBase(json, LessonType.liveStream);
    final liveStream = json['live_stream'] as Map<String, dynamic>?;
    final provider =
        liveStream?['provider']?.toString() ?? json['provider']?.toString();
    final isFermion =
        provider != null && provider.toLowerCase().contains('fermion');

    // Fermion uses the embed URL directly; TpStreams/others source the TPStreams
    // asset id from the root `uuid` (captured in `_parseBase`), so `contentUrl`
    // stays a real URL (or null).
    final String? fermionUrl =
        (liveStream?['stream_url'] ??
                liveStream?['join_url'] ??
                json['stream_url'] ??
                json['join_url'] ??
                json['content_url'] ??
                json['url'])
            as String?;
    final contentUrl = isFermion ? fermionUrl : null;

    // For Fermion, the raw duration value from the backend is in minutes (e.g., 60 = 60 minutes).
    // For other providers (like TpStreams), the raw value is parsed as seconds in _parseBase.
    String? duration;
    final String? rawDuration =
        json['duration']?.toString() ?? liveStream?['duration']?.toString();
    if (rawDuration != null && rawDuration.isNotEmpty) {
      final doubleValue = double.tryParse(rawDuration);
      if (doubleValue != null) {
        duration = '${doubleValue.toInt()} min';
      } else {
        duration = TimeFormatter.formatDuration(rawDuration);
      }
    }

    return base.copyWith(
      liveStreamProvider: provider,
      contentUrl: contentUrl,
      duration: duration ?? base.duration,
      chatEmbedUrl:
          (liveStream?['chat_embed_url'] ??
                  json['chat_embed_url'] ??
                  json['chat_url'])
              ?.toString(),
      streamStatus: (liveStream?['status'] ?? json['status'])?.toString(),
      showRecordedVideo:
          (liveStream?['show_recorded_video'] ?? json['show_recorded_video'])
              as bool? ??
          false,
    );
  }

  static LessonDto _parseVideoConferenceLesson(Map<String, dynamic> json) {
    final base = _parseBase(json, LessonType.videoConference);
    final videoConference = json['video_conference'] as Map<String, dynamic>?;
    final provider =
        videoConference?['provider']?.toString() ??
        json['provider']?.toString();

    String? duration;
    final rawDuration =
        json['duration']?.toString() ??
        videoConference?['duration']?.toString();
    if (rawDuration != null && rawDuration.isNotEmpty) {
      final doubleValue = double.tryParse(rawDuration);
      if (doubleValue != null) {
        duration = '${doubleValue.toInt()} min';
      } else {
        duration = TimeFormatter.formatDuration(rawDuration);
      }
    }

    return base.copyWith(
      liveStreamProvider: provider,
      contentUrl:
          videoConference?['join_url']?.toString() ??
          json['join_url']?.toString() ??
          json['url']?.toString(),
      duration: duration ?? base.duration,
      streamStatus:
          (videoConference?['state'] ??
                  videoConference?['status'] ??
                  json['state'] ??
                  json['status'])
              ?.toString(),
      showRecordedVideo:
          (videoConference?['show_recorded_video'] ??
                  json['show_recorded_video'])
              as bool? ??
          false,
      conferenceId:
          (videoConference?['conference_id'] ??
                  json['meeting_id'] ??
                  json['conference_id'])
              ?.toString(),
      password: (videoConference?['password'] ?? json['password'])?.toString(),
      accessToken: (videoConference?['access_token'] ?? json['access_token'])
          ?.toString(),
    );
  }

  static LessonDto _parseExamLesson(
    Map<String, dynamic> json,
    LessonType type,
  ) {
    final base = _parseBase(json, type);
    final exam = json['exam'] as Map<String, dynamic>?;

    return base.copyWith(
      attemptsUrl:
          json['attempts_url'] as String? ?? json['start_url'] as String?,
      slug:
          json['slug'] as String? ??
          exam?['slug'] as String? ??
          json['exam_slug'] as String?,
      exam: exam == null
          ? null
          : ExamDto.fromJson({
              ...exam,
              if (json['enable_explicit_skip_option'] case final bool enabled)
                'enable_explicit_skip_option': enabled,
            }),
    );
  }

  static LessonDto _parseBase(Map<String, dynamic> json, LessonType type) {
    String? getString(String key) => json[key]?.toString();
    final video = json['video'] as Map<String, dynamic>?;
    final liveStream = json['live_stream'] as Map<String, dynamic>?;
    final exam = json['exam'] as Map<String, dynamic>?;

    return LessonDto(
      id: getString('id') ?? getString('object_id') ?? '',
      chapterId: () {
        final val = json['chapter_id'] ?? json['chapter'] ?? json['chapterId'];
        if (val is Map) return val['id']?.toString() ?? '';
        return val?.toString() ?? '';
      }(),
      courseId: () {
        final val = json['course_id'] ?? json['course'] ?? json['courseId'];
        if (val is Map) return val['id']?.toString();
        return val?.toString();
      }(),
      ancestorChapterIds:
          json['ancestor_chapter_ids']?.toString() ??
          json['ancestorChapterIds']?.toString(),
      title: json['title'] as String? ?? json['name'] as String? ?? '',
      type: type,
      duration:
          TimeFormatter.formatDuration(
            json['duration']?.toString() ??
                video?['duration']?.toString() ??
                liveStream?['duration']?.toString() ??
                exam?['duration']?.toString(),
          ) ??
          '',
      progressStatus: (() {
        final parsed = _parseStatus(json['state'] ?? json['progressStatus']);
        if (parsed == LessonProgressStatus.completed) return parsed;

        final isVideoOrStream =
            type == LessonType.video || type == LessonType.liveStream;
        final total = (json['attempts_count'] as num?)?.toInt() ?? 0;
        final paused =
            (json['paused_attempts_count'] as num?)?.toInt() ??
            (exam?['paused_attempts_count'] as num?)?.toInt() ??
            0;
        final completedCount = total - paused;
        if (!isVideoOrStream && completedCount > 0) {
          return LessonProgressStatus.completed;
        }
        return parsed;
      })(),
      isLocked: (json['is_locked'] ?? json['isLocked']) as bool? ?? false,
      isFreePreview: json['free_preview'] as bool? ?? false,
      orderIndex:
          (json['order'] as num?)?.toInt() ??
          (json['orderIndex'] as num?)?.toInt() ??
          0,
      chapterSlug:
          json['chapter_slug'] as String? ??
          (json['chapter'] is String ? json['chapter'] as String : null),
      chapterTitle:
          json['chapter_title'] as String? ?? json['chapterTitle'] as String?,
      uuid: json['uuid']?.toString(),
      subtitle: json['subtitle'] as String?,
      subjectName:
          json['subject_name'] as String? ?? json['subjectName'] as String?,
      subjectIndex:
          (json['subject_index'] as num?)?.toInt() ??
          (json['subjectIndex'] as num?)?.toInt(),
      lessonNumber:
          (json['lesson_number'] as num?)?.toInt() ??
          (json['lessonNumber'] as num?)?.toInt(),
      totalLessons:
          (json['total_lessons'] as num?)?.toInt() ??
          (json['totalLessons'] as num?)?.toInt(),
      bookmarkId: () {
        final val = json['bookmark_id'] ?? json['bookmarkId'];
        if (val is num) return val.toInt();
        if (json['is_bookmarked'] == true || json['isBookmarked'] == true) {
          return 1;
        }
        return null;
      }(),
      image:
          json['cover_image_medium'] as String? ??
          json['cover_image'] as String?,
      start: getString('start') ?? getString('start_date'),
      end: getString('end'),
      hasEnded: json['has_ended'] as bool? ?? false,
      isRunning:
          json['is_running'] as bool? ??
          ['running', 'live'].contains(
                (liveStream?['status'] ?? json['status'])
                    ?.toString()
                    .toLowerCase(),
              ) ||
              (json['has_started'] as bool? ?? false),
      isUpcoming:
          json['is_upcoming'] as bool? ??
          ['upcoming', 'scheduled'].contains(
            (liveStream?['status'] ?? json['status'])?.toString().toLowerCase(),
          ),
      hasAttempts: (() {
        final total = (json['attempts_count'] as num?)?.toInt() ?? 0;
        final paused =
            (json['paused_attempts_count'] as num?)?.toInt() ??
            (exam?['paused_attempts_count'] as num?)?.toInt() ??
            0;
        return (total - paused) > 0;
      })(),
      pausedAttemptsCount:
          (json['paused_attempts_count'] as num?)?.toInt() ??
          (exam?['paused_attempts_count'] as num?)?.toInt() ??
          0,
      disableAttemptResume:
          json['disable_attempt_resume'] as bool? ??
          exam?['disable_attempt_resume'] as bool? ??
          false,
      allowRetake:
          json['allow_retake'] as bool? ??
          exam?['allow_retake'] as bool? ??
          true,
      maxRetakes:
          (json['max_retakes'] as num?)?.toInt() ??
          (exam?['max_retakes'] as num?)?.toInt() ??
          -1,
      nextContentId: getString('next_content_id'),
      previousContentId: getString('previous_content_id'),
      isDetailFetched: json['is_detail_fetched'] as bool? ?? false,
      isScheduled: json['error_code'] == 'scheduled',
      scheduledMessage: json['message'] as String?,
      description: getString('description'),
      enableTranscript:
          json['enable_transcript'] as bool? ??
          json['enableTranscript'] as bool? ??
          false,
      videoSubtitleUrl: () {
        final vs = json['video_subtitle'] ?? json['videoSubtitle'];
        if (vs is Map) {
          final jobStatus = vs['job_status']?.toString();
          if (jobStatus == 'COMPLETED') {
            return vs['url']?.toString();
          }
          return null;
        }
        return vs?.toString();
      }(),
      isAiEnabled: json['is_ai_enabled'] as bool? ?? false,
      canEnableLearnlensAi: json['can_enable_learnlens_ai'] as bool? ?? false,
      learnlensAssetId: json['learnlens_asset_id'] as String?,
      learnlensAssetStatus: json['learnlens_asset_status'] as String?,
      aiNotesUrl:
          json['ai_notes_url']?.toString() ?? json['aiNotesUrl']?.toString(),
      attemptsUrl: getString('attempts_url') ?? getString('attemptsUrl'),
      allowDownload:
          json['allow_download'] as bool? ??
          (json['attachment'] as Map<String, dynamic>?)?['allow_download']
              as bool? ??
          false,
      watermarkBeforeDownload:
          json['watermark_before_download'] as bool? ??
          (json['attachment']
                  as Map<String, dynamic>?)?['watermark_before_download']
              as bool? ??
          false,
      transcodingStatus:
          (video?['transcoding_status'] ??
                  json['transcoding_status'] ??
                  json['transcodingStatus'])
              ?.toString(),
      isChapterContent:
          (json['is_chapter_content'] ??
                  json['isChapterContent'] ??
                  liveStream?['is_chapter_content'] ??
                  liveStream?['isChapterContent'])
              as bool? ??
          false,
    );
  }

  static LessonProgressStatus _parseStatus(dynamic value) {
    final s = value?.toString().toLowerCase();
    if (s == 'completed' || s == '1') return LessonProgressStatus.completed;
    if (s == 'in_progress' || s == 'started' || s == '0') {
      return LessonProgressStatus.inProgress;
    }
    return LessonProgressStatus.notStarted;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapterId': chapterId,
      'courseId': courseId,
      'ancestorChapterIds': ancestorChapterIds,
      'title': title,
      'type': type.name,
      'duration': duration,
      'progressStatus': progressStatus.name,
      'isLocked': isLocked,
      'orderIndex': orderIndex,
      'chapterTitle': chapterTitle,
      'uuid': uuid,
      'contentUrl': contentUrl,
      'subtitle': subtitle,
      'subjectName': subjectName,
      'subjectIndex': subjectIndex,
      'lessonNumber': lessonNumber,
      'totalLessons': totalLessons,
      'bookmarkId': bookmarkId,
      'isRunning': isRunning,
      'isUpcoming': isUpcoming,
      'hasAttempts': hasAttempts,
      'disableAttemptResume': disableAttemptResume,
      'allowRetake': allowRetake,
      'maxRetakes': maxRetakes,
      'image': image,
      'start': start,
      'end': end,
      'hasEnded': hasEnded,
      'nextContentId': nextContentId,
      'previousContentId': previousContentId,
      'htmlContent': htmlContent,
      'chatEmbedUrl': chatEmbedUrl,
      'streamStatus': streamStatus,
      'showRecordedVideo': showRecordedVideo,
      'liveStreamProvider': liveStreamProvider,
      'description': description,
      'enableTranscript': enableTranscript,
      'videoSubtitleUrl': videoSubtitleUrl,
      'isAiEnabled': isAiEnabled,
      'canEnableLearnlensAi': canEnableLearnlensAi,
      'learnlensAssetId': learnlensAssetId,
      'learnlensAssetStatus': learnlensAssetStatus,
      'aiNotesUrl': aiNotesUrl,
      'lastWatchedDuration': lastWatchedDuration,
      'attemptsUrl': attemptsUrl,
      'slug': slug,
      'chapterSlug': chapterSlug,
      'allowDownload': allowDownload,
      'watermarkBeforeDownload': watermarkBeforeDownload,
      'isFreePreview': isFreePreview,
      'isChapterContent': isChapterContent,
      'exam': exam?.toJson(),
    };
  }
}
