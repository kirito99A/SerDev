import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../data/post.dart';

class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  String? _reaction;
  bool _showReactions = false;
  String? _savedFolder;

  Post get post => widget.post;

  @override
  Widget build(BuildContext context) {
    final authorName = post.displayAuthorName;

    final dateLabel = post.createdAt == null
        ? ''
        : DateFormat.yMMMd(
            Localizations.localeOf(context).languageCode,
          ).format(post.createdAt!);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_horiz),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: post.authorId.isEmpty
                        ? null
                        : () => context.push(
                            AppRoutes.viewProfile(post.authorId),
                          ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                authorName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                post.displaySpecialization,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 12),
                              AppAvatar(
                                imageUrl: post.authorProfilePictureUrl,
                                fallbackText: authorName,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (dateLabel.isNotEmpty)
                  Text(dateLabel, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 12),
            if (post.title.isNotEmpty) ...[
              Text(post.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
            ],
            Text(
              post.content,
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (post.mediaCount > 0 || post.firstMediaUrl != null) ...[
              const SizedBox(height: 14),
              _MediaPreview(post: post),
            ],
            if (post.tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(
                  spacing: 6,
                  children: post.tags
                      .map(
                        (tag) => Chip(
                          label: Text(
                            '#$tag',
                            style: const TextStyle(fontSize: 11),
                          ),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
            const SizedBox(height: 10),
            const Divider(height: 1),
            _PostActions(
              post: post,
              reaction: _reaction,
              isSaved: _savedFolder != null,
              onShare: () => _showShareSheet(context),
              onLike: () => setState(() => _showReactions = !_showReactions),
              onComments: () =>
                  context.push(AppRoutes.postDetails, extra: post),
              onSave: _showSaveSheet,
            ),
            if (_showReactions)
              _ReactionBar(
                onSelected: (reaction) {
                  setState(() {
                    _reaction = reaction;
                    _showReactions = false;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSaveSheet() async {
    final folder = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SavePostBottomSheet(selectedFolder: _savedFolder),
    );
    if (!mounted || folder == null) return;
    setState(() => _savedFolder = folder);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('تم حفظ المنشور في مجلد $folder')));
  }
}

class _MediaPreview extends StatelessWidget {
  const _MediaPreview({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final url =
        AppAvatar.resolveUrl(post.firstMediaUrl) ??
        (post.tags.any(
                  (tag) =>
                      tag.toLowerCase().contains('data') ||
                      tag.toLowerCase().contains('machine'),
                ) ||
                post.content.toLowerCase().contains('learning')
            ? 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=1600&q=85'
            : 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=1600&q=85');
    final isVideo =
        post.mediaCount > 1 || post.content.toLowerCase().contains('video');
    return SizedBox(
      height: 180,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.primary.withValues(alpha: 0.1),
                child: const Icon(Icons.perm_media_outlined, size: 42),
              ),
            ),
            if (isVideo)
              const Center(
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.play_arrow, color: Colors.white, size: 34),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PostActions extends StatelessWidget {
  const _PostActions({
    required this.post,
    required this.reaction,
    required this.isSaved,
    required this.onShare,
    required this.onLike,
    required this.onComments,
    required this.onSave,
  });

  final Post post;
  final String? reaction;
  final bool isSaved;
  final VoidCallback onShare;
  final VoidCallback onLike;
  final VoidCallback onComments;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: onSave,
        icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_outline),
      ),
      IconButton(onPressed: onShare, icon: const Icon(Icons.share_outlined)),
      InkWell(
        onTap: onComments,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.mode_comment_outlined, size: 17),
              const SizedBox(width: 5),
              Text('${post.commentsCount}'),
            ],
          ),
        ),
      ),
      const Spacer(),
      GestureDetector(
        onTap: onLike,
        onLongPress: onLike,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(reaction ?? '♡', style: const TextStyle(fontSize: 25)),
        ),
      ),
      Text(
        '${post.reactionsCount}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

class _ReactionBar extends StatelessWidget {
  const _ReactionBar({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final reaction in ['👍', '❤️', '😊', '😢', '😡'])
            IconButton(
              onPressed: () => onSelected(reaction),
              icon: Text(reaction, style: const TextStyle(fontSize: 24)),
            ),
        ],
      ),
    ),
  );
}

void _showShareSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: Wrap(
        children: [
          const ListTile(title: Text('مشاركة المنشور')),
          _ShareOption(
            icon: Icons.copy,
            label: 'نسخ الرابط',
            onTap: () {
              Clipboard.setData(
                const ClipboardData(text: 'https://syrian-devs.example/posts'),
              );
              Navigator.pop(context);
            },
          ),
          _ShareOption(icon: FontAwesomeIcons.whatsapp, label: 'واتساب'),
          _ShareOption(icon: FontAwesomeIcons.telegram, label: 'تلغرام'),
          _ShareOption(icon: FontAwesomeIcons.facebook, label: 'فيسبوك'),
          _ShareOption(icon: FontAwesomeIcons.xTwitter, label: 'تويتر'),
          _ShareOption(icon: FontAwesomeIcons.instagram, label: 'انستغرام'),
          _ShareOption(icon: Icons.bluetooth, label: 'بلوتوث'),
        ],
      ),
    ),
  );
}

class _ShareOption extends StatelessWidget {
  const _ShareOption({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    onTap: onTap ?? Navigator.of(context).pop,
  );
}

class SavePostBottomSheet extends StatefulWidget {
  const SavePostBottomSheet({super.key, this.selectedFolder});

  final String? selectedFolder;

  @override
  State<SavePostBottomSheet> createState() => _SavePostBottomSheetState();
}

class _SavePostBottomSheetState extends State<SavePostBottomSheet> {
  final _folders = <String, int>{
    'المفضلة': 12,
    'Machine Learning': 8,
    'مشاريع Flutter': 5,
  };
  late String? _selectedFolder = widget.selectedFolder;

  Future<void> _createFolder() async {
    final controller = TextEditingController();
    final folder = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إنشاء مجلد جديد'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textDirection: Directionality.of(context),
          decoration: const InputDecoration(hintText: 'اسم المجلد الجديد...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.pop(dialogContext, name);
            },
            child: const Text('إنشاء وحفظ'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || folder == null) return;
    Navigator.pop(context, folder);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'حفظ المنشور في المجلدات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const Divider(),
          for (final entry in _folders.entries)
            CheckboxListTile(
              value: _selectedFolder == entry.key,
              title: Text(entry.key),
              subtitle: Text('${entry.value} منشورات'),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (_) => setState(() => _selectedFolder = entry.key),
            ),
          OutlinedButton.icon(
            onPressed: _createFolder,
            icon: const Icon(Icons.add),
            label: const Text('إنشاء مجلد جديد'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _selectedFolder == null
                ? null
                : () => Navigator.pop(context, _selectedFolder),
            child: const Text('حفظ'),
          ),
        ],
      ),
    ),
  );
}
