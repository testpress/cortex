import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AnnouncementListItem extends StatelessWidget {
  const AnnouncementListItem({super.key, required this.post});

  final PostDto post;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    final formattedDate = DateFormatter.formatApiDate(
      post.publishedDate,
      locale: L10n.of(context).localeName,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (Skeletonizer.maybeOf(context)?.enabled ?? false) return;
        context.push('/home/posts/${post.slug}', extra: post);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: design.spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (formattedDate != null) ...[
                  AppText.cardSubtitle(formattedDate),
                  if (post.categoryName != null &&
                      post.categoryName!.isNotEmpty)
                    SizedBox(width: design.spacing.sm),
                ],
                if (post.categoryName != null && post.categoryName!.isNotEmpty)
                  AppBadge(
                    label: post.categoryName!,
                    isPill: true,
                    backgroundColor: design.colors.surface,
                  ),
              ],
            ),
            SizedBox(height: design.spacing.sm),
            AppText.cardTitle(
              post.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: design.spacing.xs),
            AppText.cardSubtitle(
              post.summary.replaceAll(RegExp(r'[\r\n]+'), ' ').trim(),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
