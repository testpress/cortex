import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';

import 'ai_tab.dart';
import 'lesson_detail_skeleton.dart';
import 'lesson_tab_scroll_container.dart';
import 'video_mcq_tab.dart';

/// Tabs available when LearnLens AI is enabled and processed for a PDF lesson.
enum PdfLessonTab { document, aiSupport, aiMcq }

/// PDF lesson viewer with optional LearnLens AI Chat and AI Practice Quiz tabs.
///
/// When [LessonDto.isLearnlensAiAvailable] is false, renders only the PDF
/// document viewer without a tab bar.
class PdfLessonViewer extends ConsumerStatefulWidget {
  const PdfLessonViewer({
    super.key,
    required this.lesson,
    this.onProgressChanged,
    this.footerBuilder,
    this.onOpenMcqFilterSheet,
    this.mcqDifficulty = 'medium',
    this.mcqQuestionCount = 10,
    this.onTabChanged,
  });

  final LessonDto lesson;
  final ValueChanged<double>? onProgressChanged;
  final WidgetBuilder? footerBuilder;
  final VoidCallback? onOpenMcqFilterSheet;
  final String mcqDifficulty;
  final int mcqQuestionCount;
  final ValueChanged<PdfLessonTab>? onTabChanged;

  @override
  ConsumerState<PdfLessonViewer> createState() => _PdfLessonViewerState();
}

class _PdfLessonViewerState extends ConsumerState<PdfLessonViewer> {
  PdfLessonTab _activeTab = PdfLessonTab.document;
  final Set<PdfLessonTab> _visitedTabs = {PdfLessonTab.document};

  @override
  void didUpdateWidget(PdfLessonViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final lessonChanged = oldWidget.lesson.id != widget.lesson.id;
    final aiBecameUnavailable =
        oldWidget.lesson.isPdfAiAvailable && !widget.lesson.isPdfAiAvailable;
    if (lessonChanged || aiBecameUnavailable) {
      final previousTab = _activeTab;
      _activeTab = PdfLessonTab.document;
      _visitedTabs
        ..clear()
        ..add(PdfLessonTab.document);
      if (previousTab != PdfLessonTab.document) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onTabChanged?.call(PdfLessonTab.document);
          }
        });
      }
    }
  }

  void _selectTab(PdfLessonTab tab) {
    if (_activeTab == tab) return;
    setState(() {
      _activeTab = tab;
      _visitedTabs.add(tab);
    });
    widget.onTabChanged?.call(tab);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.lesson.isPdfAiAvailable) {
      return _buildPdfContent();
    }

    final design = Design.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTabBar(context, design),
        Expanded(
          child: IndexedStack(
            index: _activeTab.index,
            children: [
              _buildDocumentTab(context),
              _visitedTabs.contains(PdfLessonTab.aiSupport)
                  ? AITab(
                      lesson: widget.lesson,
                      footerBuilder: widget.footerBuilder,
                    )
                  : const SizedBox.shrink(),
              _visitedTabs.contains(PdfLessonTab.aiMcq)
                  ? LessonTabScrollContainer(
                      footerBuilder: widget.footerBuilder,
                      child: VideoMcqTab(
                        lesson: widget.lesson,
                        onOpenFilterSheet: widget.onOpenMcqFilterSheet,
                        difficulty: widget.mcqDifficulty,
                        questionCount: widget.mcqQuestionCount,
                      ),
                    )
                  : const SizedBox.shrink(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentTab(BuildContext context) {
    if (widget.footerBuilder == null) {
      return _buildPdfContent();
    }
    return Column(
      children: [
        Expanded(child: _buildPdfContent()),
        widget.footerBuilder!(context),
      ],
    );
  }

  Widget _buildPdfContent() {
    final downloadItemAsync =
        ref.watch(watchDownloadItemProvider(widget.lesson.id));
    final downloadItem = downloadItemAsync.valueOrNull;
    final filePath = downloadItem?.filePath;
    final isDownloaded =
        downloadItem?.status == DownloadStatus.completed && filePath != null;

    if (!downloadItemAsync.hasValue) {
      return const LessonDetailSkeleton(lessonType: LessonType.pdf);
    }

    if (isDownloaded) {
      return AppPdfViewer.file(
        key: ValueKey('pdf_file_${widget.lesson.id}'),
        file: File(filePath),
        onProgressChanged: widget.onProgressChanged,
      );
    }

    final contentUrl = widget.lesson.contentUrl;
    if (contentUrl != null && contentUrl.isNotEmpty) {
      if (!widget.lesson.allowDownload) {
        return AppPdfViewer.readOnly(
          key: ValueKey('pdf_readonly_${widget.lesson.id}'),
          url: contentUrl,
          readOnlyLessonId: widget.lesson.id,
          onProgressChanged: widget.onProgressChanged,
        );
      }
      return AppPdfViewer.network(
        key: ValueKey('pdf_network_${widget.lesson.id}'),
        url: contentUrl,
        onProgressChanged: widget.onProgressChanged,
      );
    }

    return const SizedBox.shrink();
  }

  String _tabLabel(BuildContext context, PdfLessonTab tab) {
    final l10n = L10n.of(context);
    switch (tab) {
      case PdfLessonTab.document:
        return l10n.pdfLessonTabDocument;
      case PdfLessonTab.aiSupport:
        return l10n.lessonTabAiSupport;
      case PdfLessonTab.aiMcq:
        return l10n.lessonTabMcq;
    }
  }

  Widget _buildTabBar(BuildContext context, DesignConfig design) {
    return Container(
      width: double.infinity,
      color: design.colors.card,
      child: Row(
        children: PdfLessonTab.values.map((tab) {
          final isSelected = _activeTab == tab;
          final label = _tabLabel(context, tab);
          return Expanded(
            child: AppSemantics.button(
              label: label,
              selected: isSelected,
              onTap: () => _selectTab(tab),
              child: ExcludeSemantics(
                child: AppFocusable(
                  onTap: () => _selectTab(tab),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                        horizontal: design.spacing.sm,
                        vertical: design.spacing.sm,
                      ),
                      color: isSelected
                          ? design.colors.primaryContainer
                          : design.colors.transparent,
                      child: isSelected
                          ? AppText.labelBold(
                              label,
                              color: design.colors.primary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : AppText.label(
                              label,
                              color: design.colors.textSecondary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
