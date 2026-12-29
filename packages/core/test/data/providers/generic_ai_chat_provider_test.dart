import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/repositories/learnlens_repository.dart';

class _FakeLearnLensRepository implements LearnLensRepository {
  int startConversationCalls = 0;
  int sendFollowUpCalls = 0;
  int getStatusCalls = 0;
  int getMessagesCalls = 0;
  int listConversationsCalls = 0;
  int ensureSessionCalls = 0;
  int deleteConversationCalls = 0;
  int renameConversationCalls = 0;
  int uploadAttachmentsCalls = 0;
  int deleteAttachmentCalls = 0;
  bool deleteAttachmentShouldThrow = false;

  String? lastQuery;
  String? lastRequestId;
  String? lastChatId;
  String? lastDeletedChatId;
  String? lastRenamedChatId;
  String? lastRenamedTitle;
  String? lastDeletedAttachmentId;
  List<String>? lastAttachmentIds;

  AiChatTurnResponseDto? nextTurnResponse;
  AiConversationDto? nextStatusResponse;
  AiMessagePageResult? nextMessagePage;
  AiConversationListDto? nextConversationList;
  Object? errorToThrow;
  Completer<AiChatTurnResponseDto>? turnCompleter;
  Completer<AiMessagePageResult>? messagePageCompleter;
  AiChatPolicyDto? customPolicy;

  @override
  AiChatPolicyDto? get policy =>
      customPolicy ??
      const AiChatPolicyDto(
        maxMessageCharacters: 4000,
        imageAttachmentsEnabled: true,
      );

  int streamConversationCalls = 0;
  int streamFollowUpCalls = 0;

  /// When set, scripts the events of the next streamed submission.
  Stream<AiChatStreamEvent> Function(
    String requestId,
    String query,
    String? chatId,
  )?
  streamFactory;

  @override
  Stream<AiChatStreamEvent> streamConversation({
    required String requestId,
    required String query,
    List<String>? attachmentIds,
    CancelToken? cancelToken,
  }) {
    streamConversationCalls++;
    lastAttachmentIds = attachmentIds;
    final factory = streamFactory;
    if (factory != null) {
      lastRequestId = requestId;
      lastQuery = query;
      return factory(requestId, query, null);
    }
    return _synthesizeStream(
      () => startConversation(
        requestId: requestId,
        query: query,
        attachmentIds: attachmentIds,
      ),
    );
  }

  @override
  Stream<AiChatStreamEvent> streamFollowUpMessage({
    required String chatId,
    required String requestId,
    required String query,
    List<String>? attachmentIds,
    CancelToken? cancelToken,
  }) {
    streamFollowUpCalls++;
    lastAttachmentIds = attachmentIds;
    final factory = streamFactory;
    if (factory != null) {
      lastChatId = chatId;
      lastRequestId = requestId;
      lastQuery = query;
      return factory(requestId, query, chatId);
    }
    return _synthesizeStream(
      () => sendFollowUpMessage(
        chatId: chatId,
        requestId: requestId,
        query: query,
        attachmentIds: attachmentIds,
      ),
    );
  }

  Object? uploadAttachmentsError;
  Completer<AiAttachmentUploadResponseDto>? uploadAttachmentsCompleter;
  DioMediaType? lastUploadedContentType;

  @override
  Future<AiAttachmentUploadResponseDto> uploadAttachments({
    required List<MultipartFile> files,
    CancelToken? cancelToken,
  }) async {
    uploadAttachmentsCalls++;
    if (files.isNotEmpty) {
      lastUploadedContentType = files.first.contentType;
    }
    if (uploadAttachmentsError != null) {
      throw uploadAttachmentsError!;
    }
    if (uploadAttachmentsCompleter != null) {
      return uploadAttachmentsCompleter!.future;
    }
    return AiAttachmentUploadResponseDto(
      items: List.generate(
        files.length,
        (i) => AiAttachmentDto(
          attachmentId: 'att-$i',
          url: 'https://cdn.example.com/att-$i.png',
        ),
      ),
    );
  }

  @override
  Future<void> deleteAttachment({
    required String attachmentId,
    CancelToken? cancelToken,
  }) async {
    deleteAttachmentCalls++;
    lastDeletedAttachmentId = attachmentId;
    if (deleteAttachmentShouldThrow) {
      throw Exception('Server error deleting attachment');
    }
  }

  /// Mirrors the JSON turn behaviour as `accepted` + `done` events so the
  /// existing scenarios also exercise the streaming path.
  Stream<AiChatStreamEvent> _synthesizeStream(
    Future<AiChatTurnResponseDto> Function() call,
  ) async* {
    final turn = await call();
    final gen = turn.generation;
    yield AiChatStreamEvent.accepted(
      AiChatTurnResponseDto(
        answer: null,
        chatId: turn.chatId,
        title: turn.title,
        generation: AiGenerationDto(
          generationId: gen.generationId,
          requestId: gen.requestId,
          userMessageId: gen.userMessageId,
          status: 'processing',
          createdAt: gen.createdAt,
        ),
      ),
    );
    yield AiChatStreamEvent.done(turn);
  }

  Object? ensureSessionError;

  @override
  Future<void> ensureGenericChatSession() async {
    ensureSessionCalls++;
    if (ensureSessionError != null) {
      throw ensureSessionError!;
    }
  }

  @override
  Future<AiChatTurnResponseDto> startConversation({
    required String requestId,
    required String query,
    List<String>? attachmentIds,
    CancelToken? cancelToken,
  }) async {
    startConversationCalls++;
    lastRequestId = requestId;
    lastQuery = query;
    lastAttachmentIds = attachmentIds;

    if (errorToThrow != null) {
      throw errorToThrow!;
    }

    if (turnCompleter != null) {
      return turnCompleter!.future;
    }

    return nextTurnResponse ??
        AiChatTurnResponseDto(
          chatId: 'chat-123',
          title: 'Title of $query',
          answer: 'Answer to $query',
          generation: AiGenerationDto(
            generationId: 'gen-1',
            requestId: requestId,
            userMessageId: 'usr-1',
            status: 'completed',
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }

  @override
  Future<AiChatTurnResponseDto> sendFollowUpMessage({
    required String chatId,
    required String requestId,
    required String query,
    List<String>? attachmentIds,
    CancelToken? cancelToken,
  }) async {
    sendFollowUpCalls++;
    lastChatId = chatId;
    lastRequestId = requestId;
    lastQuery = query;
    lastAttachmentIds = attachmentIds;

    if (errorToThrow != null) {
      throw errorToThrow!;
    }

    return nextTurnResponse ??
        AiChatTurnResponseDto(
          chatId: chatId,
          title: 'Follow-up Title',
          answer: 'Follow-up answer to $query',
          generation: AiGenerationDto(
            generationId: 'gen-2',
            requestId: requestId,
            userMessageId: 'usr-2',
            status: 'completed',
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }

  Completer<AiConversationDto>? statusCompleter;
  Object? getStatusError;

  @override
  Future<AiConversationDto> getConversationStatus({
    required String chatId,
    CancelToken? cancelToken,
  }) async {
    getStatusCalls++;
    if (getStatusError != null) {
      throw getStatusError!;
    }
    if (statusCompleter != null) {
      return statusCompleter!.future;
    }
    return nextStatusResponse ??
        AiConversationDto(
          chatId: chatId,
          title: 'Conversation Status',
          generation: AiGenerationDto(
            generationId: 'gen-poll',
            requestId: 'req-poll',
            userMessageId: 'usr-poll',
            status: 'completed',
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }

  Object? getMessagesError;

  @override
  Future<AiMessagePageResult> getMessages({
    required String chatId,
    int limit = 20,
    String? before,
    CancelToken? cancelToken,
  }) async {
    getMessagesCalls++;
    if (getMessagesError != null) {
      throw getMessagesError!;
    }
    if (messagePageCompleter != null) {
      return messagePageCompleter!.future;
    }
    return nextMessagePage ??
        AiMessagePageResult(
          items: [
            AiMessageDto(
              messageId: 'msg-1',
              role: 'user',
              content: 'What is Newton second law?',
              createdAt: DateTime(2026, 10, 16, 10, 0),
            ),
            AiMessageDto(
              messageId: 'msg-2',
              role: 'assistant',
              content: 'F = ma',
              createdAt: DateTime(2026, 10, 16, 10, 1),
            ),
          ],
        );
  }

  Object? listConversationsError;
  Object? deleteConversationError;
  Completer<void>? deleteConversationCompleter;
  Object? renameConversationError;

  @override
  Future<AiConversationDto> renameConversation({
    required String chatId,
    required String title,
    CancelToken? cancelToken,
  }) async {
    renameConversationCalls++;
    lastRenamedChatId = chatId;
    lastRenamedTitle = title;
    if (renameConversationError != null) {
      throw renameConversationError!;
    }
    return AiConversationDto(chatId: chatId, title: title);
  }

  @override
  Future<void> deleteConversation({
    required String chatId,
    CancelToken? cancelToken,
  }) async {
    deleteConversationCalls++;
    lastDeletedChatId = chatId;
    if (deleteConversationCompleter != null) {
      await deleteConversationCompleter!.future;
    }
    if (deleteConversationError != null) {
      throw deleteConversationError!;
    }
  }

  @override
  Future<AiConversationListDto> listConversations({
    int limit = 20,
    String? cursor,
  }) async {
    listConversationsCalls++;
    if (listConversationsError != null) {
      throw listConversationsError!;
    }
    return nextConversationList ??
        const AiConversationListDto(
          items: [
            AiConversationDto(chatId: 'hist-1', title: 'Calculus Help'),
            AiConversationDto(chatId: 'hist-2', title: 'Physics Vectors'),
          ],
        );
  }

  @override
  void validateMessage(String query) {}

  @override
  List<AiMessageDto> prependMessages({
    required List<AiMessageDto> olderMessages,
    required List<AiMessageDto> currentMessages,
  }) {
    return [...olderMessages, ...currentMessages];
  }

  @override
  Future<Map<String, dynamic>> createSession(int contentId) async => {};

  @override
  Future<LearnLensQuizResponseDto> fetchQuiz({
    required String orgUuid,
    required String assetId,
    String? sessionToken,
    int? contentId,
    String difficulty = 'medium',
    int questionCount = 5,
  }) async {
    return LearnLensQuizResponseDto(questions: []);
  }

  @override
  Future<LearnLensChatResponseDto> submitChat({
    required String orgUuid,
    required String assetId,
    String? sessionToken,
    int? contentId,
    required String query,
    required String conversationId,
  }) async {
    return LearnLensChatResponseDto(answer: '', conversationId: '');
  }
}

void main() {
  late _FakeLearnLensRepository fakeRepository;
  late ProviderContainer container;

  setUp(() {
    fakeRepository = _FakeLearnLensRepository();
    container = ProviderContainer(
      overrides: [
        learnLensRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('GenericAiChatNotifier - Conversation & Turns', () {
    test('initialize prepares the generic chat session', () async {
      final notifier = container.read(genericAiChatProvider.notifier);

      await notifier.initialize();

      expect(fakeRepository.ensureSessionCalls, 1);
      expect(container.read(genericAiChatProvider).hasInitError, isFalse);
    });

    test(
      'initialize sets hasInitError to true when session creation fails and recovers',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        fakeRepository.ensureSessionError = Exception('Session network failed');

        await notifier.initialize();

        expect(container.read(genericAiChatProvider).hasInitError, isTrue);

        // Retry succeeding resets hasInitError
        fakeRepository.ensureSessionError = null;
        await notifier.initialize();

        expect(container.read(genericAiChatProvider).hasInitError, isFalse);
      },
    );

    test('initial state is empty with no active conversation', () {
      final state = container.read(genericAiChatProvider);
      expect(state.currentChatId, isNull);
      expect(state.messages, isEmpty);
      expect(state.isSending, isFalse);
      expect(state.isGenerating, isFalse);
    });

    test(
      'sendMessage creates optimistic user message and dispatches startConversation when no chatId',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);

        final future = notifier.sendMessage('Explain thermodynamics');

        // Optimistic message should be present while waiting
        expect(container.read(genericAiChatProvider).messages.length, 1);
        expect(
          container.read(genericAiChatProvider).messages.first.text,
          'Explain thermodynamics',
        );
        expect(
          container.read(genericAiChatProvider).messages.first.isSending,
          isTrue,
        );

        await future;

        final state = container.read(genericAiChatProvider);
        expect(fakeRepository.startConversationCalls, 1);
        expect(state.currentChatId, 'chat-123');
        expect(state.messages.length, 2);
        expect(state.messages[0].isUser, isTrue);
        expect(state.messages[0].isSending, isFalse);
        expect(state.messages[1].isUser, isFalse);
        expect(state.messages[1].text, 'Answer to Explain thermodynamics');
        expect(state.isSending, isFalse);
        expect(state.isGenerating, isFalse);
      },
    );

    test(
      'sendMessage calls sendFollowUpMessage when chatId is already active',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);

        // First message
        await notifier.sendMessage('First query');
        expect(container.read(genericAiChatProvider).currentChatId, 'chat-123');

        // Follow up
        await notifier.sendMessage('Can you give an example?');

        expect(fakeRepository.sendFollowUpCalls, 1);
        expect(fakeRepository.lastChatId, 'chat-123');
        expect(container.read(genericAiChatProvider).messages.length, 4);
      },
    );

    test('empty or whitespace query is ignored', () async {
      final notifier = container.read(genericAiChatProvider.notifier);

      await notifier.sendMessage('   ');

      expect(fakeRepository.startConversationCalls, 0);
      expect(container.read(genericAiChatProvider).messages, isEmpty);
    });
  });

  group('GenericAiChatNotifier - Error Handling & Retry', () {
    test(
      'network failure marks user message as hasSendError and keeps requestId',
      () async {
        fakeRepository.errorToThrow = const LearnLensException(
          message: 'No Internet connection',
          code: 'network_error',
        );

        final notifier = container.read(genericAiChatProvider.notifier);
        await notifier.sendMessage('Hello AI');

        final state = container.read(genericAiChatProvider);
        expect(state.messages.length, 1);
        expect(state.messages.first.hasSendError, isTrue);
        expect(state.messages.first.errorMessage, 'No Internet connection');
        expect(state.messages.first.errorCode, 'network_error');
        expect(state.messages.first.requestId, isNotNull);

        // Clear error and retry
        fakeRepository.errorToThrow = null;
        await notifier.retryLastSend();

        final updatedState = container.read(genericAiChatProvider);
        expect(updatedState.messages.length, 2);
        expect(updatedState.messages[0].hasSendError, isFalse);
        expect(fakeRepository.startConversationCalls, 2);
        // Ensures the original request ID was preserved for idempotency
        expect(fakeRepository.lastRequestId, state.messages.first.requestId);
      },
    );

    test(
      'generation failure from server renders assistant failure card and allows retry',
      () async {
        fakeRepository.nextTurnResponse = AiChatTurnResponseDto(
          chatId: 'chat-fail',
          title: 'Failed query',
          answer: null,
          generation: AiGenerationDto(
            generationId: 'gen-failed',
            requestId: 'req-fail',
            userMessageId: 'usr-1',
            status: 'failed',
            errorMessage: 'Server overloaded. Please try again.',
            createdAt: DateTime.now().toUtc(),
          ),
        );

        final notifier = container.read(genericAiChatProvider.notifier);
        await notifier.sendMessage('Trigger fail');

        final state = container.read(genericAiChatProvider);
        expect(state.messages.length, 2);
        expect(state.messages[1].hasGenerationError, isTrue);
        expect(
          state.messages[1].errorMessage,
          'Server overloaded. Please try again.',
        );
        expect(state.messages[1].errorCode, 'generation_failed');

        // Retrying generation resubmits the preceding user prompt
        fakeRepository.nextTurnResponse = null;
        await notifier.retryGeneration();

        expect(fakeRepository.lastQuery, 'Trigger fail');
      },
    );

    test(
      'in-flight status polling times out after maxPollingAttempts and unlocks composer',
      () async {
        fakeRepository.nextTurnResponse = AiChatTurnResponseDto(
          chatId: 'chat-processing',
          title: 'Processing query',
          answer: null,
          generation: AiGenerationDto(
            generationId: 'gen-proc',
            requestId: 'req-proc',
            userMessageId: 'usr-proc',
            status: 'processing',
            createdAt: DateTime.now().toUtc(),
          ),
        );

        // Keep returning processing
        fakeRepository.nextStatusResponse = AiConversationDto(
          chatId: 'chat-processing',
          generation: AiGenerationDto(
            generationId: 'gen-proc',
            requestId: 'req-proc',
            userMessageId: 'usr-proc',
            status: 'processing',
            createdAt: DateTime.now().toUtc(),
          ),
        );

        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.maxPollingAttempts = 2;
        notifier.pollingInterval = const Duration(milliseconds: 10);

        await notifier.sendMessage('Please process this');

        final inFlightState = container.read(genericAiChatProvider);
        expect(inFlightState.isGenerating, isTrue);

        // Wait for polling attempts to exceed maxPollingAttempts
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final timedOutState = container.read(genericAiChatProvider);
        expect(timedOutState.isGenerating, isFalse);
        expect(timedOutState.messages.length, 2);
        expect(timedOutState.messages[1].hasGenerationError, isTrue);
        expect(timedOutState.messages[1].errorCode, 'timeout');
      },
    );

    test(
      'HTTP 429 quota exhaustion surfaces retry_at and blocks subsequent sends',
      () async {
        final retryTime = DateTime.now().toUtc().add(
          const Duration(minutes: 30),
        );
        fakeRepository.errorToThrow = LearnLensException(
          message: 'Hourly quota reached',
          code: 'hourly_message_limit',
          retryAt: retryTime,
        );

        final notifier = container.read(genericAiChatProvider.notifier);
        await notifier.sendMessage('Hit quota');

        final state = container.read(genericAiChatProvider);
        expect(state.hasActiveRateLimit, isTrue);
        expect(state.quotaError, 'Hourly quota reached');

        // Subsequent send is blocked by rate limit
        await notifier.sendMessage('Another query while blocked');
        expect(fakeRepository.startConversationCalls, 1);
      },
    );

    test(
      'non-quota API error sets hasSendError on message but does not set quotaError',
      () async {
        fakeRepository.errorToThrow = const LearnLensException(
          message: 'Invalid session token',
          code: 'session_missing_or_expired',
          statusCode: 401,
        );

        final notifier = container.read(genericAiChatProvider.notifier);
        await notifier.sendMessage('Hello');

        final state = container.read(genericAiChatProvider);
        expect(state.hasActiveRateLimit, isFalse);
        expect(state.quotaError, isNull);
        expect(state.messages.length, 1);
        expect(state.messages.first.hasSendError, isTrue);
        expect(state.messages.first.errorMessage, 'Invalid session token');
        expect(state.messages.first.errorCode, 'session_missing_or_expired');
      },
    );

    test(
      'retryLastSend and retryGeneration do not remove items if rate limited or sending',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);

        // Seed a failed user message and a failed generation
        final retryTime = DateTime.now().toUtc().add(
          const Duration(minutes: 10),
        );
        notifier.setInitialMessages([
          GenericAiChatMessage(
            id: 'failed_usr_1',
            text: 'Prompt to retry',
            isUser: true,
            timestamp: DateTime.now(),
            hasSendError: true,
          ),
          GenericAiChatMessage(
            id: 'failed_gen_1',
            text: '',
            isUser: false,
            timestamp: DateTime.now(),
            hasGenerationError: true,
          ),
        ]);

        // Put provider in rate-limited state
        fakeRepository.errorToThrow = LearnLensException(
          message: 'Rate limited',
          code: 'rate_limited',
          statusCode: 429,
          retryAt: retryTime,
        );
        await notifier.sendMessage('Trigger rate limit');

        expect(
          container.read(genericAiChatProvider).hasActiveRateLimit,
          isTrue,
        );

        // Attempt retryLastSend while rate limited
        await notifier.retryLastSend(messageId: 'failed_usr_1');
        final stateAfterRetrySend = container.read(genericAiChatProvider);
        expect(
          stateAfterRetrySend.messages.any((m) => m.id == 'failed_usr_1'),
          isTrue,
          reason:
              'Failed user message should not be removed when retry is blocked',
        );

        // Attempt retryGeneration while rate limited
        await notifier.retryGeneration();
        final stateAfterRetryGen = container.read(genericAiChatProvider);
        expect(
          stateAfterRetryGen.messages.any((m) => m.id == 'failed_gen_1'),
          isTrue,
          reason:
              'Failed generation message should not be removed when retry is blocked',
        );
      },
    );
  });

  group('GenericAiChatNotifier - Conversation History & Reset', () {
    test(
      'loadConversations populates history and supports pagination',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);

        await notifier.loadConversations(refresh: true);

        final state = container.read(genericAiChatProvider);
        expect(fakeRepository.listConversationsCalls, 1);
        expect(state.conversationHistory.length, 2);
        expect(state.conversationHistory[0].title, 'Calculus Help');
      },
    );

    test(
      'loadConversations deduplicates conversation items by chatId on subsequent calls',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);

        // First load
        await notifier.loadConversations(refresh: true);
        expect(
          container.read(genericAiChatProvider).conversationHistory.length,
          2,
        );

        // Second load with overlapping items without refresh
        await notifier.loadConversations(refresh: false);
        expect(
          container.read(genericAiChatProvider).conversationHistory.length,
          2,
        );
      },
    );

    test(
      'loadConversations sets hasHistoryError to true when repository throws and recovers on retry',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        fakeRepository.listConversationsError = Exception('Network error');

        await notifier.loadConversations(refresh: true);

        final state = container.read(genericAiChatProvider);
        expect(state.isLoadingHistory, isFalse);
        expect(state.hasHistoryError, isTrue);
        expect(state.conversationHistory, isEmpty);

        // Next successful load clears hasHistoryError
        fakeRepository.listConversationsError = null;
        await notifier.loadConversations(refresh: true);

        final updatedState = container.read(genericAiChatProvider);
        expect(updatedState.hasHistoryError, isFalse);
        expect(updatedState.conversationHistory, isNotEmpty);
      },
    );

    test(
      'selectConversation switches thread and loads message history',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);

        await notifier.selectConversation('hist-1');

        final state = container.read(genericAiChatProvider);
        expect(fakeRepository.getMessagesCalls, 1);
        expect(state.currentChatId, 'hist-1');
        expect(state.messages.length, 2);
        expect(state.messages[0].text, 'What is Newton second law?');
        expect(state.messages[1].text, 'F = ma');
      },
    );

    test(
      'selectConversation sets hasMessagesError to true when getMessages fails and recovers on retry',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);

        fakeRepository.getMessagesError = Exception(
          '401 Invalid session token',
        );

        await notifier.selectConversation('hist-1');

        final state = container.read(genericAiChatProvider);
        expect(state.isLoadingMessages, isFalse);
        expect(state.hasMessagesError, isTrue);
        expect(state.messages, isEmpty);

        // Next successful load clears hasMessagesError
        fakeRepository.getMessagesError = null;
        await notifier.selectConversation('hist-1');

        final updatedState = container.read(genericAiChatProvider);
        expect(updatedState.hasMessagesError, isFalse);
        expect(updatedState.messages, isNotEmpty);
      },
    );

    test('startNewChat resets state to a clean canvas', () async {
      final notifier = container.read(genericAiChatProvider.notifier);
      await notifier.sendMessage('Query to reset');
      expect(container.read(genericAiChatProvider).messages, isNotEmpty);

      notifier.startNewChat();

      final state = container.read(genericAiChatProvider);
      expect(state.currentChatId, isNull);
      expect(state.messages, isEmpty);
      expect(state.isSending, isFalse);
    });

    test(
      'in-flight sendMessage does not corrupt active conversation when user starts a new chat',
      () async {
        final completer = Completer<AiChatTurnResponseDto>();
        fakeRepository.turnCompleter = completer;

        final notifier = container.read(genericAiChatProvider.notifier);
        // Start sending in conversation A (in-flight)
        final sendFuture = notifier.sendMessage('Question in A');

        expect(container.read(genericAiChatProvider).messages.length, 1);
        expect(container.read(genericAiChatProvider).isSending, isTrue);

        // User starts a new chat before response arrives
        notifier.startNewChat();

        expect(container.read(genericAiChatProvider).messages, isEmpty);
        expect(container.read(genericAiChatProvider).currentChatId, isNull);

        // Response for conversation A finally arrives
        completer.complete(
          AiChatTurnResponseDto(
            chatId: 'chat-A',
            title: 'Chat A',
            answer: 'Late answer for A',
            generation: AiGenerationDto(
              generationId: 'gen-A',
              requestId: 'req-A',
              userMessageId: 'usr-A',
              status: 'completed',
              createdAt: DateTime.now().toUtc(),
            ),
          ),
        );
        await sendFuture;

        // State remains clean and empty canvas, not corrupted by chat A
        final state = container.read(genericAiChatProvider);
        expect(state.currentChatId, isNull);
        expect(state.messages, isEmpty);
        expect(state.isSending, isFalse);
        expect(state.isGenerating, isFalse);
      },
    );

    test(
      'in-flight sendMessage does not corrupt state when user switches conversation',
      () async {
        final completer = Completer<AiChatTurnResponseDto>();
        fakeRepository.turnCompleter = completer;

        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Question in A');

        // User switches to conversation B while A is in-flight
        fakeRepository.turnCompleter = null;
        await notifier.selectConversation('chat-B');

        expect(container.read(genericAiChatProvider).currentChatId, 'chat-B');

        // Response for A completes
        completer.complete(
          AiChatTurnResponseDto(
            chatId: 'chat-A',
            title: 'Chat A',
            answer: 'Late answer for A',
            generation: AiGenerationDto(
              generationId: 'gen-A',
              requestId: 'req-A',
              userMessageId: 'usr-A',
              status: 'completed',
              createdAt: DateTime.now().toUtc(),
            ),
          ),
        );
        await sendFuture;

        // Still on chat-B, not overwritten by chat-A
        final state = container.read(genericAiChatProvider);
        expect(state.currentChatId, 'chat-B');
        expect(
          state.messages.any((m) => m.text == 'Late answer for A'),
          isFalse,
        );
      },
    );

    test(
      'superseded polling callback does not cancel newer conversation polling timer',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.pollingInterval = const Duration(milliseconds: 10);

        // Chat A in processing
        fakeRepository.nextTurnResponse = AiChatTurnResponseDto(
          chatId: 'chat-A',
          title: 'Chat A',
          answer: null,
          generation: AiGenerationDto(
            generationId: 'gen-A',
            requestId: 'req-A',
            userMessageId: 'usr-A',
            status: 'processing',
            createdAt: DateTime.now().toUtc(),
          ),
        );

        final statusCompleterA = Completer<AiConversationDto>();
        fakeRepository.statusCompleter = statusCompleterA;

        await notifier.sendMessage('Query A');
        expect(container.read(genericAiChatProvider).isGenerating, isTrue);

        // Wait for first poll tick of Chat A to be in-flight
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(fakeRepository.getStatusCalls, 1);

        // User now starts Chat B while Chat A's poll is still awaiting statusCompleterA
        fakeRepository.statusCompleter = null;
        fakeRepository.nextTurnResponse = AiChatTurnResponseDto(
          chatId: 'chat-B',
          title: 'Chat B',
          answer: null,
          generation: AiGenerationDto(
            generationId: 'gen-B',
            requestId: 'req-B',
            userMessageId: 'usr-B',
            status: 'processing',
            createdAt: DateTime.now().toUtc(),
          ),
        );
        fakeRepository.nextStatusResponse = AiConversationDto(
          chatId: 'chat-B',
          generation: AiGenerationDto(
            generationId: 'gen-B',
            requestId: 'req-B',
            userMessageId: 'usr-B',
            status: 'completed',
            createdAt: DateTime.now().toUtc(),
          ),
        );

        notifier.startNewChat();
        await notifier.sendMessage('Query B');
        expect(container.read(genericAiChatProvider).currentChatId, 'chat-B');

        // Now Chat A's late status poll finally resolves
        statusCompleterA.complete(
          AiConversationDto(
            chatId: 'chat-A',
            generation: AiGenerationDto(
              generationId: 'gen-A',
              requestId: 'req-A',
              userMessageId: 'usr-A',
              status: 'processing',
              createdAt: DateTime.now().toUtc(),
            ),
          ),
        );

        // Allow Chat B's polling to tick and complete
        await Future<void>.delayed(const Duration(milliseconds: 30));

        final state = container.read(genericAiChatProvider);
        expect(state.currentChatId, 'chat-B');
        expect(state.isGenerating, isFalse);
      },
    );

    test(
      'GenericAiChatMessage.copyWith clears nullable error fields when null',
      () {
        final message = GenericAiChatMessage(
          id: 'msg_1',
          text: 'hello',
          isUser: true,
          timestamp: DateTime.now(),
          errorMessage: 'Some error',
          errorCode: 'some_code',
          requestId: 'req_123',
        );

        final cleared = message.copyWith(
          errorMessage: null,
          errorCode: null,
          requestId: null,
        );

        expect(cleared.errorMessage, isNull);
        expect(cleared.errorCode, isNull);
        expect(cleared.requestId, isNull);
        expect(cleared.id, 'msg_1');
        expect(cleared.text, 'hello');

        final preserved = message.copyWith(text: 'updated text');
        expect(preserved.errorMessage, 'Some error');
        expect(preserved.errorCode, 'some_code');
        expect(preserved.requestId, 'req_123');
        expect(preserved.text, 'updated text');
      },
    );
  });

  group('GenericAiChatNotifier - Streaming', () {
    AiGenerationDto generation({
      required String requestId,
      String status = 'processing',
      String? assistantMessageId,
      String? errorMessage,
    }) {
      return AiGenerationDto(
        generationId: 'gen-stream',
        requestId: requestId,
        userMessageId: 'usr-stream',
        assistantMessageId: assistantMessageId,
        status: status,
        errorMessage: errorMessage,
        createdAt: DateTime.now().toUtc(),
        finishedAt: status == 'processing' ? null : DateTime.now().toUtc(),
      );
    }

    AiChatTurnResponseDto turn({
      required String requestId,
      String chatId = 'chat-stream',
      String title = 'Streamed title',
      String? answer,
      String status = 'processing',
      String? assistantMessageId,
      String? errorMessage,
    }) {
      return AiChatTurnResponseDto(
        answer: answer,
        chatId: chatId,
        title: title,
        generation: generation(
          requestId: requestId,
          status: status,
          assistantMessageId: assistantMessageId,
          errorMessage: errorMessage,
        ),
      );
    }

    late StreamController<AiChatStreamEvent> controller;
    String? capturedRequestId;
    String? capturedChatId;

    setUp(() {
      controller = StreamController<AiChatStreamEvent>();
      capturedRequestId = null;
      capturedChatId = null;
      fakeRepository.streamFactory = (requestId, query, chatId) {
        capturedRequestId = requestId;
        capturedChatId = chatId;
        return controller.stream;
      };
    });

    tearDown(() async {
      if (!controller.isClosed) {
        if (capturedRequestId == null) controller.stream.listen((_) {});
        await controller.close();
      }
    });

    test(
      'renders user message immediately, appends deltas progressively, and replaces provisional text with done.answer',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);

        final sendFuture = notifier.sendMessage(
          'What is Newton\'s second law?',
        );

        var state = container.read(genericAiChatProvider);
        expect(state.messages.length, 1);
        expect(state.messages.single.isUser, isTrue);
        expect(state.messages.single.isSending, isTrue);
        expect(state.isSending, isTrue);
        expect(state.isGenerating, isTrue);
        expect(fakeRepository.streamConversationCalls, 1);
        expect(capturedChatId, isNull);

        final requestId = capturedRequestId!;
        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        await pumpEventQueue();

        state = container.read(genericAiChatProvider);
        expect(state.currentChatId, 'chat-stream');
        expect(state.currentTitle, 'Streamed title');
        expect(state.isSending, isFalse);
        expect(state.isGenerating, isTrue);
        expect(state.messages.length, 2);
        expect(state.messages[0].id, 'usr-stream');
        expect(state.messages[0].isSending, isFalse);
        expect(state.messages[1].isUser, isFalse);
        expect(state.messages[1].isStreaming, isTrue);
        expect(state.messages[1].text, isEmpty);

        controller.add(const AiChatStreamEvent.delta('Newton\'s second law '));
        controller.add(const AiChatStreamEvent.delta('states that F = ma.'));
        await pumpEventQueue();

        state = container.read(genericAiChatProvider);
        expect(state.messages.length, 2);
        expect(
          state.messages[1].text,
          'Newton\'s second law states that F = ma.',
        );
        expect(state.messages[1].isStreaming, isTrue);

        controller.add(
          AiChatStreamEvent.done(
            turn(
              requestId: requestId,
              title: 'Newton\'s Second Law',
              answer: 'Newton\'s second law states that F = ma.',
              status: 'completed',
              assistantMessageId: 'ast-stream',
            ),
          ),
        );
        await controller.close();
        await sendFuture;

        state = container.read(genericAiChatProvider);
        expect(state.messages.length, 2, reason: 'answer must not duplicate');
        expect(state.messages[1].id, 'ast-stream');
        expect(
          state.messages[1].text,
          'Newton\'s second law states that F = ma.',
        );
        expect(state.messages[1].isStreaming, isFalse);
        expect(state.currentTitle, 'Newton\'s Second Law');
        expect(state.isGenerating, isFalse);
        expect(state.isSending, isFalse);
      },
    );

    test(
      'done.answer overrides provisional text even when deltas differ',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q');
        final requestId = capturedRequestId!;

        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        controller.add(const AiChatStreamEvent.delta('partial garbage'));
        controller.add(
          AiChatStreamEvent.done(
            turn(
              requestId: requestId,
              answer: 'Authoritative answer',
              status: 'completed',
              assistantMessageId: 'ast-1',
            ),
          ),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.messages.length, 2);
        expect(state.messages[1].text, 'Authoritative answer');
        expect(state.messages.where((m) => m.isStreaming), isEmpty);
      },
    );

    test(
      'done with status failed discards provisional text and shows the failure card',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q');
        final requestId = capturedRequestId!;

        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        controller.add(const AiChatStreamEvent.delta('half an answer'));
        controller.add(
          AiChatStreamEvent.done(
            turn(
              requestId: requestId,
              status: 'failed',
              errorMessage: 'Unable to generate a response.',
            ),
          ),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.messages.length, 2);
        expect(state.messages[0].isUser, isTrue);
        expect(state.messages[0].hasSendError, isFalse);
        expect(state.messages[1].hasGenerationError, isTrue);
        expect(state.messages[1].isStreaming, isFalse);
        expect(state.messages[1].text, isEmpty);
        expect(
          state.messages[1].errorMessage,
          'Unable to generate a response.',
        );
        expect(state.isGenerating, isFalse);
      },
    );

    test(
      'done with status processing (replay) hands off to status polling',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.pollingInterval = const Duration(milliseconds: 5);
        fakeRepository.nextStatusResponse = AiConversationDto(
          chatId: 'chat-stream',
          generation: generation(
            requestId: 'ignored',
            status: 'completed',
            assistantMessageId: 'ast-poll',
          ),
        );

        final sendFuture = notifier.sendMessage('Q');
        final requestId = capturedRequestId!;
        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        controller.add(
          AiChatStreamEvent.done(
            turn(requestId: requestId, status: 'processing'),
          ),
        );
        await controller.close();
        await sendFuture;

        expect(container.read(genericAiChatProvider).isGenerating, isTrue);

        await Future<void>.delayed(const Duration(milliseconds: 30));

        final state = container.read(genericAiChatProvider);
        expect(fakeRepository.getStatusCalls, greaterThanOrEqualTo(1));
        expect(fakeRepository.getMessagesCalls, 1);
        expect(state.isGenerating, isFalse);
        expect(state.messages.where((m) => m.isStreaming), isEmpty);
        expect(state.messages.map((m) => m.id), ['msg-1', 'msg-2']);
      },
    );

    test(
      'error event after acceptance recovers the saved answer from status and history',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q');
        final requestId = capturedRequestId!;

        fakeRepository.nextStatusResponse = AiConversationDto(
          chatId: 'chat-stream',
          title: 'Recovered title',
          generation: generation(
            requestId: requestId,
            status: 'completed',
            assistantMessageId: 'ast-rec',
          ),
        );

        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        controller.add(const AiChatStreamEvent.delta('partial'));
        controller.add(
          const AiChatStreamEvent.error(
            code: 'stream_failed',
            message: 'The response stream could not be completed.',
          ),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(fakeRepository.getStatusCalls, 1);
        expect(fakeRepository.getMessagesCalls, 1);
        expect(state.messages.map((m) => m.id), ['msg-1', 'msg-2']);
        expect(state.messages.where((m) => m.isStreaming), isEmpty);
        expect(state.currentTitle, 'Recovered title');
        expect(state.isGenerating, isFalse);
        expect(state.isSending, isFalse);
        // Recovery never resubmits.
        expect(fakeRepository.streamConversationCalls, 1);
        expect(fakeRepository.startConversationCalls, 0);
      },
    );

    test(
      'disconnect without done after acceptance polls while the generation is still processing',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.pollingInterval = const Duration(milliseconds: 5);
        final sendFuture = notifier.sendMessage('Q');
        final requestId = capturedRequestId!;

        fakeRepository.nextStatusResponse = AiConversationDto(
          chatId: 'chat-stream',
          generation: generation(requestId: requestId, status: 'processing'),
        );

        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        await controller.close();
        await sendFuture;

        var state = container.read(genericAiChatProvider);
        expect(state.isGenerating, isTrue, reason: 'still waiting on server');
        expect(state.messages.last.isStreaming, isTrue);
        expect(fakeRepository.getStatusCalls, 1);

        fakeRepository.nextStatusResponse = AiConversationDto(
          chatId: 'chat-stream',
          generation: generation(
            requestId: requestId,
            status: 'failed',
            errorMessage: 'Timed out',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 30));

        state = container.read(genericAiChatProvider);
        expect(state.isGenerating, isFalse);
        expect(state.messages.where((m) => m.isStreaming), isEmpty);
        expect(state.messages.last.hasGenerationError, isTrue);
        expect(state.messages.last.errorMessage, 'Timed out');
      },
    );

    test(
      'disconnect before acceptance marks the message for manual retry and preserves the request ID',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q');
        final requestId = capturedRequestId!;

        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.messages.length, 1);
        expect(state.messages.single.hasSendError, isTrue);
        expect(state.messages.single.isSending, isFalse);
        expect(state.messages.single.requestId, requestId);
        expect(state.isGenerating, isFalse);
        expect(state.isSending, isFalse);
        expect(fakeRepository.getStatusCalls, 0);
        expect(fakeRepository.streamConversationCalls, 1);

        // Manual retry replays the exact same request ID on the same route.
        controller = StreamController<AiChatStreamEvent>();
        final retryFuture = notifier.retryLastSend();
        expect(fakeRepository.streamConversationCalls, 2);
        expect(fakeRepository.streamFollowUpCalls, 0);
        expect(capturedRequestId, requestId);
        controller.add(
          AiChatStreamEvent.done(
            turn(
              requestId: requestId,
              answer: 'Replayed answer',
              status: 'completed',
              assistantMessageId: 'ast-replay',
            ),
          ),
        );
        await controller.close();
        await retryFuture;

        final replayed = container.read(genericAiChatProvider);
        expect(replayed.messages.length, 2);
        expect(replayed.messages[1].text, 'Replayed answer');
      },
    );

    test(
      'retry of an uncertain first message stays on the first-message route after chat_id is learned',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q');
        final requestId = capturedRequestId!;

        // Status lookup fails during recovery.
        fakeRepository.getStatusError = const LearnLensException(
          message: 'No internet connection',
          code: 'network_error',
        );

        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        await controller.close();
        await sendFuture;

        var state = container.read(genericAiChatProvider);
        expect(state.currentChatId, 'chat-stream');
        expect(state.messages.length, 1);
        expect(state.messages.single.hasSendError, isTrue);
        expect(state.messages.single.requestId, requestId);
        expect(state.isGenerating, isFalse);

        fakeRepository.getStatusError = null;
        controller = StreamController<AiChatStreamEvent>();
        final retryFuture = notifier.retryLastSend();

        expect(fakeRepository.streamConversationCalls, 2);
        expect(fakeRepository.streamFollowUpCalls, 0);
        expect(capturedChatId, isNull);
        expect(capturedRequestId, requestId);

        controller.add(
          AiChatStreamEvent.done(
            turn(
              requestId: requestId,
              answer: 'A',
              status: 'completed',
              assistantMessageId: 'ast-1',
            ),
          ),
        );
        await controller.close();
        await retryFuture;

        state = container.read(genericAiChatProvider);
        expect(state.messages.length, 2);
        expect(state.messages[1].text, 'A');
      },
    );

    test(
      'status showing a different request marks the submission as not accepted',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        await notifier.selectConversation('chat-existing');
        fakeRepository.nextStatusResponse = AiConversationDto(
          chatId: 'chat-existing',
          generation: generation(
            requestId: 'someone-else',
            status: 'completed',
          ),
        );

        final sendFuture = notifier.sendMessage('Follow up');
        final requestId = capturedRequestId!;
        expect(fakeRepository.streamFollowUpCalls, 1);
        expect(capturedChatId, 'chat-existing');

        controller.addError(
          const LearnLensException(
            message: 'Connection timed out',
            code: 'timeout',
          ),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(fakeRepository.getStatusCalls, 1);
        final userMsg = state.messages.last;
        expect(userMsg.isUser, isTrue);
        expect(userMsg.hasSendError, isTrue);
        expect(userMsg.requestId, requestId);
        expect(state.isGenerating, isFalse);
      },
    );

    test(
      'pre-stream 401 rejection uses the send-error path without recovery',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q');

        controller.addError(
          const LearnLensException(
            message: 'Unable to connect to AI assistant. Please try again.',
            code: 'session_missing_or_expired',
            statusCode: 401,
          ),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.messages.single.hasSendError, isTrue);
        expect(state.messages.single.errorCode, 'session_missing_or_expired');
        expect(state.isGenerating, isFalse);
        expect(fakeRepository.getStatusCalls, 0);
      },
    );

    test('pre-stream 429 quota rejection blocks further sends', () async {
      final notifier = container.read(genericAiChatProvider.notifier);
      final sendFuture = notifier.sendMessage('Q');

      controller.addError(
        LearnLensException(
          message: 'Hourly limit reached',
          code: 'hourly_message_limit',
          statusCode: 429,
          retryAt: DateTime.now().toUtc().add(const Duration(minutes: 10)),
        ),
      );
      await controller.close();
      await sendFuture;

      final state = container.read(genericAiChatProvider);
      expect(state.hasActiveRateLimit, isTrue);
      expect(state.quotaError, 'Hourly limit reached');

      await notifier.sendMessage('Another');
      expect(fakeRepository.streamConversationCalls, 1);
    });

    test(
      'malformed stream surfaces as a send error without exposing raw exceptions',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q');

        controller.addError(
          const LearnLensException(
            message: 'Received an invalid response from AI assistant.',
            code: 'malformed_stream_event',
          ),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.messages.single.hasSendError, isTrue);
        expect(state.messages.single.errorCode, 'malformed_stream_event');
        expect(state.isGenerating, isFalse);
        expect(state.isSending, isFalse);
      },
    );

    test(
      'late stream events are ignored after the user starts a new chat',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q in A');
        final requestId = capturedRequestId!;

        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        await pumpEventQueue();
        expect(
          container.read(genericAiChatProvider).currentChatId,
          'chat-stream',
        );

        notifier.startNewChat();

        controller.add(const AiChatStreamEvent.delta('late text'));
        controller.add(
          AiChatStreamEvent.done(
            turn(
              requestId: requestId,
              answer: 'late answer',
              status: 'completed',
              assistantMessageId: 'ast-late',
            ),
          ),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.currentChatId, isNull);
        expect(state.messages, isEmpty);
        expect(state.isGenerating, isFalse);
      },
    );

    test(
      'late stream events cannot update a newly selected conversation',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('Q in A');
        final requestId = capturedRequestId!;
        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        await pumpEventQueue();

        await notifier.selectConversation('chat-B');
        final before = container.read(genericAiChatProvider).messages;

        controller.add(const AiChatStreamEvent.delta('from A'));
        controller.add(
          const AiChatStreamEvent.error(code: 'stream_failed', message: 'x'),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.currentChatId, 'chat-B');
        expect(state.messages.map((m) => m.id), before.map((m) => m.id));
        expect(state.messages.any((m) => m.text.contains('from A')), isFalse);
        expect(state.isGenerating, isFalse);
        // Recovery for A was skipped: only the selectConversation load ran.
        expect(fakeRepository.getStatusCalls, 0);
        expect(fakeRepository.getMessagesCalls, 1);
      },
    );

    test(
      'duplicate submissions are ignored while a stream is active',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final sendFuture = notifier.sendMessage('First');
        final requestId = capturedRequestId!;

        await notifier.sendMessage('Second while streaming');
        expect(fakeRepository.streamConversationCalls, 1);
        expect(container.read(genericAiChatProvider).messages.length, 1);

        controller.add(AiChatStreamEvent.accepted(turn(requestId: requestId)));
        await pumpEventQueue();
        await notifier.sendMessage('Third while streaming');
        expect(fakeRepository.streamConversationCalls, 1);
        expect(fakeRepository.streamFollowUpCalls, 0);

        controller.add(
          AiChatStreamEvent.done(
            turn(
              requestId: requestId,
              answer: 'A',
              status: 'completed',
              assistantMessageId: 'ast-1',
            ),
          ),
        );
        await controller.close();
        await sendFuture;

        // Once finished, a follow-up is accepted on the learned chat.
        controller = StreamController<AiChatStreamEvent>();
        final followUp = notifier.sendMessage('Fourth');
        expect(fakeRepository.streamFollowUpCalls, 1);
        expect(capturedChatId, 'chat-stream');
        await controller.close();
        await followUp;
      },
    );

    test(
      'follow-up stream targets the active conversation and appends in place',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        await notifier.selectConversation('hist-1');
        expect(container.read(genericAiChatProvider).messages.length, 2);

        final sendFuture = notifier.sendMessage('Follow up');
        final requestId = capturedRequestId!;
        expect(capturedChatId, 'hist-1');

        controller.add(
          AiChatStreamEvent.accepted(
            turn(requestId: requestId, chatId: 'hist-1'),
          ),
        );
        controller.add(const AiChatStreamEvent.delta('More '));
        controller.add(const AiChatStreamEvent.delta('detail.'));
        controller.add(
          AiChatStreamEvent.done(
            turn(
              requestId: requestId,
              chatId: 'hist-1',
              answer: 'More detail.',
              status: 'completed',
              assistantMessageId: 'ast-follow',
            ),
          ),
        );
        await controller.close();
        await sendFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.currentChatId, 'hist-1');
        expect(state.messages.map((m) => m.id), [
          'msg-1',
          'msg-2',
          'usr-stream',
          'ast-follow',
        ]);
        expect(state.messages.last.text, 'More detail.');
      },
    );

    test(
      'web mode keeps the JSON turn route and never opens a stream',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.useStreaming = false;

        await notifier.sendMessage('Hello from web');

        expect(fakeRepository.streamConversationCalls, 0);
        expect(fakeRepository.startConversationCalls, 1);
        expect(fakeRepository.getStatusCalls, 0);
        final state = container.read(genericAiChatProvider);
        expect(state.isGenerating, isFalse);
        expect(state.messages.length, 2);
        expect(state.messages[1].text, 'Answer to Hello from web');
        expect(state.messages.where((m) => m.isStreaming), isEmpty);
      },
    );

    test('policy canGenerate parses from JSON with default true', () {
      const defaultPolicy = AiChatPolicyDto();
      expect(defaultPolicy.canGenerate, isTrue);

      final restrictedPolicy = AiChatPolicyDto.fromJson({
        'can_generate': false,
      });
      expect(restrictedPolicy.canGenerate, isFalse);
      expect(restrictedPolicy.toJson()['can_generate'], isFalse);
    });

    test(
      'initialize sets hasAccessDenied when policy.canGenerate is false',
      () async {
        fakeRepository.customPolicy = const AiChatPolicyDto(canGenerate: false);
        final notifier = container.read(genericAiChatProvider.notifier);

        await notifier.initialize();

        expect(container.read(genericAiChatProvider).hasAccessDenied, isTrue);

        // Sending message should be rejected when access is restricted
        await notifier.sendMessage('Test restricted');
        expect(container.read(genericAiChatProvider).messages, isEmpty);
      },
    );

    test('initialize sets imageAttachmentsEnabled from policy', () async {
      fakeRepository.customPolicy = const AiChatPolicyDto(
        imageAttachmentsEnabled: true,
      );
      final notifier = container.read(genericAiChatProvider.notifier);

      await notifier.initialize();

      expect(
        container.read(genericAiChatProvider).imageAttachmentsEnabled,
        isTrue,
      );
    });

    test(
      'initialize sets hasAccessDenied when session creation returns 403 or student_restricted',
      () async {
        fakeRepository.ensureSessionError = const LearnLensException(
          message: 'Student access restricted',
          statusCode: 403,
          code: 'student_restricted',
          type: ApiErrorType.forbidden,
        );
        final notifier = container.read(genericAiChatProvider.notifier);

        await notifier.initialize();

        final state = container.read(genericAiChatProvider);
        expect(state.hasAccessDenied, isTrue);
        expect(state.hasInitError, isFalse);
      },
    );

    test('sendMessage is a no-op when hasAccessDenied is true', () async {
      final notifier = container.read(genericAiChatProvider.notifier);
      container.read(genericAiChatProvider.notifier).state = container
          .read(genericAiChatProvider)
          .copyWith(hasAccessDenied: true);

      final startCallsBefore = fakeRepository.startConversationCalls;
      final streamCallsBefore = fakeRepository.streamConversationCalls;

      await notifier.sendMessage('Blocked message');

      final state = container.read(genericAiChatProvider);
      expect(state.messages, isEmpty);
      expect(fakeRepository.startConversationCalls, startCallsBefore);
      expect(fakeRepository.streamConversationCalls, streamCallsBefore);
    });

    test(
      'syncCanonicalState refreshes canonical status and messages',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.setInitialMessages([
          GenericAiChatMessage(
            id: 'temp-1',
            text: 'Hello',
            isUser: true,
            timestamp: DateTime.now(),
          ),
        ]);
        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(currentChatId: 'chat-sync-1');

        fakeRepository.nextStatusResponse = const AiConversationDto(
          chatId: 'chat-sync-1',
          title: 'Refreshed Title',
        );
        fakeRepository.nextMessagePage = AiMessagePageResult(
          items: [
            AiMessageDto(
              messageId: 'm1',
              role: 'user',
              content: 'Hello',
              createdAt: DateTime.now(),
            ),
            AiMessageDto(
              messageId: 'm2',
              role: 'assistant',
              content: 'Canonical Answer',
              createdAt: DateTime.now(),
            ),
          ],
        );

        await notifier.syncCanonicalState();

        final state = container.read(genericAiChatProvider);
        expect(state.currentTitle, 'Refreshed Title');
        expect(state.messages.length, 2);
        expect(state.messages[1].text, 'Canonical Answer');
        expect(fakeRepository.getStatusCalls, 1);
        expect(fakeRepository.getMessagesCalls, 1);
      },
    );

    test(
      'syncCanonicalState discards update if conversation switched',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.setInitialMessages([
          GenericAiChatMessage(
            id: 'temp-1',
            text: 'Initial message',
            isUser: true,
            timestamp: DateTime.now(),
          ),
        ]);
        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(currentChatId: 'chat-old');

        fakeRepository.nextStatusResponse = const AiConversationDto(
          chatId: 'chat-old',
          title: 'Old Title',
        );
        fakeRepository.nextMessagePage = AiMessagePageResult(
          items: [
            AiMessageDto(
              messageId: 'm-old',
              role: 'assistant',
              content: 'Old Answer',
              createdAt: DateTime.now(),
            ),
          ],
        );

        final syncFuture = notifier.syncCanonicalState();
        // Simulate switching to a new chat before the network call completes
        notifier.startNewChat();

        await syncFuture;

        final state = container.read(genericAiChatProvider);
        expect(state.currentChatId, isNull);
        expect(state.messages, isEmpty);
      },
    );

    test('recovers turn with stopped generation status', () async {
      final notifier = container.read(genericAiChatProvider.notifier);
      notifier.useStreaming = false;

      fakeRepository.nextTurnResponse = AiChatTurnResponseDto(
        chatId: 'chat-stopped-1',
        title: 'Stopped Chat',
        answer: 'Partial answer',
        generation: AiGenerationDto(
          generationId: 'gen-stop-1',
          requestId: 'req-stop-1',
          userMessageId: 'usr-stop-1',
          status: 'stopped',
          createdAt: DateTime.now().toUtc(),
          finishedAt: DateTime.now(),
        ),
      );

      await notifier.sendMessage('Generate something');

      final state = container.read(genericAiChatProvider);
      expect(state.messages.length, 2);
      expect(state.messages.last.isStopped, isTrue);
      expect(state.messages.last.text, 'Partial answer');
      expect(state.isGenerating, isFalse);
    });

    test(
      'sendMessage sets hasAccessDenied when server returns 403 or student_restricted',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.useStreaming = false;

        fakeRepository.errorToThrow = const LearnLensException(
          message: 'Student restricted from using AI chat',
          statusCode: 403,
          code: 'student_restricted',
          type: ApiErrorType.forbidden,
        );

        await notifier.sendMessage('Generate answer');

        final state = container.read(genericAiChatProvider);
        expect(state.hasAccessDenied, isTrue);
        expect(state.isSending, isFalse);
        expect(state.isGenerating, isFalse);
      },
    );

    test(
      'syncCanonicalState re-synchronizes policy.canGenerate on resume',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(hasAccessDenied: true);

        // Policy updated in repository to allow generation
        fakeRepository.customPolicy = const AiChatPolicyDto(canGenerate: true);

        await notifier.syncCanonicalState();

        expect(container.read(genericAiChatProvider).hasAccessDenied, isFalse);
      },
    );

    test(
      'syncCanonicalState sets hasAccessDenied when getConversationStatus returns 403',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(currentChatId: 'chat-revoked-1', hasAccessDenied: false);

        fakeRepository.getStatusError = const LearnLensException(
          message: 'Access revoked',
          statusCode: 403,
          code: 'access_denied',
          type: ApiErrorType.forbidden,
        );

        await notifier.syncCanonicalState();

        final state = container.read(genericAiChatProvider);
        expect(state.hasAccessDenied, isTrue);
        expect(state.isSending, isFalse);
        expect(state.isGenerating, isFalse);
      },
    );

    test(
      'syncCanonicalState preserves uncommitted failed messages with hasSendError',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final failedUserMsg = GenericAiChatMessage(
          id: 'failed-local-1',
          text: 'Unsent user query',
          isUser: true,
          timestamp: DateTime.now(),
          hasSendError: true,
          requestId: 'req-uncommitted-1',
        );

        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(
              currentChatId: 'chat-preserve-1',
              messages: [failedUserMsg],
            );

        fakeRepository.nextStatusResponse = const AiConversationDto(
          chatId: 'chat-preserve-1',
          title: 'Preserved Chat',
        );
        fakeRepository.nextMessagePage = AiMessagePageResult(
          items: [
            AiMessageDto(
              messageId: 'm-server-1',
              role: 'assistant',
              content: 'Previous Answer',
              createdAt: DateTime.now(),
            ),
          ],
        );

        await notifier.syncCanonicalState();

        final messages = container.read(genericAiChatProvider).messages;
        expect(messages.length, 2);
        expect(messages.first.id, 'm-server-1');
        expect(messages.last.id, 'failed-local-1');
        expect(messages.last.hasSendError, isTrue);
        expect(messages.last.text, 'Unsent user query');
      },
    );

    test(
      'syncCanonicalState deduplicates failed message if server response already includes it by requestId',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        const sharedRequestId = 'req-dedup-1';

        final failedLocalMsg = GenericAiChatMessage(
          id: 'temp-local-1',
          text: 'Did it succeed?',
          isUser: true,
          timestamp: DateTime.now(),
          hasSendError: true,
          requestId: sharedRequestId,
        );

        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(
              currentChatId: 'chat-dedup-1',
              messages: [failedLocalMsg],
            );

        fakeRepository.nextStatusResponse = const AiConversationDto(
          chatId: 'chat-dedup-1',
          title: 'Dedup Chat',
        );
        fakeRepository.nextMessagePage = AiMessagePageResult(
          items: [
            AiMessageDto(
              messageId: 'm-server-confirmed',
              role: 'user',
              content: 'Did it succeed?',
              createdAt: DateTime.now(),
              generation: AiGenerationDto(
                generationId: 'gen-confirmed',
                requestId: sharedRequestId,
                userMessageId: 'm-server-confirmed',
                status: 'completed',
                createdAt: DateTime.now().toUtc(),
              ),
            ),
          ],
        );

        await notifier.syncCanonicalState();

        final messages = container.read(genericAiChatProvider).messages;
        expect(messages.length, 1);
        expect(messages.first.id, 'm-server-confirmed');
      },
    );

    test(
      'syncCanonicalState skips synchronization when state.isSending is true',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final optimisticMsg = GenericAiChatMessage(
          id: 'opt-sending-1',
          text: 'Sending query in progress',
          isUser: true,
          timestamp: DateTime.now(),
          isSending: true,
        );

        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(
              currentChatId: 'chat-sending-1',
              isSending: true,
              messages: [optimisticMsg],
            );

        final callsBefore = fakeRepository.getStatusCalls;

        await notifier.syncCanonicalState();

        expect(fakeRepository.getStatusCalls, callsBefore);
        final state = container.read(genericAiChatProvider);
        expect(state.messages.length, 1);
        expect(state.messages.first.text, 'Sending query in progress');
        expect(state.messages.first.isSending, isTrue);
      },
    );

    test(
      'syncCanonicalState coalesces concurrent calls and guards against duplicate in-flight requests',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(currentChatId: 'chat-inflight-1');

        fakeRepository.nextStatusResponse = const AiConversationDto(
          chatId: 'chat-inflight-1',
          title: 'In Flight Chat',
        );
        fakeRepository.nextMessagePage = const AiMessagePageResult(items: []);

        final callsBefore = fakeRepository.getStatusCalls;

        // Fire multiple concurrent sync calls (as triggered by rapid resumed events)
        await Future.wait([
          notifier.syncCanonicalState(),
          notifier.syncCanonicalState(),
          notifier.syncCanonicalState(),
        ]);

        // Only one network status call should have been made
        expect(fakeRepository.getStatusCalls, callsBefore + 1);
      },
    );

    test(
      'syncCanonicalState aborts and preserves optimistic sending messages if sendMessage starts during sync',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        notifier.useStreaming = false;
        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(currentChatId: 'chat-race-1');

        fakeRepository.nextStatusResponse = const AiConversationDto(
          chatId: 'chat-race-1',
          title: 'Race Chat',
        );
        fakeRepository.nextMessagePage = const AiMessagePageResult(items: []);

        // Start sync in flight
        final syncFuture = notifier.syncCanonicalState();

        // Send message while sync is in flight
        await notifier.sendMessage('Hello while syncing');

        await syncFuture;

        final state = container.read(genericAiChatProvider);
        expect(
          state.messages.any((m) => m.text == 'Hello while syncing'),
          isTrue,
        );
      },
    );

    test(
      'syncCanonicalState applies completed canonical state when resumed with isGenerating: true and no active stream',
      () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        container.read(genericAiChatProvider.notifier).state = container
            .read(genericAiChatProvider)
            .copyWith(
              currentChatId: 'chat-bg-gen',
              isGenerating: true,
              messages: [
                GenericAiChatMessage(
                  id: 'usr-1',
                  text: 'What is photosynthesis?',
                  isUser: true,
                  timestamp: DateTime.now(),
                ),
                GenericAiChatMessage(
                  id: 'stream_prov-1',
                  text: 'Photosynthesis is',
                  isUser: false,
                  timestamp: DateTime.now(),
                  isStreaming: true,
                ),
              ],
            );

        fakeRepository.nextStatusResponse = AiConversationDto(
          chatId: 'chat-bg-gen',
          title: 'Biology Chat',
          generation: AiGenerationDto(
            generationId: 'gen-done-1',
            requestId: 'req-bg-1',
            userMessageId: 'msg-usr-1',
            status: 'completed',
            createdAt: DateTime.now().toUtc(),
          ),
        );
        fakeRepository.nextMessagePage = AiMessagePageResult(
          items: [
            AiMessageDto(
              messageId: 'msg-usr-1',
              content: 'What is photosynthesis?',
              role: 'user',
              createdAt: DateTime.now(),
            ),
            AiMessageDto(
              messageId: 'msg-ast-1',
              content: 'Photosynthesis is the process used by plants.',
              role: 'assistant',
              createdAt: DateTime.now(),
            ),
          ],
        );

        await notifier.syncCanonicalState();

        final state = container.read(genericAiChatProvider);
        expect(state.isGenerating, isFalse);
        expect(state.isSending, isFalse);
        expect(state.messages.length, 2);
        expect(
          state.messages.last.text,
          'Photosynthesis is the process used by plants.',
        );
        expect(state.messages.last.isStreaming, isFalse);
        expect(state.currentTitle, 'Biology Chat');
      },
    );

    group('deleteConversation', () {
      test(
        'deleting an inactive conversation removes it from history and preserves active chat',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.nextConversationList = const AiConversationListDto(
            items: [
              AiConversationDto(chatId: 'chat-active', title: 'Active Chat'),
              AiConversationDto(chatId: 'chat-other', title: 'Other Chat'),
            ],
          );
          await notifier.loadConversations(refresh: true);
          await notifier.selectConversation('chat-active');

          expect(
            container.read(genericAiChatProvider).currentChatId,
            'chat-active',
          );
          expect(
            container.read(genericAiChatProvider).conversationHistory.length,
            2,
          );

          final success = await notifier.deleteConversation('chat-other');

          expect(success, isTrue);
          expect(fakeRepository.deleteConversationCalls, 1);
          expect(fakeRepository.lastDeletedChatId, 'chat-other');

          final state = container.read(genericAiChatProvider);
          expect(state.currentChatId, 'chat-active');
          expect(state.conversationHistory.length, 1);
          expect(state.conversationHistory.first.chatId, 'chat-active');
        },
      );

      test(
        'deleting the active conversation removes it from history and resets to new chat',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.nextConversationList = const AiConversationListDto(
            items: [
              AiConversationDto(chatId: 'chat-active', title: 'Active Chat'),
              AiConversationDto(chatId: 'chat-other', title: 'Other Chat'),
            ],
          );
          await notifier.loadConversations(refresh: true);
          await notifier.selectConversation('chat-active');

          expect(
            container.read(genericAiChatProvider).currentChatId,
            'chat-active',
          );

          final success = await notifier.deleteConversation('chat-active');

          expect(success, isTrue);
          expect(fakeRepository.deleteConversationCalls, 1);
          expect(fakeRepository.lastDeletedChatId, 'chat-active');

          final state = container.read(genericAiChatProvider);
          expect(state.currentChatId, isNull);
          expect(state.currentTitle, isEmpty);
          expect(state.messages, isEmpty);
          expect(state.conversationHistory.length, 1);
          expect(state.conversationHistory.first.chatId, 'chat-other');
        },
      );

      test(
        'deleting active conversation while generation is in progress returns false without calling repository',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.selectConversation('chat-active');
          fakeRepository.turnCompleter = Completer<AiChatTurnResponseDto>();
          notifier.sendMessage('Hello generating turn');

          expect(container.read(genericAiChatProvider).isGenerating, isTrue);

          final success = await notifier.deleteConversation('chat-active');

          expect(success, isFalse);
          expect(fakeRepository.deleteConversationCalls, 0);
        },
      );

      test(
        'returns false when repository throws error and retains conversation in history',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.nextConversationList = const AiConversationListDto(
            items: [AiConversationDto(chatId: 'chat-err', title: 'Error Chat')],
          );
          await notifier.loadConversations(refresh: true);
          fakeRepository.deleteConversationError = Exception('Network error');

          final success = await notifier.deleteConversation('chat-err');

          expect(success, isFalse);
          expect(fakeRepository.deleteConversationCalls, 1);
          expect(
            container.read(genericAiChatProvider).conversationHistory.length,
            1,
          );
          expect(
            container.read(genericAiChatProvider).isDeletingConversation,
            isFalse,
          );
        },
      );

      test(
        'returns false and does not call repository when already deleting',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          final completer = Completer<void>();
          fakeRepository.deleteConversationCompleter = completer;

          // Start first delete operation
          final firstDelete = notifier.deleteConversation('chat-1');
          expect(
            container.read(genericAiChatProvider).isDeletingConversation,
            isTrue,
          );

          // Attempt second delete while first is in-flight
          final secondDelete = await notifier.deleteConversation('chat-2');
          expect(secondDelete, isFalse);
          expect(fakeRepository.deleteConversationCalls, 1);

          completer.complete();
          final firstSuccess = await firstDelete;
          expect(firstSuccess, isTrue);
          expect(
            container.read(genericAiChatProvider).isDeletingConversation,
            isFalse,
          );
        },
      );

      test(
        'hasActiveGeneration returns true only for currentChatId when generating or sending',
        () {
          const state1 = GenericAiChatState(
            currentChatId: 'chat-1',
            isGenerating: true,
          );
          expect(state1.hasActiveGeneration('chat-1'), isTrue);
          expect(state1.hasActiveGeneration('chat-2'), isFalse);

          const state2 = GenericAiChatState(
            currentChatId: 'chat-1',
            isSending: true,
          );
          expect(state2.hasActiveGeneration('chat-1'), isTrue);

          const state3 = GenericAiChatState(
            currentChatId: 'chat-1',
            isGenerating: false,
            isSending: false,
          );
          expect(state3.hasActiveGeneration('chat-1'), isFalse);
        },
      );

      test(
        'retryLastSend and retryGeneration are no-ops when isDeletingConversation is true',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          final failedUserMsg = GenericAiChatMessage(
            id: 'msg-fail',
            text: 'Retry question',
            isUser: true,
            timestamp: DateTime.now(),
            hasSendError: true,
            requestId: 'req-1',
          );
          final failedGenMsg = GenericAiChatMessage(
            id: 'msg-gen-fail',
            text: '',
            isUser: false,
            timestamp: DateTime.now(),
            hasGenerationError: true,
          );

          notifier.setInitialMessages([failedUserMsg, failedGenMsg]);
          final completer = Completer<void>();
          fakeRepository.deleteConversationCompleter = completer;

          // Put state into isDeletingConversation
          final deleteFuture = notifier.deleteConversation('chat-1');
          expect(
            container.read(genericAiChatProvider).isDeletingConversation,
            isTrue,
          );

          // Attempt retryLastSend while deleting
          await notifier.retryLastSend(messageId: 'msg-fail');
          // Messages must remain unmutated
          expect(container.read(genericAiChatProvider).messages.length, 2);

          // Attempt retryGeneration while deleting
          await notifier.retryGeneration();
          // Messages must still remain unmutated
          expect(container.read(genericAiChatProvider).messages.length, 2);

          completer.complete();
          await deleteFuture;
        },
      );
    });

    group('renameConversation', () {
      test(
        'renaming an inactive conversation updates title in history and preserves active chat',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.nextConversationList = const AiConversationListDto(
            items: [
              AiConversationDto(chatId: 'chat-active', title: 'Active Chat'),
              AiConversationDto(chatId: 'chat-other', title: 'Other Chat'),
            ],
          );
          await notifier.loadConversations(refresh: true);
          await notifier.selectConversation('chat-active');

          expect(
            container.read(genericAiChatProvider).currentChatId,
            'chat-active',
          );
          expect(
            container.read(genericAiChatProvider).currentTitle,
            'Active Chat',
          );

          final success = await notifier.renameConversation(
            'chat-other',
            'Renamed Other Chat',
          );

          expect(success, isTrue);
          expect(fakeRepository.renameConversationCalls, 1);
          expect(fakeRepository.lastRenamedChatId, 'chat-other');
          expect(fakeRepository.lastRenamedTitle, 'Renamed Other Chat');

          final state = container.read(genericAiChatProvider);
          expect(state.currentTitle, 'Active Chat');
          final renamedItem = state.conversationHistory.firstWhere(
            (c) => c.chatId == 'chat-other',
          );
          expect(renamedItem.title, 'Renamed Other Chat');
        },
      );

      test(
        'renaming the active conversation updates both history title and currentTitle',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.nextConversationList = const AiConversationListDto(
            items: [
              AiConversationDto(chatId: 'chat-active', title: 'Original Title'),
            ],
          );
          await notifier.loadConversations(refresh: true);
          await notifier.selectConversation('chat-active');

          final success = await notifier.renameConversation(
            'chat-active',
            'Brand New Title',
          );

          expect(success, isTrue);
          expect(fakeRepository.renameConversationCalls, 1);

          final state = container.read(genericAiChatProvider);
          expect(state.currentTitle, 'Brand New Title');
          expect(state.conversationHistory.first.title, 'Brand New Title');
        },
      );

      test(
        'returns true and does not call repository when new title is unchanged',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.nextConversationList = const AiConversationListDto(
            items: [
              AiConversationDto(chatId: 'chat-same', title: 'Unchanged Title'),
            ],
          );
          await notifier.loadConversations(refresh: true);

          final success = await notifier.renameConversation(
            'chat-same',
            'Unchanged Title',
          );

          expect(success, isTrue);
          expect(fakeRepository.renameConversationCalls, 0);
        },
      );

      test(
        'returns false and does not call repository when new title is empty or exceeds 80 characters',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.nextConversationList = const AiConversationListDto(
            items: [AiConversationDto(chatId: 'chat-1', title: 'Title 1')],
          );
          await notifier.loadConversations(refresh: true);

          // Empty / whitespace
          final emptySuccess = await notifier.renameConversation(
            'chat-1',
            '   ',
          );
          expect(emptySuccess, isFalse);
          expect(fakeRepository.renameConversationCalls, 0);

          // Exceeds 80 chars
          final tooLong = 'A' * 81;
          final longSuccess = await notifier.renameConversation(
            'chat-1',
            tooLong,
          );
          expect(longSuccess, isFalse);
          expect(fakeRepository.renameConversationCalls, 0);
        },
      );

      test(
        'returns false and preserves state when repository throws an error',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.nextConversationList = const AiConversationListDto(
            items: [
              AiConversationDto(chatId: 'chat-err', title: 'Before Title'),
            ],
          );
          await notifier.loadConversations(refresh: true);
          await notifier.selectConversation('chat-err');

          fakeRepository.renameConversationError = Exception('Network error');

          final success = await notifier.renameConversation(
            'chat-err',
            'Failed Rename',
          );

          expect(success, isFalse);
          expect(fakeRepository.renameConversationCalls, 1);

          final state = container.read(genericAiChatProvider);
          expect(state.currentTitle, 'Before Title');
          expect(state.conversationHistory.first.title, 'Before Title');
          expect(state.isRenamingConversation, isFalse);
        },
      );
    });

    group('GenericAiChatNotifier - Attachments', () {
      setUp(() {
        fakeRepository.streamFactory = null;
      });

      test('stageAttachment stages image and completes upload', () async {
        final notifier = container.read(genericAiChatProvider.notifier);
        final bytes = Uint8List.fromList([1, 2, 3, 4]);

        await notifier.stageAttachment(
          bytes: bytes,
          fileName: 'diagram.png',
          mimeType: 'image/png',
        );

        final state = container.read(genericAiChatProvider);
        expect(state.stagedAttachments.length, 1);
        final staged = state.stagedAttachments.first;
        expect(staged.isUploading, isFalse);
        expect(staged.hasError, isFalse);
        expect(staged.attachmentId, 'att-0');
        expect(fakeRepository.uploadAttachmentsCalls, 1);
      });

      test(
        'removeAttachment removes staged item and calls repository deletion',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'question.jpg',
          );

          final staged = container
              .read(genericAiChatProvider)
              .stagedAttachments
              .first;
          expect(staged.attachmentId, isNotNull);

          await notifier.removeAttachment(staged.localId);

          expect(
            container.read(genericAiChatProvider).stagedAttachments,
            isEmpty,
          );
          expect(fakeRepository.deleteAttachmentCalls, 1);
          expect(fakeRepository.lastDeletedAttachmentId, staged.attachmentId);
        },
      );

      test(
        'removeAttachment logs and still removes staged item when deleteAttachment fails',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'question.jpg',
          );

          final staged = container
              .read(genericAiChatProvider)
              .stagedAttachments
              .first;
          expect(staged.attachmentId, isNotNull);

          fakeRepository.deleteAttachmentShouldThrow = true;

          // Should not throw to caller
          await notifier.removeAttachment(staged.localId);

          expect(
            container.read(genericAiChatProvider).stagedAttachments,
            isEmpty,
          );
          expect(fakeRepository.deleteAttachmentCalls, 1);
        },
      );

      test(
        'retryAttachment re-attempts upload and updates attachment state upon success',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.uploadAttachmentsError = Exception('Network dropped');

          await notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'retry_test.png',
          );

          var staged = container
              .read(genericAiChatProvider)
              .stagedAttachments
              .first;
          expect(staged.hasError, isTrue);

          fakeRepository.uploadAttachmentsError = null;
          await notifier.retryAttachment(staged.localId);

          staged = container
              .read(genericAiChatProvider)
              .stagedAttachments
              .first;
          expect(staged.hasError, isFalse);
          expect(staged.isUploading, isFalse);
          expect(staged.attachmentId, isNotNull);
        },
      );

      test(
        'retryAttachment ignores concurrent call when already uploading',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          final completer = Completer<AiAttachmentUploadResponseDto>();
          fakeRepository.uploadAttachmentsCompleter = completer;

          final stageFuture = notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'concurrent.png',
          );
          final localId = container
              .read(genericAiChatProvider)
              .stagedAttachments
              .first
              .localId;

          // Calling retry while still uploading should return early
          await notifier.retryAttachment(localId);
          expect(fakeRepository.uploadAttachmentsCalls, 1);

          completer.complete(
            const AiAttachmentUploadResponseDto(
              items: [
                AiAttachmentDto(
                  attachmentId: 'att-1',
                  url: 'https://cdn/1.png',
                ),
              ],
            ),
          );
          await stageFuture;
        },
      );

      test(
        'retryLastSend preserves attachments and permits image-only message retry',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'img_only.png',
          );

          // Simulate failed send
          fakeRepository.errorToThrow = const LearnLensException(
            message: 'Network offline',
            code: 'network_error',
          );

          await notifier.sendMessage('');
          var state = container.read(genericAiChatProvider);
          expect(state.messages.length, 1);
          final failedMsg = state.messages.first;
          expect(failedMsg.hasSendError, isTrue);
          expect(failedMsg.attachments.length, 1);

          // Fix network and retry
          fakeRepository.errorToThrow = null;
          await notifier.retryLastSend(messageId: failedMsg.id);

          state = container.read(genericAiChatProvider);
          expect(state.messages.any((m) => m.hasSendError), isFalse);
          expect(state.messages.first.attachments.length, 1);
          expect(
            state.messages.first.attachments.first.attachmentId,
            isNotEmpty,
          );
        },
      );

      test(
        'sendMessage passes attachmentIds and clears staged attachments',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'problem.png',
          );

          await notifier.sendMessage('Solve this equation');

          expect(fakeRepository.lastAttachmentIds, ['att-0']);
          final state = container.read(genericAiChatProvider);
          expect(state.stagedAttachments, isEmpty);
          expect(state.messages.first.attachments, hasLength(1));
          expect(state.messages.first.attachments.first.attachmentId, 'att-0');
        },
      );

      test(
        'stageAttachment captures upload failure as errorCode without hardcoded string',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.uploadAttachmentsError = const LearnLensException(
            code: 'payload_too_large',
            message: 'File size exceeds limit',
          );

          await notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'large.png',
          );

          final state = container.read(genericAiChatProvider);
          expect(state.stagedAttachments.length, 1);
          final staged = state.stagedAttachments.first;
          expect(staged.isUploading, isFalse);
          expect(staged.hasError, isTrue);
          expect(staged.errorCode, 'payload_too_large');
          expect(staged.errorMessage, 'File size exceeds limit');
        },
      );

      test(
        'stageAttachment falls back to upload_failed code for non-LearnLens errors',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          fakeRepository.uploadAttachmentsError = Exception(
            'Socket connection reset',
          );

          await notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'test.png',
          );

          final state = container.read(genericAiChatProvider);
          final staged = state.stagedAttachments.first;
          expect(staged.hasError, isTrue);
          expect(staged.errorCode, 'upload_failed');
          expect(staged.errorMessage, isNull);
        },
      );

      test(
        'sendMessage does not send while an attachment is uploading',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          final uploading = StagedAttachment(
            localId: 'local-uploading',
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'uploading.png',
            isUploading: true,
          );
          notifier.state = notifier.state.copyWith(
            stagedAttachments: [uploading],
          );

          await notifier.sendMessage('Hello world');

          expect(fakeRepository.startConversationCalls, 0);
          expect(fakeRepository.sendFollowUpCalls, 0);
          expect(container.read(genericAiChatProvider).messages, isEmpty);
        },
      );

      test(
        'sendMessage does not send while an attachment has an error',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          final errored = StagedAttachment(
            localId: 'local-err',
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'err.png',
            isUploading: false,
            hasError: true,
          );
          notifier.state = notifier.state.copyWith(
            stagedAttachments: [errored],
          );

          await notifier.sendMessage('Hello world');

          expect(fakeRepository.startConversationCalls, 0);
          expect(fakeRepository.sendFollowUpCalls, 0);
          expect(container.read(genericAiChatProvider).messages, isEmpty);
        },
      );

      test(
        'stageAttachment ignores staging when policy imageAttachmentsEnabled is false',
        () async {
          fakeRepository.customPolicy = const AiChatPolicyDto(
            imageAttachmentsEnabled: false,
          );
          final notifier = container.read(genericAiChatProvider.notifier);

          await notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'test.png',
          );

          expect(fakeRepository.uploadAttachmentsCalls, 0);
          expect(
            container.read(genericAiChatProvider).stagedAttachments,
            isEmpty,
          );
        },
      );

      test(
        'clearing staged attachments while upload is in-flight deletes orphaned asset on completion',
        () async {
          final completer = Completer<AiAttachmentUploadResponseDto>();
          fakeRepository.uploadAttachmentsCompleter = completer;

          final notifier = container.read(genericAiChatProvider.notifier);
          final uploadFuture = notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'test.png',
          );

          expect(
            container.read(genericAiChatProvider).stagedAttachments,
            hasLength(1),
          );

          notifier.clearStagedAttachments();
          expect(
            container.read(genericAiChatProvider).stagedAttachments,
            isEmpty,
          );
          expect(fakeRepository.deleteAttachmentCalls, 0);

          completer.complete(
            const AiAttachmentUploadResponseDto(
              items: [
                AiAttachmentDto(
                  attachmentId: 'orphan-123',
                  url: 'https://cdn.example.com/orphan-123.png',
                ),
              ],
            ),
          );

          await uploadFuture;

          expect(fakeRepository.deleteAttachmentCalls, 1);
          expect(fakeRepository.lastDeletedAttachmentId, 'orphan-123');
          expect(
            container.read(genericAiChatProvider).stagedAttachments,
            isEmpty,
          );
        },
      );

      test(
        'removing attachment while upload is in-flight deletes orphaned asset on completion',
        () async {
          final completer = Completer<AiAttachmentUploadResponseDto>();
          fakeRepository.uploadAttachmentsCompleter = completer;

          final notifier = container.read(genericAiChatProvider.notifier);
          final uploadFuture = notifier.stageAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'test.png',
          );

          final localId = container
              .read(genericAiChatProvider)
              .stagedAttachments
              .first
              .localId;

          await notifier.removeAttachment(localId);
          expect(
            container.read(genericAiChatProvider).stagedAttachments,
            isEmpty,
          );
          expect(fakeRepository.deleteAttachmentCalls, 0);

          completer.complete(
            const AiAttachmentUploadResponseDto(
              items: [
                AiAttachmentDto(
                  attachmentId: 'orphan-456',
                  url: 'https://cdn.example.com/orphan-456.png',
                ),
              ],
            ),
          );

          await uploadFuture;

          expect(fakeRepository.deleteAttachmentCalls, 1);
          expect(fakeRepository.lastDeletedAttachmentId, 'orphan-456');
          expect(
            container.read(genericAiChatProvider).stagedAttachments,
            isEmpty,
          );
        },
      );

      test(
        'stageAttachment sends MultipartFile with explicit DioMediaType contentType',
        () async {
          final notifier = container.read(genericAiChatProvider.notifier);
          final bytes = Uint8List.fromList([1, 2, 3, 4]);

          await notifier.stageAttachment(
            bytes: bytes,
            fileName: 'diagram.png',
            mimeType: 'image/png',
          );

          expect(fakeRepository.lastUploadedContentType?.mimeType, 'image/png');
        },
      );
    });

    group('usage limits and conversation message cap', () {
      setUp(() {
        fakeRepository.streamFactory = null;
      });

      test(
        'unlimited (null) maxMessagesPerConversation allows sending without client-side cap',
        () async {
          fakeRepository.customPolicy = const AiChatPolicyDto(
            maxMessagesPerConversation: null,
          );
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.initialize();

          expect(
            container.read(genericAiChatProvider).maxMessagesPerConversation,
            isNull,
          );
          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isFalse,
          );

          await notifier.sendMessage('First');
          await notifier.sendMessage('Second');

          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isFalse,
          );
          expect(fakeRepository.streamConversationCalls, 1);
          expect(fakeRepository.streamFollowUpCalls, 1);
        },
      );

      test(
        'proactively enforces maxMessagesPerConversation and resets on startNewChat / selectConversation',
        () async {
          fakeRepository.customPolicy = const AiChatPolicyDto(
            maxMessagesPerConversation: 2,
          );
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.initialize();

          await notifier.sendMessage('First');
          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isFalse,
          );

          await notifier.sendMessage('Second');
          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isTrue,
          );

          // Third send must be blocked
          await notifier.sendMessage('Third');
          expect(fakeRepository.streamFollowUpCalls, 1);

          // Switching to another conversation clears/re-evaluates limit
          fakeRepository.nextMessagePage = AiMessagePageResult(
            items: [
              AiMessageDto(
                messageId: 'm1',
                role: 'user',
                content: 'Hello',
                createdAt: DateTime.now().toUtc(),
              ),
            ],
          );
          await notifier.selectConversation('chat-other');
          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isFalse,
          );

          // Reaching limit again, then starting new chat clears it
          await notifier.sendMessage('Another');
          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isTrue,
          );
          notifier.startNewChat();
          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isFalse,
          );
        },
      );

      test(
        'conversation_message_limit quota error sets hasConversationLimitError and blocks further sends until new chat',
        () async {
          fakeRepository.customPolicy = const AiChatPolicyDto(
            maxMessagesPerConversation: null,
          );
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.initialize();

          fakeRepository.errorToThrow = const LearnLensException(
            message: 'Conversation message limit reached.',
            code: 'conversation_message_limit',
            statusCode: 429,
          );

          await notifier.sendMessage('Blocked message');

          final state = container.read(genericAiChatProvider);
          expect(state.hasActiveRateLimit, isFalse);
          expect(state.hasConversationLimitError, isTrue);
          expect(state.isConversationLimitReached, isTrue);
          expect(state.quotaError, 'Conversation message limit reached.');

          // Retry must be blocked
          await notifier.retryLastSend();
          expect(fakeRepository.streamConversationCalls, 1);

          // Starting new chat clears the error state
          notifier.startNewChat();
          final resetState = container.read(genericAiChatProvider);
          expect(resetState.hasConversationLimitError, isFalse);
          expect(resetState.isConversationLimitReached, isFalse);
          expect(resetState.quotaError, isNull);
        },
      );

      test(
        'non-conversation quota error without retryAt does not set hasConversationLimitError',
        () async {
          fakeRepository.customPolicy = const AiChatPolicyDto(
            maxMessagesPerConversation: null,
          );
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.initialize();

          fakeRepository.errorToThrow = const LearnLensException(
            message: 'Hourly limit reached.',
            code: 'hourly_message_limit',
            statusCode: 429,
          );

          await notifier.sendMessage('Blocked message');

          final state = container.read(genericAiChatProvider);
          expect(state.hasConversationLimitError, isFalse);
          expect(state.isConversationLimitReached, isFalse);
          expect(state.quotaError, 'Hourly limit reached.');
        },
      );

      test(
        'retryGeneration succeeds on the final allowed message when assistant generation fails',
        () async {
          fakeRepository.customPolicy = const AiChatPolicyDto(
            maxMessagesPerConversation: 1,
          );
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.initialize();

          notifier.setInitialMessages([
            GenericAiChatMessage(
              id: 'usr-1',
              text: 'Final question',
              isUser: true,
              timestamp: DateTime.now(),
              requestId: 'req-final',
            ),
            GenericAiChatMessage(
              id: 'ast-fail',
              text: '',
              isUser: false,
              timestamp: DateTime.now(),
              hasGenerationError: true,
            ),
          ]);

          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isTrue,
          );

          await notifier.retryGeneration();

          final state = container.read(genericAiChatProvider);
          expect(fakeRepository.streamConversationCalls, 1);
          expect(state.messages.last.isUser, isFalse);
          expect(state.messages.last.hasGenerationError, isFalse);
          expect(state.messages.last.text, 'Answer to Final question');
        },
      );

      test(
        'syncCanonicalState resets maxMessagesPerConversation to null when policy changes from limited to unlimited mid-session',
        () async {
          fakeRepository.customPolicy = const AiChatPolicyDto(
            maxMessagesPerConversation: 1,
          );
          final notifier = container.read(genericAiChatProvider.notifier);
          await notifier.initialize();

          await notifier.sendMessage('First');
          expect(
            container.read(genericAiChatProvider).maxMessagesPerConversation,
            1,
          );
          expect(
            container.read(genericAiChatProvider).isConversationLimitReached,
            isTrue,
          );

          // Policy updated to unlimited (null) mid-session
          fakeRepository.customPolicy = const AiChatPolicyDto(
            maxMessagesPerConversation: null,
          );
          await notifier.syncCanonicalState();

          final updated = container.read(genericAiChatProvider);
          expect(updated.maxMessagesPerConversation, isNull);
          expect(updated.isConversationLimitReached, isFalse);
        },
      );
    });
  });
}
