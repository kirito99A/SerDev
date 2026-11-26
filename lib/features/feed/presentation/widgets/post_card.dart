import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../data/post_model.dart';

/// Read-only post card — the API only exposes `GET Posts/feed`, there is no
/// like/comment/share endpoint yet, so those actions show as disabled
/// "coming soon" stats instead of dead `onPressed: () {}` buttons.
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post});
  final PostOverview post;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: post.authorId.isEmpty
                        ? null
                        : () => context.push(
                            AppRoutes.viewProfile(post.authorId),
                          ),
                    child: Row(
                      children: [
                        AppAvatar(
                          imageUrl: post.authorProfilePictureUrl,
                          fallbackText: post.authorName.isNotEmpty
                              ? post.authorName
                              : l10n.commonUnknownUser,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.authorName.isNotEmpty
                                    ? post.authorName
                                    : l10n.commonUnknownUser,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              if (post.authorSpecialization?.isNotEmpty ??
                                  false)
                                Text(
                                  post.authorSpecialization!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (post.createdAt != null)
                  Text(
                    formatRelativeTime(l10n, post.createdAt!),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (post.title.isNotEmpty) ...[
              Text(post.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
            ],
            Text(post.content, style: Theme.of(context).textTheme.bodyMedium),
            if (post.tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: post.tags
                    .map(
                      (t) => Chip(
                        // Tags are Latin identifiers (#Flutter, #DotNet);
                        // force LTR so the `#` doesn't get visually
                        // reordered to the wrong side inside an RTL (ar)
                        // paragraph.
                        label: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '#$t',
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatChip(
                  icon: Icons.favorite_border,
                  count: post.reactionsCount,
                ),
                _StatChip(
                  icon: Icons.chat_bubble_outline,
                  count: post.commentsCount,
                ),
                _StatChip(
                  icon: Icons.visibility_outlined,
                  count: post.viewsCount,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.count});
  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).textTheme.bodySmall?.color;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text('$count', style: TextStyle(color: color, fontSize: 13)),
      ],
    );
  }
}
