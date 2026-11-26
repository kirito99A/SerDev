import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../posts/presentation/widgets/posts_drawer.dart';

class Project {
  const Project({
    required this.name,
    required this.description,
    required this.repositoryUrl,
    this.coverUrl,
  });

  final String name;
  final String description;
  final String repositoryUrl;
  final String? coverUrl;
}

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _projects = <Project>[];

  Future<void> _addProject() async {
    final project = await showDialog<Project>(
      context: context,
      builder: (_) => const _AddProjectDialog(),
    );
    if (project != null) setState(() => _projects.insert(0, project));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const PostsDrawer(),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icon/app_logo_launcher.png',
              width: 30,
              height: 30,
            ),
            const SizedBox(width: 8),
            const Text(
              'SyrianDevs',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.notifications),
            icon: const Icon(Icons.notifications_none),
          ),
          IconButton(onPressed: _addProject, icon: const Icon(Icons.add)),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'المشاريع',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _addProject,
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة مشروع'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (_projects.isEmpty)
              const _EmptyProjects()
            else
              ..._projects.map((project) => _ProjectCard(project: project)),
          ],
        ),
      ),
    );
  }
}

class _EmptyProjects extends StatelessWidget {
  const _EmptyProjects();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: Column(
        children: [
          Icon(Icons.folder_open_outlined, size: 52, color: AppColors.primary),
          const SizedBox(height: 14),
          const Text('لا توجد مشاريع بعد', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          Text(
            'أضف مشروعك الأول وشارك مستودع GitHub مع المجتمع.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (project.coverUrl?.isNotEmpty == true)
          Image.network(
            project.coverUrl!,
            height: 150,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(project.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(project.description),
              const SizedBox(height: 12),
              Text(
                project.repositoryUrl,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: AppColors.primary, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AddProjectDialog extends StatefulWidget {
  const _AddProjectDialog();

  @override
  State<_AddProjectDialog> createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends State<_AddProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _repository = TextEditingController();
  final _cover = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _repository.dispose();
    _cover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('إضافة مشروع', textAlign: TextAlign.right),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'اسم المشروع'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'أدخل اسم المشروع'
                  : null,
            ),
            TextFormField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'الوصف'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'أدخل وصف المشروع'
                  : null,
            ),
            TextFormField(
              controller: _repository,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'رابط GitHub',
                hintText: 'https://github.com/...',
              ),
              validator: (value) {
                final uri = Uri.tryParse(value?.trim() ?? '');
                if (uri == null ||
                    uri.scheme != 'https' ||
                    uri.host != 'github.com') {
                  return 'أدخل رابط GitHub صالحاً';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _cover,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'رابط صورة الغلاف (اختياري)',
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('إلغاء'),
      ),
      FilledButton(
        onPressed: () {
          if (!(_formKey.currentState?.validate() ?? false)) return;
          Navigator.pop(
            context,
            Project(
              name: _name.text.trim(),
              description: _description.text.trim(),
              repositoryUrl: _repository.text.trim(),
              coverUrl: _cover.text.trim().isEmpty ? null : _cover.text.trim(),
            ),
          );
        },
        child: const Text('حفظ'),
      ),
    ],
  );
}
