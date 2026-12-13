import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:image_picker/image_picker.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import '../widgets/forum_composer.dart';
import '../widgets/doubt_context_badge.dart';
import '../widgets/hierarchical_topic_picker.dart';

final imagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());
final imageCropperProvider = Provider<AppImageCropper>(
  (ref) => AppImageCropper(),
);

class AskDoubtFormScreen extends ConsumerStatefulWidget {
  final int? chapterContentId;
  final String? lessonTitle;
  final LessonType? lessonType;
  final List<String> breadcrumbs;

  final int? questionId;
  final String? questionHtml;
  final bool isAskAi;

  const AskDoubtFormScreen({
    super.key,
    this.chapterContentId,
    this.lessonTitle,
    this.lessonType,
    this.breadcrumbs = const [],
    this.questionId,
    this.questionHtml,
    this.isAskAi = false,
  }) : assert(
         (chapterContentId == null && lessonTitle == null) ||
             questionId == null,
         'Cannot provide both lesson context and questionId',
       );

  @override
  ConsumerState<AskDoubtFormScreen> createState() => _AskDoubtFormScreenState();
}

class _AskDoubtFormScreenState extends ConsumerState<AskDoubtFormScreen> {
  final TextEditingController _titleController = TextEditingController();
  late final quill.QuillController _quillController;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final List<String> _attachments = [];

  int? _finalizedTopicId;

  Future<void> _pickImages() async {
    if (_attachments.length >= 3 || _isProcessingImage) return;

    setState(() => _isProcessingImage = true);
    try {
      final picker = ref.read(imagePickerProvider);
      final cropper = ref.read(imageCropperProvider);

      final images = await picker.pickMultiImage();
      if (images.isNotEmpty && mounted) {
        final remaining = 3 - _attachments.length;
        final selectedImages = images.take(remaining).toList();

        for (final img in selectedImages) {
          if (!mounted || _attachments.length >= 3) break;
          final croppedPath = await cropper.crop(context, imagePath: img.path);
          if (croppedPath == null) break;
          if (mounted) {
            setState(() {
              _attachments.add(croppedPath);
              _descriptionError = null;
            });
          }
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessingImage = false);
      }
    }
  }

  Future<void> _pickFromCamera() async {
    if (_attachments.length >= 3 || _isProcessingImage) return;

    setState(() => _isProcessingImage = true);
    try {
      final picker = ref.read(imagePickerProvider);
      final cropper = ref.read(imageCropperProvider);

      final image = await picker.pickImage(source: ImageSource.camera);
      if (image != null && mounted) {
        final croppedPath = await cropper.crop(context, imagePath: image.path);
        if (croppedPath != null && mounted) {
          setState(() {
            _attachments.add(croppedPath);
            _descriptionError = null;
          });
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessingImage = false);
      }
    }
  }

  void _removeAttachment(int index) {
    setState(() => _attachments.removeAt(index));
  }

  bool _isTopicFinalized = false;
  bool _isSubmitSheetOpen = false;
  bool _isSubmitting = false;
  bool _isProcessingImage = false;
  String? _titleError;
  String? _descriptionError;
  String? _topicError;

  Future<
    ({
      String lessonTitle,
      String chapterTitle,
      String courseTitle,
      String? image,
    })?
  >?
  _lessonDetailsFuture;

  @override
  void initState() {
    super.initState();
    _quillController = quill.QuillController.basic();
    _titleController.addListener(_onTitleChanged);
    _quillController.addListener(_onDescriptionChanged);

    if (widget.chapterContentId != null) {
      _lessonDetailsFuture = ref
          .read(courseRepositoryProvider.future)
          .then(
            (repo) =>
                repo.getLessonDetails(widget.chapterContentId!.toString()),
          );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quillController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(color: design.colors.card),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AppHeader(
                    title: l10n.doubtsHeaderAskDoubt,
                    leading: AppBackButton(onTap: () => context.pop()),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.all(design.spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.chapterContentId != null ||
                              widget.questionId != null ||
                              (widget.isAskAi && AppConfig.enableAiDoubt)) ...[
                            _contextLinkBadge(design, l10n),
                            const SizedBox(height: 16),
                          ],
                          _sectionLabel(l10n.doubtsFormTitleLabel),
                          const SizedBox(height: 8),
                          AppTextField(
                            label: '',
                            hintText: l10n.doubtsFormTitleHint,
                            controller: _titleController,
                            textStyle: design.typography.bodySmall,
                            errorText: _titleError,
                          ),
                          const SizedBox(height: 24),
                          _sectionLabel(l10n.doubtsFormDescriptionLabel),
                          const SizedBox(height: 8),
                          ForumEditorToolbar(
                            controller: _quillController,
                            onImagePick: _pickImages,
                            onCameraPick: _pickFromCamera,
                            isImageLimitReached: _attachments.length >= 3,
                          ),
                          const SizedBox(height: 4),
                          ForumEditorField(
                            controller: _quillController,
                            scrollController: _scrollController,
                            focusNode: _focusNode,
                            placeholder: l10n.doubtsFormDescriptionLabel,
                            minHeight: 160,
                            maxHeight: 240,
                            errorText: _descriptionError,
                          ),
                          if (_attachments.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            ForumAttachmentPreview(
                              imageUrls: _attachments,
                              onRemove: _removeAttachment,
                            ),
                          ],
                          const SizedBox(height: 24),
                          _sectionLabel(l10n.doubtsFormCategoryLabel),
                          const SizedBox(height: 8),
                          HierarchicalTopicPicker(
                            onTopicFinalized:
                                (topicId, {required isFinalized}) {
                                  setState(() {
                                    _finalizedTopicId = topicId;
                                    _isTopicFinalized = isFinalized;
                                    if (isFinalized) {
                                      _topicError = null;
                                    }
                                  });
                                },
                          ),
                          if (_topicError != null) ...[
                            SizedBox(height: design.spacing.sm),
                            Semantics(
                              liveRegion: true,
                              child: AppText.labelSmall(
                                _topicError!,
                                color: design.colors.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                  _actionBar(design, l10n),
                ],
              ),
            ),
          ),
        ),
        AppBottomSheet(
          isOpen: _isSubmitSheetOpen,
          onClose: () => setState(() => _isSubmitSheetOpen = false),
          child: _SubmitOptionsSheet(
            design: design,
            l10n: l10n,
            onOptionSelected: (queryType) {
              setState(() => _isSubmitSheetOpen = false);
              _submitDoubt(queryType);
            },
          ),
        ),
        if (_isSubmitting || _isProcessingImage)
          Positioned.fill(
            child: Container(
              color: design.colors.card.withValues(alpha: 0.7),
              child: const Center(child: AppLoadingIndicator()),
            ),
          ),
      ],
    );
  }

  // --- UI Components ---

  Widget _sectionLabel(String label) => AppText.labelBold(label);

  Widget _contextLinkBadge(DesignConfig design, AppLocalizations l10n) {
    final isQuestion = widget.questionId != null;
    final icon = (widget.isAskAi && AppConfig.enableAiDoubt)
        ? LucideIcons.sparkles
        : (isQuestion
              ? LucideIcons.helpCircle
              : widget.lessonType?.icon ?? LucideIcons.bookOpen);

    if (widget.chapterContentId != null && _lessonDetailsFuture != null) {
      return FutureBuilder<
        ({
          String lessonTitle,
          String chapterTitle,
          String courseTitle,
          String? image,
        })?
      >(
        future: _lessonDetailsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return DoubtContextBadge(
              icon: icon,
              text: widget.lessonTitle ?? l10n.lessonDetails,
              breadcrumbs: widget.breadcrumbs,
            );
          }

          final data = snapshot.data;

          return DoubtContextBadge(
            icon: icon,
            text: data?.lessonTitle ?? widget.lessonTitle ?? l10n.lessonDetails,
            breadcrumbs: [
              if (data?.courseTitle != null) data!.courseTitle,
              if (data?.chapterTitle != null) data!.chapterTitle,
            ],
          );
        },
      );
    }

    final titleText = widget.isAskAi
        ? l10n.aiSupportAskingAi
        : (isQuestion
              ? widget.questionHtml ??
                    l10n.questionIdArgs(widget.questionId.toString())
              : widget.lessonTitle ?? l10n.lessonDetails);

    return DoubtContextBadge(
      icon: icon,
      text: titleText,
      breadcrumbs: widget.breadcrumbs,
    );
  }

  Widget _actionBar(DesignConfig design, AppLocalizations l10n) {
    final isBusy = _isSubmitting || _isProcessingImage;

    return AppBottomSurface.footer(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          design.spacing.md,
          8,
          design.spacing.md,
          0,
        ),
        child: Row(
          children: [
            Expanded(
              child: AppButton.secondary(
                label: l10n.forumButtonCancel,
                fullWidth: true,
                onPressed: () => Navigator.pop(context),
                backgroundColor: design.colors.surfaceVariant,
                foregroundColor: design.colors.textPrimary,
                borderColor: const Color(0x00000000),
                height: 52,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppButton.primary(
                label: l10n.doubtsFormNextAction,
                trailing: Icon(
                  LucideIcons.arrowRight,
                  size: 18,
                  color: design.colors.textInverse,
                ),
                fullWidth: true,
                onPressed: isBusy ? null : () => _handleNextPressed(l10n),
                height: 52,
                backgroundColor: design.colors.accent2,
                foregroundColor: design.colors.textInverse,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Logic ---

  bool get _hasDescriptionContent =>
      _quillController.document.toPlainText().trim().isNotEmpty ||
      _attachments.isNotEmpty;

  void _onTitleChanged() {
    if (_titleError != null && _titleController.text.trim().isNotEmpty) {
      setState(() => _titleError = null);
    }
  }

  void _onDescriptionChanged() {
    if (_descriptionError != null && _hasDescriptionContent) {
      setState(() => _descriptionError = null);
    }
  }

  void _handleNextPressed(AppLocalizations l10n) {
    if (!_validateForm(l10n)) return;

    if (!AppConfig.enableAiDoubt) {
      _submitDoubt(DoubtQueryType.mentor);
    } else if (widget.isAskAi) {
      _submitDoubt(DoubtQueryType.ai);
    } else {
      setState(() => _isSubmitSheetOpen = true);
    }
  }

  bool _validateForm(AppLocalizations l10n) {
    final titleError = _titleController.text.trim().isEmpty
        ? l10n.doubtsFormTitleError
        : null;
    final descriptionError = !_hasDescriptionContent
        ? l10n.doubtsFormDescriptionError
        : null;
    final topicError = !_isTopicFinalized ? l10n.doubtsFormCategoryError : null;

    if (titleError != null || descriptionError != null || topicError != null) {
      setState(() {
        _titleError = titleError;
        _descriptionError = descriptionError;
        _topicError = topicError;
      });
      return false;
    }

    return true;
  }

  Future<void> _submitDoubt(DoubtQueryType queryType) async {
    final title = _titleController.text.trim();
    final contentText = _quillController.document.toPlainText().trim();
    if (title.isEmpty ||
        (contentText.isEmpty && _attachments.isEmpty) ||
        !_isTopicFinalized) {
      return;
    }

    setState(() => _isSubmitting = true);

    // Capture values needed for background task
    final descriptionHtml = const QuillEditorService().toHtml(
      _quillController.document,
    );
    final topicId = _finalizedTopicId;
    final chapterContentId = widget.chapterContentId;
    final questionId = widget.questionId;

    try {
      final repo = await ref.read(doubtRepositoryProvider.future);
      String finalHtml = descriptionHtml;

      if (_attachments.isNotEmpty) {
        final uploadFutures = _attachments.map(
          (path) => repo.uploadDoubtImage(path),
        );
        final urls = await Future.wait(uploadFutures);
        for (final url in urls) {
          finalHtml += '<br><img src="$url" />';
        }
      }

      final newDoubtId = await repo.createDoubt(
        title: title,
        description: finalHtml,
        topicId: topicId,
        chapterContentId: chapterContentId,
        questionId: questionId,
        queryType: queryType,
      );

      if (mounted) {
        AppToast.show(
          context,
          message: L10n.of(context).doubtsSubmitSuccessMessage,
        );
        Navigator.pop(context);
        context.push('/home/discussions/doubts/$newDoubtId');
      }
    } catch (e, stack) {
      ref.read(sentryServiceProvider).captureException(e, stackTrace: stack);
      if (mounted) {
        AppToast.show(
          context,
          message: L10n.of(context).doubtsSubmitErrorMessage,
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _SubmitOptionsSheet extends StatelessWidget {
  final DesignConfig design;
  final AppLocalizations l10n;
  final void Function(DoubtQueryType) onOptionSelected;

  const _SubmitOptionsSheet({
    required this.design,
    required this.l10n,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: design.spacing.sm),
      child: AppBottomSurface.floating(
        child: Container(
          padding: EdgeInsets.fromLTRB(
            design.spacing.lg,
            design.spacing.md,
            design.spacing.lg,
            design.spacing.lg,
          ),
          decoration: BoxDecoration(
            color: design.colors.card,
            borderRadius: BorderRadius.all(Radius.circular(design.radius.xxl)),
            boxShadow: design.shadows.floating,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: design.spacing.xl * 1.5,
                  height: 4,
                  decoration: BoxDecoration(
                    color: design.colors.border,
                    borderRadius: BorderRadius.circular(design.radius.full),
                  ),
                ),
              ),
              SizedBox(height: design.spacing.lg),
              AppText.subtitle(
                l10n.doubtsSubmitSheetTitle,
                color: design.colors.textPrimary,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: design.spacing.md),
              _OptionCard(
                design: design,
                icon: LucideIcons.bot,
                title: l10n.doubtsSubmitSheetAskAi,
                description: l10n.doubtsSubmitSheetAskAiDesc,
                onTap: () => onOptionSelected(DoubtQueryType.ai),
              ),
              _OptionCard(
                design: design,
                icon: LucideIcons.user,
                title: l10n.doubtsSubmitSheetAskMentor,
                description: l10n.doubtsSubmitSheetAskMentorDesc,
                onTap: () => onOptionSelected(DoubtQueryType.mentor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final DesignConfig design;
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _OptionCard({
    required this.design,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppFocusable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: design.spacing.md),
        child: Row(
          children: [
            Icon(
              icon,
              color: design.colors.textPrimary,
              size: design.iconSize.lg,
            ),
            SizedBox(width: design.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.body(title, color: design.colors.textPrimary),
                  SizedBox(height: 2),
                  AppText.caption(
                    description,
                    color: design.colors.textSecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
