import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../posts/data/post.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _notifications = [
    (
      author: 'أحمد علي',
      initial: 'أ',
      action: 'قام بنشر منشور جديد: نموذج التنبؤ حقق دقة 94%',
      time: 'منذ 10 دقائق',
      title: 'نموذج التنبؤ حقق دقة 94%',
      content: 'نتائج جديدة ومهمة في مجال تعلم الآلة وتحليل البيانات.',
    ),
    (
      author: 'رنا قاسم',
      initial: 'ر',
      action:
          'قامت بنشر منشور جديد: نصيحة يومية: كيف تختار نموذج التعلم الآلي المناسب؟',
      time: 'منذ ساعة',
      title: 'نصيحة يومية: كيف تختار نموذج التعلم الآلي المناسب؟',
      content:
          'دليل سريع لاختيار الخوارزمية المناسبة بناءً على نوع البيانات والهدف.',
    ),
    (
      author: 'سارة محمود',
      initial: 'س',
      action: 'قامت بنشر ورشة عمل جديدة: تحليل البيانات باستخدام Python',
      time: 'منذ 3 ساعات',
      title: 'تحليل البيانات باستخدام Python',
      content: 'ورشة عملية للتعرف على أدوات تحليل البيانات باستخدام Python.',
    ),
  ];

  void _openPost(BuildContext context, int index) {
    final item = _notifications[index];
    context.push(
      AppRoutes.postDetails,
      extra: Post(
        id: 'notification-$index',
        authorId: 'notification-author-$index',
        authorName: item.author,
        title: item.title,
        content: item.content,
        authorSpecialization: index == 0
            ? 'Flutter Developer'
            : index == 1
            ? 'Full Stack Developer'
            : 'Data Scientist',
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الإشعارات'), leading: const BackButton()),
    body: Directionality(
      textDirection: TextDirection.rtl,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _notifications.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.14),
              foregroundColor: AppColors.primary,
              child: Text(
                item.initial,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              item.author,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${item.action}\n${item.time}'),
            ),
            isThreeLine: true,
            onTap: () => _openPost(context, index),
          );
        },
      ),
    ),
  );
}
