import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network/uuid_utils.dart';
import '../data.dart';
import '../repositories/learnlens_repository.dart';

part 'generic_ai_chat_provider.g.dart';

const Object _sentinel = Object();

/// View model representing an individual chat message in the UI.
class GenericAiChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isSending;

  /// True while an assistant answer is still being streamed. The text is
  /// provisional and will be replaced by the authoritative answer.
  final bool isStreaming;
  final bool isStopped;
  final bool hasSendError;
  final bool hasGenerationError;
  final String? errorMessage;
  final String? errorCode;
  final String? requestId;
  final List<AiAttachmentDto> attachments;

  const GenericAiChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isSending = false,
    this.isStreaming = false,
    this.isStopped = false,
    this.hasSendError = false,
    this.hasGenerationError = false,
    this.errorMessage,
    this.errorCode,
    this.requestId,
    this.attachments = const [],
  });

  GenericAiChatMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    bool? isSending,
    bool? isStreaming,
    bool? isStopped,
    bool? hasSendError,
    bool? hasGenerationError,
    Object? errorMessage = _sentinel,
    Object? errorCode = _sentinel,
    Object? requestId = _sentinel,
    List<AiAttachmentDto>? attachments,
  }) {
    return GenericAiChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      isSending: isSending ?? this.isSending,
      isStreaming: isStreaming ?? this.isStreaming,
      isStopped: isStopped ?? this.isStopped,
      hasSendError: hasSendError ?? this.hasSendError,
      hasGenerationError: hasGenerationError ?? this.hasGenerationError,
      errorMessage: errorMessage == _sentinel
          ? this.errorMessage
          : errorMessage as String?,
      errorCode: errorCode == _sentinel ? this.errorCode : errorCode as String?,
      requestId: requestId == _sentinel ? this.requestId : requestId as String?,
      attachments: attachments ?? this.attachments,
    );
  }

  factory GenericAiChatMessage.fromDto(AiMessageDto dto) {
    final gen = dto.generation;
    final isGenFailed = gen?.isFailed == true;
    final isProcessing = gen?.isProcessing == true;
    final isStopped = gen?.isStopped == true;

    return GenericAiChatMessage(
      id: dto.messageId,
      text: dto.content,
      isUser: dto.isUser,
      timestamp: dto.createdAt,
      isSending: isProcessing,
      isStopped: isStopped,
      hasGenerationError: isGenFailed,
      errorMessage: gen?.errorMessage,
      errorCode: isGenFailed ? (gen?.status ?? 'generation_failed') : null,
      requestId: gen?.requestId,
      attachments: dto.attachments,
    );
  }
}

/// Represents an attachment staged in the composer before sending.
class StagedAttachment {
  final String localId;
  final String? attachmentId;
  final Uint8List? bytes;
  final String? fileName;
  final String? mimeType;
  final String? previewUrl;
  final bool isUploading;
  final bool hasError;
  final String? errorCode;
  final String? errorMessage;

  const StagedAttachment({
    required this.localId,
    this.attachmentId,
    this.bytes,
    this.fileName,
    this.mimeType,
    this.previewUrl,
    this.isUploading = false,
    this.hasError = false,
    this.errorCode,
    this.errorMessage,
  });

  StagedAttachment copyWith({
    String? localId,
    String? attachmentId,
    Uint8List? bytes,
    String? fileName,
    String? mimeType,
    String? previewUrl,
    bool? isUploading,
    bool? hasError,
    String? errorCode,
    String? errorMessage,
  }) {
    return StagedAttachment(
      localId: localId ?? this.localId,
      attachmentId: attachmentId ?? this.attachmentId,
      bytes: bytes ?? this.bytes,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      previewUrl: previewUrl ?? this.previewUrl,
      isUploading: isUploading ?? this.isUploading,
      hasError: hasError ?? this.hasError,
      errorCode: errorCode ?? this.errorCode,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// State of the Generic AI Chat screen and conversation thread.
class GenericAiChatState {
  final String? currentChatId;
  final String currentTitle;
  final List<GenericAiChatMessage> messages;
  final List<StagedAttachment> stagedAttachments;
  final bool isSending;
  final bool isGenerating;
  final bool isLoadingMessages;
  final bool hasMessagesError;
  final Object? messagesError;
  final String? quotaError;
  final DateTime? retryAt;
  final List<AiConversationDto> conversationHistory;
  final String? historyCursor;
  final bool isLoadingHistory;
  final bool hasMoreHistory;
  final bool hasHistoryError;
  final Object? historyError;
  final bool hasInitError;
  final bool hasAccessDenied;
  final bool isDeletingConversation;
  final bool isRenamingConversation;
  final bool imageAttachmentsEnabled;
  final int? maxMessagesPerConversation;
  final bool hasConversationLimitError;

  const GenericAiChatState({
    this.currentChatId,
    this.currentTitle = '',
    this.messages = const [],
    this.stagedAttachments = const [],
    this.isSending = false,
    this.isGenerating = false,
    this.isLoadingMessages = false,
    this.hasMessagesError = false,
    this.messagesError,
    this.quotaError,
    this.retryAt,
    this.conversationHistory = const [],
    this.historyCursor,
    this.isLoadingHistory = false,
    this.hasMoreHistory = false,
    this.hasHistoryError = false,
    this.historyError,
    this.hasInitError = false,
    this.hasAccessDenied = false,
    this.isDeletingConversation = false,
    this.isRenamingConversation = false,
    this.imageAttachmentsEnabled = false,
    this.maxMessagesPerConversation,
    this.hasConversationLimitError = false,
  });

  bool get hasActiveRateLimit {
    if (retryAt == null) return false;
    return DateTime.now().toUtc().isBefore(retryAt!);
  }

  /// Best-effort check against currently loaded messages; if history is
  /// paginated, the server remains the source of truth via `conversation_message_limit`.
  bool get isConversationLimitReached {
    if (hasConversationLimitError) return true;
    final limit = maxMessagesPerConversation;
    if (limit == null) return false;
    final userMessageCount = messages
        .where((m) => m.isUser && !m.hasSendError)
        .length;
    return userMessageCount >= limit;
  }

  bool hasActiveGeneration(String chatId) {
    return currentChatId == chatId && (isGenerating || isSending);
  }

  GenericAiChatState copyWith({
    Object? currentChatId = _sentinel,
    String? currentTitle,
    List<GenericAiChatMessage>? messages,
    List<StagedAttachment>? stagedAttachments,
    bool? isSending,
    bool? isGenerating,
    bool? isLoadingMessages,
    bool? hasMessagesError,
    Object? messagesError = _sentinel,
    Object? quotaError = _sentinel,
    Object? retryAt = _sentinel,
    List<AiConversationDto>? conversationHistory,
    Object? historyCursor = _sentinel,
    bool? isLoadingHistory,
    bool? hasMoreHistory,
    bool? hasHistoryError,
    Object? historyError = _sentinel,
    bool? hasInitError,
    bool? hasAccessDenied,
    bool? isDeletingConversation,
    bool? isRenamingConversation,
    bool? imageAttachmentsEnabled,
    Object? maxMessagesPerConversation = _sentinel,
    bool? hasConversationLimitError,
  }) {
    return GenericAiChatState(
      currentChatId: currentChatId == _sentinel
          ? this.currentChatId
          : currentChatId as String?,
      currentTitle: currentTitle ?? this.currentTitle,
      messages: messages ?? this.messages,
      stagedAttachments: stagedAttachments ?? this.stagedAttachments,
      isSending: isSending ?? this.isSending,
      isGenerating: isGenerating ?? this.isGenerating,
      isLoadingMessages: isLoadingMessages ?? this.isLoadingMessages,
      hasMessagesError: hasMessagesError ?? this.hasMessagesError,
      messagesError: messagesError == _sentinel
          ? this.messagesError
          : messagesError,
      quotaError: quotaError == _sentinel
          ? this.quotaError
          : quotaError as String?,
      retryAt: retryAt == _sentinel ? this.retryAt : retryAt as DateTime?,
      conversationHistory: conversationHistory ?? this.conversationHistory,
      historyCursor: historyCursor == _sentinel
          ? this.historyCursor
          : historyCursor as String?,
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      hasMoreHistory: hasMoreHistory ?? this.hasMoreHistory,
      hasHistoryError: hasHistoryError ?? this.hasHistoryError,
      historyError: historyError == _sentinel
          ? this.historyError
          : historyError,
      hasInitError: hasInitError ?? this.hasInitError,
      hasAccessDenied: hasAccessDenied ?? this.hasAccessDenied,
      isDeletingConversation:
          isDeletingConversation ?? this.isDeletingConversation,
      isRenamingConversation:
          isRenamingConversation ?? this.isRenamingConversation,
      imageAttachmentsEnabled:
          imageAttachmentsEnabled ?? this.imageAttachmentsEnabled,
      maxMessagesPerConversation: maxMessagesPerConversation == _sentinel
          ? this.maxMessagesPerConversation
          : maxMessagesPerConversation as int?,
      hasConversationLimitError:
          hasConversationLimitError ?? this.hasConversationLimitError,
    );
  }
}

/// Riverpod Notifier coordinating live AI chat operations with [LearnLensRepository].
@Riverpod(keepAlive: true)
class GenericAiChat extends _$GenericAiChat {
  /// Maximum polling attempts before timing out (30 attempts * 2s = 60s).
  static const int defaultMaxPollingAttempts = 30;

  static const int maxConversationTitleLength = 80;

  @visibleForTesting
  int maxPollingAttempts = defaultMaxPollingAttempts;

  @visibleForTesting
  Duration pollingInterval = const Duration(seconds: 2);

  /// Whether answers are streamed over the SSE routes. Web keeps the ordinary
  /// JSON turn routes so its behavior is unchanged.
  @visibleForTesting
  bool useStreaming = !kIsWeb;

  Timer? _pollingTimer;
  int _operationToken = 0;
  Future<void>? _syncInFlight;

  /// Streams that are still open. Stale streams keep draining in the
  /// background (their events are ignored via [_operationToken]) and are
  /// cancelled when the notifier is disposed.
  final Set<StreamSubscription<AiChatStreamEvent>> _activeStreams = {};
  final List<Completer<void>> _activeCompleters = [];

  /// Submission target per request ID. `null` means the first-message route.
  /// A retry must replay the exact same target even if a `chat_id` was
  /// learned in the meantime.
  final Map<String, String?> _submissionTargets = {};

  LearnLensRepository get _repository => ref.read(learnLensRepositoryProvider);

  @override
  GenericAiChatState build() {
    ref.onDispose(() {
      _operationToken++;
      _syncInFlight = null;
      _cancelPolling();
      _cancelActiveStreams();
    });
    return GenericAiChatState(
      imageAttachmentsEnabled:
          _repository.policy?.imageAttachmentsEnabled ?? false,
      maxMessagesPerConversation:
          _repository.policy?.maxMessagesPerConversation,
    );
  }

  /// Prepares the generic chat session when the AI tab opens.
  Future<void> initialize() async {
    try {
      state = state.copyWith(hasInitError: false, hasAccessDenied: false);
      await _repository.ensureGenericChatSession();
      final policy = _repository.policy;
      state = state.copyWith(
        hasAccessDenied: policy?.canGenerate == false,
        imageAttachmentsEnabled: policy?.imageAttachmentsEnabled ?? false,
        maxMessagesPerConversation: policy?.maxMessagesPerConversation,
      );
    } on LearnLensException catch (e) {
      if (_isAccessDeniedError(e)) {
        state = state.copyWith(hasAccessDenied: true, hasInitError: false);
      } else {
        state = state.copyWith(hasInitError: true);
      }
    } catch (e) {
      state = state.copyWith(hasInitError: true);
    }
  }

  bool _isAccessDeniedError(Object error) {
    if (error is LearnLensException) {
      if (error.isQuotaOrRateLimit) return false;
      return error.code == 'student_restricted' ||
          error.code == 'access_denied' ||
          error.statusCode == 403;
    }
    return false;
  }

  /// Stages a new image attachment by uploading it immediately to LearnLens.
  Future<void> stageAttachment({
    required Uint8List bytes,
    required String fileName,
    String mimeType = 'image/jpeg',
  }) async {
    final policy = _repository.policy;
    if (policy?.imageAttachmentsEnabled == false) {
      return;
    }
    final maxImages = policy?.maxImagesPerMessage ?? 4;
    if (state.stagedAttachments.length >= maxImages) {
      return;
    }

    final localId = UuidUtils.v4();
    final newAttachment = StagedAttachment(
      localId: localId,
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
      isUploading: true,
    );

    state = state.copyWith(
      stagedAttachments: [...state.stagedAttachments, newAttachment],
    );

    await _performAttachmentUpload(
      localId: localId,
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  /// Retries uploading a failed staged attachment.
  Future<void> retryAttachment(String localId) async {
    final matching = state.stagedAttachments
        .where((a) => a.localId == localId)
        .firstOrNull;
    if (matching == null || matching.bytes == null) {
      return;
    }
    if (matching.isUploading) return;

    final reset = state.stagedAttachments.map((a) {
      if (a.localId == localId) {
        return StagedAttachment(
          localId: a.localId,
          bytes: a.bytes,
          fileName: a.fileName,
          mimeType: a.mimeType,
          previewUrl: a.previewUrl,
          attachmentId: a.attachmentId,
          isUploading: true,
          hasError: false,
          errorCode: null,
          errorMessage: null,
        );
      }
      return a;
    }).toList();
    state = state.copyWith(stagedAttachments: reset);

    await _performAttachmentUpload(
      localId: localId,
      bytes: matching.bytes!,
      fileName: matching.fileName ?? 'attachment.jpg',
      mimeType: matching.mimeType ?? 'image/jpeg',
    );
  }

  Future<void> _performAttachmentUpload({
    required String localId,
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    try {
      DioMediaType? parsedContentType;
      try {
        parsedContentType = DioMediaType.parse(mimeType);
      } catch (_) {
        parsedContentType = DioMediaType('image', 'jpeg');
      }
      final multipart = MultipartFile.fromBytes(
        bytes,
        filename: fileName,
        contentType: parsedContentType,
      );
      final response = await _repository.uploadAttachments(files: [multipart]);
      if (response.items.isEmpty) {
        throw const LearnLensException(
          code: 'upload_failed',
          message: 'Upload response was empty',
        );
      }
      final uploaded = response.items.first;

      final isStillStaged = state.stagedAttachments.any(
        (a) => a.localId == localId,
      );
      if (!isStillStaged) {
        _repository
            .deleteAttachment(attachmentId: uploaded.attachmentId)
            .catchError((e, stackTrace) {
              dev.log(
                'Failed to delete orphaned in-flight attachment: ${uploaded.attachmentId}',
                name: 'GenericAiChatNotifier',
                error: e,
                stackTrace: stackTrace,
              );
            });
        return;
      }

      final updated = state.stagedAttachments.map((a) {
        if (a.localId == localId) {
          return a.copyWith(
            attachmentId: uploaded.attachmentId,
            previewUrl: uploaded.url,
            isUploading: false,
          );
        }
        return a;
      }).toList();

      state = state.copyWith(stagedAttachments: updated);
    } catch (e) {
      if (!state.stagedAttachments.any((a) => a.localId == localId)) {
        return;
      }
      final updated = state.stagedAttachments.map((a) {
        if (a.localId == localId) {
          return a.copyWith(
            isUploading: false,
            hasError: true,
            errorCode: e is LearnLensException
                ? (e.code ?? 'upload_failed')
                : 'upload_failed',
            errorMessage: e is LearnLensException ? e.message : null,
          );
        }
        return a;
      }).toList();

      state = state.copyWith(stagedAttachments: updated);
    }
  }

  /// Removes a staged attachment and cancels its upload on the server if already uploaded.
  Future<void> removeAttachment(String localId) async {
    final index = state.stagedAttachments.indexWhere(
      (a) => a.localId == localId,
    );
    if (index == -1) return;

    final item = state.stagedAttachments[index];
    final updated = List<StagedAttachment>.from(state.stagedAttachments)
      ..removeAt(index);
    state = state.copyWith(stagedAttachments: updated);

    final attId = item.attachmentId;
    if (attId != null && attId.isNotEmpty) {
      try {
        await _repository.deleteAttachment(attachmentId: attId);
      } catch (e, stackTrace) {
        dev.log(
          'Failed to delete uncommitted attachment: $attId',
          name: 'GenericAiChatNotifier',
          error: e,
          stackTrace: stackTrace,
        );
      }
    }
  }

  /// Clears all staged attachments and releases server storage.
  void clearStagedAttachments() {
    final current = state.stagedAttachments;
    state = state.copyWith(stagedAttachments: const []);
    for (final item in current) {
      final attId = item.attachmentId;
      if (attId != null && attId.isNotEmpty) {
        _repository.deleteAttachment(attachmentId: attId).catchError((
          e,
          stackTrace,
        ) {
          dev.log(
            'Failed to delete uncommitted attachment: $attId',
            name: 'GenericAiChatNotifier',
            error: e,
            stackTrace: stackTrace,
          );
        });
      }
    }
  }

  /// Sends a user message. If no conversation is active, starts a new conversation;
  /// otherwise sends a follow-up query in the existing conversation.
  Future<void> sendMessage(
    String query, {
    String? customRequestId,
    List<AiAttachmentDto>? replayAttachments,
  }) async {
    final trimmed = query.trim();
    final hasAttachments = replayAttachments != null
        ? replayAttachments.isNotEmpty
        : state.stagedAttachments.isNotEmpty;
    if (trimmed.isEmpty && !hasAttachments) return;
    if (state.hasAccessDenied ||
        state.isSending ||
        state.isGenerating ||
        state.isDeletingConversation) {
      return;
    }

    final isBlockedByConversationLimit = customRequestId == null
        ? state.isConversationLimitReached
        : state.hasConversationLimitError;
    if (state.hasActiveRateLimit || isBlockedByConversationLimit) {
      return;
    }

    if (customRequestId == null) {
      if (state.stagedAttachments.any((a) => a.isUploading || a.hasError)) {
        return;
      }
    }

    _syncInFlight = null;
    final token = ++_operationToken;
    final requestId = customRequestId ?? UuidUtils.v4();

    final List<String> attachmentIds;
    final List<AiAttachmentDto> attachments;

    if (customRequestId == null) {
      final staged = state.stagedAttachments;
      attachmentIds = staged
          .map((a) => a.attachmentId)
          .whereType<String>()
          .where((id) => id.isNotEmpty)
          .toList();
      attachments = staged
          .where(
            (a) =>
                !a.isUploading &&
                !a.hasError &&
                a.attachmentId != null &&
                a.attachmentId!.isNotEmpty,
          )
          .map(
            (a) => AiAttachmentDto(
              attachmentId: a.attachmentId!,
              url: a.previewUrl,
            ),
          )
          .toList();
    } else {
      final existingMsg = state.messages
          .cast<GenericAiChatMessage?>()
          .firstWhere(
            (m) => m?.requestId == customRequestId && m?.isUser == true,
            orElse: () => null,
          );
      attachments =
          replayAttachments ??
          existingMsg?.attachments ??
          const <AiAttachmentDto>[];
      attachmentIds = attachments
          .map((a) => a.attachmentId)
          .where((id) => id.isNotEmpty)
          .toList();
    }

    // Replays keep their original target; new submissions use the active chat.
    final String? targetChatId;
    if (customRequestId != null &&
        _submissionTargets.containsKey(customRequestId)) {
      targetChatId = _submissionTargets[customRequestId];
    } else {
      final current = state.currentChatId;
      targetChatId = (current == null || current.isEmpty) ? null : current;
    }
    _submissionTargets[requestId] = targetChatId;

    final tempUserId = 'temp_usr_${UuidUtils.v4()}';

    final optimisticUserMessage = GenericAiChatMessage(
      id: tempUserId,
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
      isSending: true,
      requestId: requestId,
      attachments: attachments,
    );

    state = state.copyWith(
      messages: [...state.messages, optimisticUserMessage],
      stagedAttachments: customRequestId == null
          ? const []
          : state.stagedAttachments,
      isSending: true,
      isGenerating: true,
      quotaError: null,
      retryAt: null,
    );

    if (useStreaming) {
      await _sendStreaming(
        requestId: requestId,
        query: trimmed,
        attachmentIds: attachmentIds,
        targetChatId: targetChatId,
        tempUserId: tempUserId,
        token: token,
      );
      return;
    }

    try {
      final AiChatTurnResponseDto turn;
      if (targetChatId == null) {
        turn = await _repository.startConversation(
          requestId: requestId,
          query: trimmed,
          attachmentIds: attachmentIds,
        );
      } else {
        turn = await _repository.sendFollowUpMessage(
          chatId: targetChatId,
          requestId: requestId,
          query: trimmed,
          attachmentIds: attachmentIds,
        );
      }

      if (token != _operationToken) {
        return;
      }
      _handleTurnResponse(turn, tempUserId, token);
    } catch (e) {
      if (token != _operationToken) return;
      _handleSendError(e, tempUserId, requestId: requestId);
    }
  }

  // ---------------------------------------------------------------------------
  // Streaming turn lifecycle
  // ---------------------------------------------------------------------------

  Future<void> _sendStreaming({
    required String requestId,
    required String query,
    List<String>? attachmentIds,
    required String? targetChatId,
    required String tempUserId,
    required int token,
  }) async {
    final Stream<AiChatStreamEvent> stream;
    try {
      stream = targetChatId == null
          ? _repository.streamConversation(
              requestId: requestId,
              query: query,
              attachmentIds: attachmentIds,
            )
          : _repository.streamFollowUpMessage(
              chatId: targetChatId,
              requestId: requestId,
              query: query,
              attachmentIds: attachmentIds,
            );
    } catch (e) {
      if (token != _operationToken) return;
      _handleSendError(e, tempUserId, requestId: requestId);
      return;
    }

    final provisionalId = 'stream_$requestId';
    final completer = Completer<void>();
    _activeCompleters.add(completer);
    var accepted = false;
    var finished = false;
    String? knownChatId = targetChatId;
    Future<void>? recovery;

    StreamSubscription<AiChatStreamEvent>? subscription;
    var streamClosed = false;

    // Resolves [sendMessage] once the stream is closed and any recovery
    // triggered by it has settled.
    void finish() {
      streamClosed = true;
      final active = subscription;
      if (active != null) _activeStreams.remove(active);
      _activeCompleters.remove(completer);
      if (completer.isCompleted) return;
      final pending = recovery;
      if (pending == null) {
        completer.complete();
      } else {
        pending.whenComplete(() {
          if (!completer.isCompleted) completer.complete();
        });
      }
    }

    void recover(Object? error) {
      finished = true;
      recovery = _recoverUncertainTurn(
        requestId: requestId,
        chatId: knownChatId,
        tempUserId: tempUserId,
        provisionalId: provisionalId,
        token: token,
        error: error,
      );
    }

    subscription = stream.listen(
      (event) {
        if (token != _operationToken || finished) return;

        switch (event.type) {
          case AiChatStreamEventType.accepted:
            accepted = true;
            final turn = event.turn!;
            if (turn.chatId.isNotEmpty) knownChatId = turn.chatId;
            _handleStreamAccepted(turn, tempUserId, provisionalId);
          case AiChatStreamEventType.delta:
            _appendDelta(provisionalId, event.text, requestId);
          case AiChatStreamEventType.done:
            finished = true;
            final turn = event.turn!;
            if (turn.chatId.isNotEmpty) knownChatId = turn.chatId;
            _handleTurnResponse(
              turn,
              tempUserId,
              token,
              provisionalId: provisionalId,
            );
          case AiChatStreamEventType.error:
            // The server could not finish the stream. The saved outcome is
            // unknown, so read status/history instead of guessing.
            recover(
              LearnLensException(
                message:
                    event.errorMessage ??
                    'The response could not be completed.',
                code: event.errorCode ?? 'stream_failed',
              ),
            );
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (token == _operationToken && !finished) {
          if (!accepted && _isDefinitiveRejection(error)) {
            // Ordinary JSON error before streaming started (401, 409, 422,
            // 429). The submission was rejected; nothing to recover.
            finished = true;
            _handleSendError(error, tempUserId, requestId: requestId);
          } else {
            // Timeouts, disconnects, malformed events: outcome unknown.
            recover(error);
          }
        }
        finish();
      },
      onDone: () {
        if (token == _operationToken && !finished) {
          // Connection closed without `done` or `error`.
          recover(null);
        }
        finish();
      },
      cancelOnError: true,
    );

    if (!streamClosed) _activeStreams.add(subscription);
    await completer.future;
  }

  void _handleStreamAccepted(
    AiChatTurnResponseDto turn,
    String tempUserId,
    String provisionalId,
  ) {
    final messages = _finalizeUserMessage(
      state.messages,
      tempUserId,
      turn.generation,
    );

    state = state.copyWith(
      currentChatId: turn.chatId.isNotEmpty ? turn.chatId : state.currentChatId,
      currentTitle: turn.title.isNotEmpty ? turn.title : state.currentTitle,
      messages: _ensureProvisional(
        messages,
        provisionalId,
        turn.generation.requestId.isNotEmpty ? turn.generation.requestId : null,
      ),
      isSending: false,
      isGenerating: true,
    );
  }

  void _appendDelta(String provisionalId, String text, String requestId) {
    if (text.isEmpty) return;
    final messages = _ensureProvisional(
      state.messages,
      provisionalId,
      requestId,
    );
    state = state.copyWith(
      messages: messages
          .map(
            (m) => m.id == provisionalId ? m.copyWith(text: m.text + text) : m,
          )
          .toList(),
    );
  }

  /// Returns [messages] with a provisional streaming assistant message present.
  List<GenericAiChatMessage> _ensureProvisional(
    List<GenericAiChatMessage> messages,
    String provisionalId,
    String? requestId,
  ) {
    if (messages.any((m) => m.id == provisionalId)) return messages;
    return [
      ...messages,
      GenericAiChatMessage(
        id: provisionalId,
        text: '',
        isUser: false,
        timestamp: DateTime.now(),
        isStreaming: true,
        requestId: requestId,
      ),
    ];
  }

  /// Marks the optimistic user message as accepted and adopts its server ID.
  List<GenericAiChatMessage> _finalizeUserMessage(
    List<GenericAiChatMessage> messages,
    String tempUserId,
    AiGenerationDto generation,
  ) {
    return messages.map((m) {
      if (m.id == tempUserId ||
          (m.isUser &&
              generation.userMessageId.isNotEmpty &&
              m.id == generation.userMessageId)) {
        return m.copyWith(
          id: generation.userMessageId.isNotEmpty
              ? generation.userMessageId
              : m.id,
          isSending: false,
          hasSendError: false,
          errorMessage: null,
          errorCode: null,
        );
      }
      return m;
    }).toList();
  }

  List<GenericAiChatMessage> _withoutStreaming(
    List<GenericAiChatMessage> messages,
  ) {
    return messages.where((m) => !m.isStreaming).toList();
  }

  /// Pre-stream rejections carry an HTTP 4xx status and are final; anything
  /// else (timeouts, connection loss, 5xx) leaves the outcome uncertain.
  bool _isDefinitiveRejection(Object error) {
    if (error is! LearnLensException) return false;
    final status = error.statusCode;
    if (status != null && status >= 400 && status < 500) return true;
    return error.code == 'invalid_message' || error.code == 'message_too_long';
  }

  /// Recovers a submission whose outcome is unknown using the documented
  /// status/history APIs. Never issues a new request ID or resubmits.
  Future<void> _recoverUncertainTurn({
    required String requestId,
    required String? chatId,
    required String tempUserId,
    required String provisionalId,
    required int token,
    Object? error,
  }) async {
    final uncertainError =
        error ??
        const LearnLensException(
          message: 'The connection to the AI assistant was interrupted.',
          code: 'stream_interrupted',
        );

    if (chatId == null || chatId.isEmpty) {
      // No conversation yet. Keep the request ID on the user message so the
      // user's retry replays the same first-message submission.
      if (token != _operationToken) return;
      _handleSendError(uncertainError, tempUserId, requestId: requestId);
      return;
    }

    try {
      final status = await _repository.getConversationStatus(chatId: chatId);
      if (token != _operationToken) return;

      final gen = status.generation;
      if (gen == null || gen.requestId != requestId) {
        // The server never accepted this submission. A manual retry replays
        // it idempotently.
        _handleSendError(uncertainError, tempUserId, requestId: requestId);
        return;
      }

      if (gen.isCompleted || gen.isStopped) {
        final page = await _repository.getMessages(chatId: chatId);
        if (token != _operationToken) return;
        _submissionTargets.remove(requestId);
        state = state.copyWith(
          currentChatId: chatId,
          currentTitle: status.title.isNotEmpty
              ? status.title
              : state.currentTitle,
          messages: page.items.map(GenericAiChatMessage.fromDto).toList(),
          isSending: false,
          isGenerating: false,
        );
        return;
      }

      if (gen.isFailed) {
        _submissionTargets.remove(requestId);
        _applyGenerationFailure(gen, tempUserId);
        return;
      }

      // Still processing or unresolved: keep the generating state and poll.
      state = state.copyWith(
        currentChatId: chatId,
        messages: _finalizeUserMessage(state.messages, tempUserId, gen),
        isSending: false,
        isGenerating: true,
      );
      _startStatusPolling(chatId, requestId, token);
    } catch (e) {
      if (token != _operationToken) return;
      _handleSendError(e, tempUserId, requestId: requestId);
    }
  }

  void _applyGenerationFailure(AiGenerationDto gen, String tempUserId) {
    final failureId = 'gen_fail_${gen.generationId}';
    final messages = _withoutStreaming(
      _finalizeUserMessage(state.messages, tempUserId, gen),
    );
    final alreadyShown = messages.any((m) => m.id == failureId);

    state = state.copyWith(
      messages: [
        ...messages,
        if (!alreadyShown)
          GenericAiChatMessage(
            id: failureId,
            text: '',
            isUser: false,
            timestamp: gen.finishedAt ?? DateTime.now(),
            hasGenerationError: true,
            errorMessage: gen.errorMessage,
            errorCode: 'generation_failed',
            requestId: gen.requestId,
          ),
      ],
      isSending: false,
      isGenerating: false,
    );
  }

  void _cancelActiveStreams() {
    for (final subscription in _activeStreams.toList()) {
      subscription.cancel();
    }
    _activeStreams.clear();
    for (final completer in _activeCompleters.toList()) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
    _activeCompleters.clear();
  }

  // ---------------------------------------------------------------------------
  // Turn completion (shared by JSON responses and stream `done` events)
  // ---------------------------------------------------------------------------

  void _handleTurnResponse(
    AiChatTurnResponseDto turn,
    String tempUserId,
    int token, {
    String? provisionalId,
  }) {
    if (token != _operationToken) return;
    final updatedMessages = _finalizeUserMessage(
      state.messages,
      tempUserId,
      turn.generation,
    );

    state = state.copyWith(
      currentChatId: turn.chatId.isNotEmpty ? turn.chatId : state.currentChatId,
      currentTitle: turn.title.isNotEmpty ? turn.title : state.currentTitle,
      messages: updatedMessages,
      isSending: false,
    );

    if (turn.generation.isProcessing || turn.generation.isUnresolved) {
      if (provisionalId != null) {
        // A replay ended while the original request is still running. Drop
        // any provisional text and keep the generating indicator visible.
        state = state.copyWith(
          messages: state.messages
              .map((m) => m.id == provisionalId ? m.copyWith(text: '') : m)
              .toList(),
        );
      }
      _startStatusPolling(turn.chatId, turn.generation.requestId, token);
      return;
    }

    // Terminal outcome: no replay will be needed for this request ID.
    _submissionTargets.remove(turn.generation.requestId);

    if (turn.generation.isFailed) {
      _applyGenerationFailure(turn.generation, tempUserId);
      return;
    }

    // Turn is completed: the answer is authoritative and replaces any
    // provisional text instead of being appended to it.
    final answer = turn.answer;
    if (answer != null && answer.isNotEmpty) {
      final assistantId =
          turn.generation.assistantMessageId ??
          'ast_${turn.generation.generationId}';
      final assistantMessage = GenericAiChatMessage(
        id: assistantId,
        text: answer,
        isUser: false,
        timestamp: turn.generation.finishedAt ?? DateTime.now(),
        requestId: turn.generation.requestId,
        isStopped: turn.generation.isStopped,
      );

      final messages = state.messages;
      final provisionalIndex = provisionalId == null
          ? -1
          : messages.indexWhere((m) => m.id == provisionalId);
      final List<GenericAiChatMessage> next;
      if (provisionalIndex != -1) {
        next = [...messages]..[provisionalIndex] = assistantMessage;
      } else if (messages.any((m) => m.id == assistantId)) {
        next = messages;
      } else {
        next = [..._withoutStreaming(messages), assistantMessage];
      }

      state = state.copyWith(
        messages: _withoutStreaming(next),
        isGenerating: false,
      );
    } else {
      state = state.copyWith(
        messages: _withoutStreaming(state.messages),
        isGenerating: false,
      );
    }
  }

  void _handleSendError(Object error, String tempUserId, {String? requestId}) {
    String? errorMessage;
    String? errorCode;
    DateTime? retryAt;
    String? quotaError;
    var hasConversationLimitError = state.hasConversationLimitError;
    final isAccessDenied = _isAccessDeniedError(error);

    if (error is LearnLensException) {
      errorMessage = error.message;
      errorCode = error.code ?? 'send_failed';
      if (error.isQuotaOrRateLimit) {
        quotaError = error.message;
        retryAt = error.retryAt;
        if (error.code == 'conversation_message_limit') {
          hasConversationLimitError = true;
        }
      }
    } else {
      errorMessage = error.toString();
      errorCode = 'send_failed';
    }

    final updatedMessages = _withoutStreaming(state.messages).map((m) {
      final matchesRequest =
          requestId != null && m.isUser && m.requestId == requestId;
      if (m.id == tempUserId || matchesRequest) {
        return m.copyWith(
          isSending: false,
          hasSendError: true,
          errorMessage: errorMessage,
          errorCode: errorCode,
        );
      }
      return m;
    }).toList();

    state = state.copyWith(
      messages: updatedMessages,
      isSending: false,
      isGenerating: false,
      quotaError: quotaError,
      retryAt: retryAt,
      hasConversationLimitError: hasConversationLimitError,
      hasAccessDenied: isAccessDenied ? true : state.hasAccessDenied,
    );
  }

  /// Retries a previously failed user message using the same [requestId] for idempotency.
  Future<void> retryLastSend({String? messageId}) async {
    if (state.isSending ||
        state.isGenerating ||
        state.hasActiveRateLimit ||
        state.isConversationLimitReached ||
        state.isDeletingConversation) {
      return;
    }

    final msgIndex = messageId != null
        ? state.messages.indexWhere((m) => m.id == messageId)
        : state.messages.lastIndexWhere((m) => m.isUser && m.hasSendError);

    if (msgIndex == -1) return;
    final failedMsg = state.messages[msgIndex];
    if (failedMsg.text.trim().isEmpty && failedMsg.attachments.isEmpty) return;

    final attachmentsToReplay = failedMsg.attachments;

    final updatedMessages = List<GenericAiChatMessage>.from(state.messages)
      ..removeAt(msgIndex);

    state = state.copyWith(messages: updatedMessages);

    await sendMessage(
      failedMsg.text,
      customRequestId: failedMsg.requestId,
      replayAttachments: attachmentsToReplay,
    );
  }

  /// Retries generation after an assistant response failure.
  Future<void> retryGeneration() async {
    if (state.isSending ||
        state.isGenerating ||
        state.hasActiveRateLimit ||
        state.hasConversationLimitError ||
        state.isDeletingConversation) {
      return;
    }

    // Remove the failed generation card
    final lastFailedIndex = state.messages.lastIndexWhere(
      (m) => !m.isUser && m.hasGenerationError,
    );
    if (lastFailedIndex == -1) return;

    // Find the preceding user prompt
    final userMsgIndex = state.messages
        .sublist(0, lastFailedIndex)
        .lastIndexWhere((m) => m.isUser);
    if (userMsgIndex == -1) return;

    final userMsg = state.messages[userMsgIndex];
    if (userMsg.text.trim().isEmpty && userMsg.attachments.isEmpty) return;

    final updatedMessages = List<GenericAiChatMessage>.from(state.messages)
      ..removeAt(lastFailedIndex);

    state = state.copyWith(messages: updatedMessages);

    await sendMessage(
      userMsg.text,
      customRequestId: userMsg.requestId,
      replayAttachments: userMsg.attachments,
    );
  }

  /// Starts polling `getConversationStatus` sequentially until the backend completes or fails generation,
  /// or until [maxPollingAttempts] is reached.
  void _startStatusPolling(String chatId, String requestId, int token) {
    _cancelPolling();

    int attempts = 0;

    void scheduleNextPoll() {
      if (token != _operationToken) return;

      _pollingTimer = Timer(pollingInterval, () async {
        if (token != _operationToken) return;

        attempts++;
        if (attempts >= maxPollingAttempts) {
          _cancelPolling();
          if (token != _operationToken) return;

          final timeoutMessage = GenericAiChatMessage(
            id: 'gen_fail_timeout_${UuidUtils.v4()}',
            text: '',
            isUser: false,
            timestamp: DateTime.now(),
            hasGenerationError: true,
            errorCode: 'timeout',
            requestId: requestId,
          );

          state = state.copyWith(
            messages: [..._withoutStreaming(state.messages), timeoutMessage],
            isGenerating: false,
          );
          return;
        }

        try {
          final status = await _repository.getConversationStatus(
            chatId: chatId,
          );
          if (token != _operationToken) return;

          final gen = status.generation;

          if (gen == null || gen.isProcessing || gen.isUnresolved) {
            scheduleNextPoll();
            return;
          }

          _cancelPolling();

          if (gen.isFailed) {
            final failureMessage = GenericAiChatMessage(
              id: 'gen_fail_${gen.generationId}',
              text: '',
              isUser: false,
              timestamp: gen.finishedAt ?? DateTime.now(),
              hasGenerationError: true,
              errorMessage: gen.errorMessage,
              errorCode: 'generation_failed',
              requestId: gen.requestId,
            );

            if (token != _operationToken) return;
            _submissionTargets.remove(requestId);
            state = state.copyWith(
              messages: [..._withoutStreaming(state.messages), failureMessage],
              isGenerating: false,
            );
          } else if (gen.isCompleted || gen.isStopped) {
            // Reconcile messages from server
            final messagePage = await _repository.getMessages(chatId: chatId);
            if (token != _operationToken) return;

            final reconciled = messagePage.items
                .map(GenericAiChatMessage.fromDto)
                .toList();

            _submissionTargets.remove(requestId);
            state = state.copyWith(messages: reconciled, isGenerating: false);
          }
        } catch (_) {
          // Continue sequential polling on transient error until max timeout or user navigation
          if (token == _operationToken) {
            scheduleNextPoll();
          }
        }
      });
    }

    scheduleNextPoll();
  }

  void _cancelPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  /// Fetches conversation history.
  Future<void> loadConversations({bool refresh = false}) async {
    if (state.isLoadingHistory) {
      return;
    }

    state = state.copyWith(
      isLoadingHistory: true,
      hasHistoryError: false,
      historyError: null,
    );

    try {
      final cursor = refresh ? null : state.historyCursor;
      final result = await _repository.listConversations(
        limit: 20,
        cursor: cursor,
      );

      final List<AiConversationDto> combined;
      if (refresh) {
        combined = result.items;
      } else {
        final existingIds = state.conversationHistory
            .map((c) => c.chatId)
            .toSet();
        final newUnique = result.items
            .where((c) => !existingIds.contains(c.chatId))
            .toList();
        combined = [...state.conversationHistory, ...newUnique];
      }

      state = state.copyWith(
        conversationHistory: combined,
        historyCursor: result.nextCursor,
        hasMoreHistory:
            result.nextCursor != null && result.nextCursor!.isNotEmpty,
        isLoadingHistory: false,
        hasHistoryError: false,
        historyError: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingHistory: false,
        hasHistoryError: true,
        historyError: e,
      );
    }
  }

  /// Switches active conversation thread and loads its message history.
  Future<void> selectConversation(String chatId) async {
    _cancelPolling();
    _submissionTargets.clear();
    _syncInFlight = null;
    clearStagedAttachments();
    final token = ++_operationToken;

    final matching = state.conversationHistory
        .where((c) => c.chatId == chatId)
        .firstOrNull;
    final matchingTitle = matching?.title ?? '';

    state = state.copyWith(
      currentChatId: chatId,
      currentTitle: matchingTitle,
      messages: const [],
      stagedAttachments: const [],
      isLoadingMessages: true,
      hasMessagesError: false,
      messagesError: null,
      isSending: false,
      isGenerating: false,
      quotaError: null,
      retryAt: null,
      hasConversationLimitError: false,
    );

    try {
      final page = await _repository.getMessages(chatId: chatId);
      if (token != _operationToken) {
        return;
      }

      final loaded = page.items.map(GenericAiChatMessage.fromDto).toList();

      state = state.copyWith(
        messages: loaded,
        isLoadingMessages: false,
        hasMessagesError: false,
        messagesError: null,
      );
    } catch (e) {
      if (token == _operationToken) {
        state = state.copyWith(
          isLoadingMessages: false,
          hasMessagesError: true,
          messagesError: e,
        );
      }
    }
  }

  /// Sets initial messages (e.g. for testing or pre-seeded conversations).
  void setInitialMessages(List<GenericAiChatMessage> messages) {
    state = state.copyWith(messages: messages);
  }

  /// Re-synchronizes conversation status and message history with LearnLens
  /// without creating duplicate turns or duplicate in-flight network requests.
  Future<void> syncCanonicalState() {
    if (_syncInFlight != null) return _syncInFlight!;
    late final Future<void> future;
    return _syncInFlight = future = _performSyncCanonicalState().whenComplete(
      () {
        if (identical(_syncInFlight, future)) {
          _syncInFlight = null;
        }
      },
    );
  }

  Future<void> _performSyncCanonicalState() async {
    final token = _operationToken;

    // Re-evaluate session policy if cached/updated on resume
    final policy = _repository.policy;
    if (policy != null) {
      final isDenied = !policy.canGenerate;
      final attachmentsEnabled = policy.imageAttachmentsEnabled;
      final maxMessages = policy.maxMessagesPerConversation;
      if (state.hasAccessDenied != isDenied ||
          state.imageAttachmentsEnabled != attachmentsEnabled ||
          state.maxMessagesPerConversation != maxMessages) {
        state = state.copyWith(
          hasAccessDenied: isDenied,
          imageAttachmentsEnabled: attachmentsEnabled,
          maxMessagesPerConversation: maxMessages,
        );
      }
    }

    final chatId = state.currentChatId;
    if (chatId == null || chatId.isEmpty) return;

    // Do not race with an active message send in flight
    if (state.isSending) return;

    try {
      final status = await _repository.getConversationStatus(chatId: chatId);
      final page = await _repository.getMessages(chatId: chatId);

      if (token != _operationToken || state.currentChatId != chatId) return;
      // Do not clobber if a user message send is in-flight or if an SSE stream is active
      if (state.isSending || _activeStreams.isNotEmpty) {
        return;
      }

      final gen = status.generation;
      final isStillProcessing =
          gen != null && (gen.isProcessing || gen.isUnresolved);

      final serverMessages = page.items
          .map(GenericAiChatMessage.fromDto)
          .toList();

      // Preserve uncommitted local messages (failed turns or pending sends),
      // deduplicating by stable requestId to avoid duplicates if the turn was accepted on the server.
      final uncommittedLocalMessages = state.messages.where((localMsg) {
        if (!localMsg.hasSendError && !localMsg.isSending) return false;
        final reqId = localMsg.requestId;
        if (reqId == null || reqId.isEmpty) return true;
        final alreadyOnServer = serverMessages.any(
          (serverMsg) =>
              serverMsg.requestId == reqId || serverMsg.id == localMsg.id,
        );
        return !alreadyOnServer;
      }).toList();

      state = state.copyWith(
        currentTitle: status.title.isNotEmpty
            ? status.title
            : state.currentTitle,
        messages: [...serverMessages, ...uncommittedLocalMessages],
        isSending: false,
        isGenerating: isStillProcessing,
      );

      if (isStillProcessing) {
        _startStatusPolling(chatId, gen.requestId, token);
      }
    } on LearnLensException catch (e, stackTrace) {
      if (_isAccessDeniedError(e) && token == _operationToken) {
        state = state.copyWith(
          hasAccessDenied: true,
          isSending: false,
          isGenerating: false,
        );
      } else {
        dev.log(
          'Failed to sync canonical AI chat state for chatId: $chatId',
          name: 'GenericAiChatNotifier',
          error: e,
          stackTrace: stackTrace,
        );
      }
    } catch (error, stackTrace) {
      dev.log(
        'Failed to sync canonical AI chat state for chatId: $chatId (${error.runtimeType})',
        name: 'GenericAiChatNotifier',
        error: error.runtimeType.toString(),
        stackTrace: stackTrace,
      );
    }
  }

  /// Deletes a conversation permanently from LearnLens and updates in-memory history.
  Future<bool> deleteConversation(String chatId) async {
    if (state.isDeletingConversation) {
      return false;
    }

    if (state.hasActiveGeneration(chatId)) {
      return false;
    }

    state = state.copyWith(isDeletingConversation: true);
    try {
      await _repository.deleteConversation(chatId: chatId);

      final updatedHistory = state.conversationHistory
          .where((c) => c.chatId != chatId)
          .toList();

      state = state.copyWith(
        conversationHistory: updatedHistory,
        isDeletingConversation: false,
      );

      if (state.currentChatId == chatId) {
        startNewChat();
      }

      return true;
    } catch (e, stackTrace) {
      dev.log(
        'Failed to delete conversation: $chatId',
        name: 'GenericAiChatNotifier',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(isDeletingConversation: false);
      return false;
    }
  }

  /// Renames an existing conversation on LearnLens and updates in-memory history.
  Future<bool> renameConversation(String chatId, String newTitle) async {
    if (state.isRenamingConversation || state.hasActiveGeneration(chatId)) {
      return false;
    }

    final sanitized = _sanitizeConversationTitle(newTitle);
    if (sanitized.isEmpty || sanitized.length > maxConversationTitleLength) {
      return false;
    }

    if (_isTitleUnchanged(chatId, sanitized)) {
      return true;
    }

    state = state.copyWith(isRenamingConversation: true);
    try {
      final updatedDto = await _repository.renameConversation(
        chatId: chatId,
        title: sanitized,
      );

      final resolvedTitle = updatedDto.title.isNotEmpty
          ? updatedDto.title
          : sanitized;

      state = state.copyWith(
        conversationHistory: _withUpdatedTitle(chatId, resolvedTitle),
        currentTitle: state.currentChatId == chatId
            ? resolvedTitle
            : state.currentTitle,
        isRenamingConversation: false,
      );

      return true;
    } catch (e, stackTrace) {
      dev.log(
        'Failed to rename conversation: $chatId',
        name: 'GenericAiChatNotifier',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(isRenamingConversation: false);
      return false;
    }
  }

  String _sanitizeConversationTitle(String title) =>
      title.trim().replaceAll(RegExp(r'\s+'), ' ');

  bool _isTitleUnchanged(String chatId, String sanitizedTitle) {
    final existing = state.conversationHistory
        .where((c) => c.chatId == chatId)
        .firstOrNull;
    return existing != null && existing.title.trim() == sanitizedTitle;
  }

  List<AiConversationDto> _withUpdatedTitle(String chatId, String newTitle) {
    return state.conversationHistory.map((c) {
      return c.chatId == chatId ? c.copyWith(title: newTitle) : c;
    }).toList();
  }

  /// Clears active conversation state and presents a clean empty canvas.
  void startNewChat() {
    _operationToken++;
    _syncInFlight = null;
    _cancelPolling();
    _submissionTargets.clear();
    clearStagedAttachments();
    state = state.copyWith(
      currentChatId: null,
      currentTitle: '',
      messages: const [],
      stagedAttachments: const [],
      isLoadingMessages: false,
      hasMessagesError: false,
      messagesError: null,
      isSending: false,
      isGenerating: false,
      quotaError: null,
      retryAt: null,
      hasConversationLimitError: false,
    );
  }
}

typedef GenericAiChatNotifier = GenericAiChat;
