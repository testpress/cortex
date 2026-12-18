import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';

import 'ai_tab.dart';
import 'lesson_detail_skeleton.dart';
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

class _PdfLessonViewerState extends ConsumerState<PdfLessonViewer>
    with TickerProviderStateMixin {
  TabController? _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _syncTabController();
  }

  @override
  void didUpdateWidget(PdfLessonViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTabController();
    if (oldWidget.lesson.id != widget.lesson.id && _tabController != null) {
      _currentTabIndex = 0;
      _tabController!.index = 0;
      widget.onTabChanged?.call(PdfLessonTab.document);
    }
  }

  void _syncTabController() {
    final isAiAvailable = widget.lesson.isLearnlensAiAvailable;
    if (isAiAvailable && _tabController == null) {
      _tabController = TabController(
        length: PdfLessonTab.values.length,
        vsync: this,
        animationDuration: Duration.zero,
      );
      _currentTabIndex = _tabController!.index;
      _tabController!.addListener(_handleTabSelection);
    } else if (!isAiAvailable && _tabController != null) {
      _tabController!.removeListener(_handleTabSelection);
      _tabController!.dispose();
      _tabController = null;
      _currentTabIndex = 0;
    }
  }

  void _handleTabSelection() {
    final controller = _tabController;
    if (controller == null) return;
    if (controller.index != _currentTabIndex) {
      _currentTabIndex = controller.index;
      widget.onTabChanged?.call(PdfLessonTab.values[_currentTabIndex]);
    }
  }

  @override
  void dispose() {
    _tabController?.removeListener(_handleTabSelection);
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _tabController;
    if (controller == null) {
      return _buildPdfContent();
    }

    final design = Design.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          color: design.colors.card,
          child: _buildTabBar(context, design, controller),
        ),
        Expanded(
          child: TabBarView(
            controller: controller,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildDocumentTab(context),
              AITab(
                lesson: widget.lesson,
                footerBuilder: widget.footerBuilder,
              ),
              _buildMcqTab(context, design),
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

  Widget _buildMcqTab(BuildContext context, DesignConfig design) {
    return Container(
      color: design.colors.card,
      child: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: VideoMcqTab(
              lesson: widget.lesson,
              onOpenFilterSheet: widget.onOpenMcqFilterSheet,
              difficulty: widget.mcqDifficulty,
              questionCount: widget.mcqQuestionCount,
            ),
          ),
          if (widget.footerBuilder != null)
            SliverFillRemaining(
              hasScrollBody: false,
              fillOverscroll: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  color: design.colors.surface,
                  padding: EdgeInsets.only(bottom: design.spacing.sm),
                  child: widget.footerBuilder!(context),
                ),
              ),
            )
          else
            SliverToBoxAdapter(child: SizedBox(height: design.spacing.sm)),
        ],
      ),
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

    if (widget.lesson.contentUrl != null) {
      return AppPdfViewer.network(
        key: ValueKey('pdf_network_${widget.lesson.id}'),
        url: widget.lesson.contentUrl!,
        onProgressChanged: widget.onProgressChanged,
      );
    }

    return const SizedBox.shrink();
  }

  Tab _buildTabHeader(BuildContext context, PdfLessonTab tab) {
    final l10n = L10n.of(context);
    switch (tab) {
      case PdfLessonTab.document:
        return Tab(text: l10n.pdfLessonTabDocument);
      case PdfLessonTab.aiSupport:
        return Tab(text: l10n.videoLessonTabAiSupport);
      case PdfLessonTab.aiMcq:
        return Tab(text: l10n.videoLessonTabMcq);
    }
  }

  Widget _buildTabBar(
    BuildContext context,
    DesignConfig design,
    TabController controller,
  ) {
    return TabBar(
      controller: controller,
      isScrollable: false,
      tabAlignment: TabAlignment.fill,
      dividerColor: design.colors.transparent,
      indicator: BoxDecoration(
        color: design.colors.primaryContainer,
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      labelColor: design.colors.primary,
      unselectedLabelColor: design.colors.textSecondary,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      unselectedLabelStyle:
          const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      tabs: PdfLessonTab.values
          .map((tab) => _buildTabHeader(context, tab))
          .toList(),
    );
  }
}
