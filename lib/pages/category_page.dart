import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/config.dart';
import '../model/topic.dart';
import '../providers/view_data.dart';
import '../services/api_service.dart';
import '../widgets/common_app_bar.dart';
import 'category_detail_page.dart';

/// 对应 package:ttasmr/pages/category_page.dart。
class CategoryPage extends StatefulWidget {
  const CategoryPage({Key? key}) : super(key: key);

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final api = context.read<ApiService>();
    final view = context.read<ViewDataProvider>();
    final res = await api.categoryDetailV2(categoryId: 0);
    List<Category> cats = res.list<Category>(Category.fromJson);
    if (cats.isEmpty) {
      // 源 APK 的分类是配置下发；接口不可用时给出内置兜底，保证页面可见可用
      cats = const [
        ['助眠', '轻度失眠'],
        ['ASMR', '耳语'],
        ['白噪音', '雨声'],
      ]
          .asMap()
          .entries
          .map((e) => Category(
                categoryId: e.key + 1,
                categoryName: e.value[0],
                categoryKeyword: e.value[1],
              ))
          .toList();
    }
    view.setCategories(cats);
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final view = context.watch<ViewDataProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: CommonAppBar(title: '分类'),
      body: _loading && view.categoryList.isEmpty
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppTheme.accent),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.4,
              ),
              itemCount: view.categoryList.length,
              itemBuilder: (context, i) {
                final c = view.categoryList[i];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryDetailPage(category: c),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppTheme.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.categoryName ?? '',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.categoryKeyword ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
