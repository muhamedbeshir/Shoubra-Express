import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';
import '../../data/models/category_model.dart';
import '../../providers/product_provider.dart';

// Map category names to visual properties (emoji + gradient colors)
Color _categoryColor(String name) {
  switch (name) {
    case 'خضروات':
      return const Color(0xFF22C55E);
    case 'فواكه':
      return const Color(0xFFF97316);
    case 'لحوم':
      return const Color(0xFFEF4444);
    case 'ألبان':
      return const Color(0xFF3B82F6);
    case 'مخبوزات':
      return const Color(0xFFEAB308);
    case 'مشروبات':
      return const Color(0xFF0F766E);
    case 'حلويات':
      return const Color(0xFFEC4899);
    case 'مأكولات بحرية':
      return const Color(0xFF06B6D4);
    case 'عطارة':
      return const Color(0xFF8B5CF6);
    case 'منظفات':
      return const Color(0xFF64748B);
    case 'مستلزمات المنزل':
      return const Color(0xFFA8A29E);
    case 'أطفال':
      return const Color(0xFFF43F5E);
    default:
      return const Color(0xFF0F766E);
  }
}

Color _categoryGradientEnd(String name) {
  switch (name) {
    case 'خضروات':
      return const Color(0xFF86EFAC);
    case 'فواكه':
      return const Color(0xFFFDBA74);
    case 'لحوم':
      return const Color(0xFFFCA5A5);
    case 'ألبان':
      return const Color(0xFF93C5FD);
    case 'مخبوزات':
      return const Color(0xFFFDE68A);
    case 'مشروبات':
      return const Color(0xFF6EE7B7);
    case 'حلويات':
      return const Color(0xFFF9A8D4);
    case 'مأكولات بحرية':
      return const Color(0xFF67E8F9);
    case 'عطارة':
      return const Color(0xFFC4B5FD);
    case 'منظفات':
      return const Color(0xFFCBD5E1);
    case 'مستلزمات المنزل':
      return const Color(0xFFD6D3D1);
    case 'أطفال':
      return const Color(0xFFFDA4AF);
    default:
      return const Color(0xFF6EE7B7);
  }
}

String _categoryEmoji(String name) {
  switch (name) {
    case 'خضروات':
      return '\u{1F955}';
    case 'فواكه':
      return '\u{1F34C}';
    case 'لحوم':
      return '\u{1F969}';
    case 'ألبان':
      return '\u{1F95A}';
    case 'مخبوزات':
      return '\u{1F956}';
    case 'مشروبات':
      return '\u{1F964}';
    case 'حلويات':
      return '\u{1F36A}';
    case 'مأكولات بحرية':
      return '\u{1F41F}';
    case 'عطارة':
      return '\u{1F33F}';
    case 'منظفات':
      return '\u{1F9FC}';
    case 'مستلزمات المنزل':
      return '\u{1F3E0}';
    case 'أطفال':
      return '\u{1F476}';
    default:
      return '\u{1F34E}';
  }
}

// --- Main Screen ---
class CategoriesScreen extends ConsumerStatefulWidget {
  final String? initialCategory;

  const CategoriesScreen({super.key, this.initialCategory});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productProvider.notifier).getCategories();
    });
  }

  List<CategoryModel> get _filteredCategories {
    final productState = ref.watch(productProvider);
    final query = _searchController.text.trim();
    if (query.isEmpty) return productState.categories;
    return productState.categories.where((c) => c.name.contains(query)).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: productState.isLoading && productState.categories.isEmpty
              ? _buildShimmerLoading()
              : Column(
                  children: [
                    _buildHeader(),
                    _buildSearchBar(),
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(child: _buildGrid()),
                  ],
                ),
        ),
      ),
    );
  }

  // ============ HEADER ============
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            onPressed: () => context.pop(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            'التصنيفات',
            style: AppTextStyles.headlineMedium,
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // ============ SEARCH BAR ============
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: TextField(
        controller: _searchController,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: 'ابحث عن تصنيف',
          hintTextDirection: TextDirection.rtl,
          hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 22),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  // ============ CATEGORY GRID ============
  Widget _buildGrid() {
    final categories = _filteredCategories;

    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.category_rounded, size: 64, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'لا توجد تصنيفات مطابقة',
              style: AppTextStyles.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'لم نجد تصنيفات تطابق بحثك',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: GridView.builder(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.85,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) => _buildCategoryCard(categories[index]),
      ),
    );
  }

  Widget _buildCategoryCard(CategoryModel category) {
    final color = _categoryColor(category.name);
    final gradientEnd = _categoryGradientEnd(category.name);
    final emoji = _categoryEmoji(category.name);

    return GestureDetector(
      onTap: () => context.push('/products', extra: category.name),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji in colored circle
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, gradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                category.name,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ SHIMMER LOADING ============
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
                child: Row(
                  children: [
                    Container(width: 40, height: 40, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                    const SizedBox(width: AppSpacing.md),
                    Container(width: 100, height: 24, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Container(height: 48, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14))),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: 9,
                    itemBuilder: (_, _) => Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
