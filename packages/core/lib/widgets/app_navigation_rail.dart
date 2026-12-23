import 'package:flutter/widgets.dart';
import '../design/design_provider.dart';
import 'app_tab_bar.dart';

class AppNavigationRail extends StatelessWidget {
  const AppNavigationRail({
    super.key,
    required this.items,
    required this.activeItemId,
    required this.onTabChange,
    this.header,
    this.footer,
    this.itemOverlayBuilder,
  });

  final List<AppTabItem> items;
  final String activeItemId;
  final ValueChanged<String> onTabChange;
  final Widget? header;
  final Widget? footer;

  /// Optional non-interactive overlay aligned to each rail item slot.
  final Widget Function(BuildContext context, int index, bool isActive)?
  itemOverlayBuilder;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final header = this.header;
    final footer = this.footer;
    final itemOverlayBuilder = this.itemOverlayBuilder;

    final padding = MediaQuery.of(context).padding;
    final railWidth = design.layout.railWidth + padding.left;

    return Container(
      width: railWidth,
      decoration: BoxDecoration(
        color: design.colors.surface,
        border: Border(
          right: BorderSide(color: design.colors.border, width: 1),
        ),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            ?header,
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: items.indexed.map((entry) {
                          final (index, item) = entry;
                          final isActive = item.id == activeItemId;
                          final fgColor = isActive
                              ? design.colors.textPrimary
                              : design.colors.textSecondary;

                          final tile = Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: design.spacing.md,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                item.iconBuilder != null
                                    ? item.iconBuilder!(
                                        context,
                                        isActive,
                                        fgColor,
                                        24,
                                      )
                                    : Icon(
                                        isActive
                                            ? (item.activeIcon ?? item.icon)
                                            : item.icon,
                                        size: 24,
                                        color: fgColor,
                                      ),
                                SizedBox(height: design.spacing.xs),
                                Text(
                                  item.label,
                                  style: design.typography.caption.copyWith(
                                    color: fgColor,
                                    fontWeight: isActive
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          );

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onTabChange(item.id),
                            child: itemOverlayBuilder == null
                                ? tile
                                : SizedBox(
                                    width: double.infinity,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      alignment: Alignment.center,
                                      children: [
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            child: ExcludeSemantics(
                                              child: itemOverlayBuilder(
                                                context,
                                                index,
                                                isActive,
                                              ),
                                            ),
                                          ),
                                        ),
                                        tile,
                                      ],
                                    ),
                                  ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
            ),
            ?footer,
          ],
        ),
      ),
    );
  }
}
