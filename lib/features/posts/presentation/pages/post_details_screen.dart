import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/posts_controller.dart';
import '../widgets/post_card.dart';
import '../../data/post.dart';

class PostDetailsScreen extends ConsumerStatefulWidget {
  const PostDetailsScreen({super.key, required this.post});

  final Post post;

  @override
  ConsumerState<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends ConsumerState<PostDetailsScreen> {
  final _commentController = TextEditingController();
  late Post _post;
  final _comments = <_Comment>[
    const _Comment(
      name: 'نادر كردي',
      title: 'DevOps Engineer',
      date: '2026/7/28',
      body: 'مشاركة مفيدة جداً، شكراً على هذه التفاصيل.',
      initial: 'ن',
    ),
    const _Comment(
      name: 'رنا قاسم',
      title: 'Full Stack Developer',
      date: '2026/7/28',
      body: 'أتفق معك، هذا الموضوع مهم للمطورين.',
      initial: 'ر',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _post = widget.post;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _addComment() {
    final body = _commentController.text.trim();
    if (body.isEmpty) return;
    setState(() {
      _comments.insert(
        0,
        _Comment(
          name: 'أنت',
          title: 'عضو في SyrianDevs',
          date: _todayLabel(),
          body: body,
          initial: 'أ',
        ),
      );
      _post = _post.copyWith(commentsCount: _post.commentsCount + 1);
      _commentController.clear();
    });
    ref.read(postsControllerProvider.notifier).incrementCommentCount(_post.id);
  }

  String _todayLabel() {
    final now = DateTime.now();
    return '${now.year}/${now.month}/${now.day}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('تفاصيل المنشور'),
      leading: const BackButton(),
    ),
    body: Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          PostCard(post: _post),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.mode_comment_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'التعليقات ${_post.commentsCount}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _commentController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: '...اكتب تعليقاً',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _addComment,
                  child: const Text('تعليق'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ..._comments.map((comment) => _CommentTile(comment: comment)),
        ],
      ),
    ),
  );
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});

  final _Comment comment;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.14),
          foregroundColor: AppColors.primary,
          child: Text(comment.initial),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      comment.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    comment.date,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              Text(comment.title, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              Text(comment.body),
              const SizedBox(height: 5),
              Row(
                children: [
                  TextButton(onPressed: () {}, child: const Text('إعجاب')),
                  TextButton(onPressed: () {}, child: const Text('رد')),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Comment {
  const _Comment({
    required this.name,
    required this.title,
    required this.date,
    required this.body,
    required this.initial,
  });

  final String name;
  final String title;
  final String date;
  final String body;
  final String initial;
}
