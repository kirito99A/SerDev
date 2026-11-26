import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/icon/app_logo_launcher.png',
                width: 32,
                height: 32,
              ),
              const SizedBox(width: 8),
              const Text(
                'SyrianDevs',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
              ),
            ],
          ),
          leading: IconButton(
            tooltip: 'Menu',
            onPressed: () {},
            icon: const Icon(Icons.menu),
          ),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => context.push(AppRoutes.notifications),
              icon: const Icon(Icons.notifications_none),
            ),
            Container(
              margin: const EdgeInsetsDirectional.only(end: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.45),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                tooltip: 'Create post',
                onPressed: () {},
                icon: const Icon(Icons.add),
                color: AppColors.primary,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 120),
          children: [
            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 30),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 37,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: const Icon(
                        Icons.search,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'ابحث عما تريد',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'ابحث في الأشخاص، المنشورات، المشاريع، المجتمعات، الوظائف، ونقاشات المسائل عبر المنصة.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            _SearchSection(
              icon: Icons.history,
              title: 'عمليات البحث الأخيرة',
              items: const [
                'Machine Learning Ethics',
                'Stanford Alumni 2023',
                'Web3 Research Grant',
              ],
            ),
            _SearchSection(
              icon: Icons.trending_up,
              title: 'المواضيع الشائعة',
              items: const [
                'Large Language Models',
                'Fusion Energy Breakthrough',
                'Bioinformatics Tooling',
              ],
            ),
            _SearchSection(
              icon: Icons.lightbulb_outline,
              title: 'مقترحة لك',
              items: const [
                'Physics Communities',
                'Open Source Papers',
                'Local Meetups',
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchSection extends StatelessWidget {
  const _SearchSection({
    required this.icon,
    required this.title,
    required this.items,
  });

  final IconData icon;
  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(width: 8),
            Icon(icon, color: AppColors.primary, size: 20),
          ],
        ),
        const SizedBox(height: 8),
        ...items.map(
          (item) => _SearchSuggestion(
            label: item,
            onTap: () => context.push(AppRoutes.searchResults, extra: item),
          ),
        ),
      ],
    ),
  );
}

class _SearchSuggestion extends StatefulWidget {
  const _SearchSuggestion({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_SearchSuggestion> createState() => _SearchSuggestionState();
}

class _SearchSuggestionState extends State<_SearchSuggestion> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    final color = _selected
        ? AppColors.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: _selected
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            setState(() => _selected = true);
            widget.onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                widget.label,
                style: TextStyle(color: color, fontSize: 14),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key, required this.query});

  final String query;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final TextEditingController _queryController = TextEditingController(
    text: widget.query,
  );

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('نتائج البحث')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _queryController,
            textDirection: TextDirection.rtl,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'ابحث عما تريد',
            ),
            onSubmitted: (_) {},
          ),
          const SizedBox(height: 32),
          Icon(
            Icons.search_off_outlined,
            size: 56,
            color: AppColors.primary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          const Text(
            'لا توجد نتائج مطابقة حالياً',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك تعديل عبارة البحث أو تجربة موضوع آخر.',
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
