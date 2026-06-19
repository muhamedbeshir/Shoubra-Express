import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';

// --- Data Models ---
class FoodCategory {
  final String name;
  final String emoji;
  final Color color;
  final Color gradientEnd;

  const FoodCategory({
    required this.name,
    required this.emoji,
    required this.color,
    required this.gradientEnd,
  });
}

// --- Mock Data ---
const List<FoodCategory> foodCategories = [
  FoodCategory(
    name: 'خضروات',
    emoji: '\u{1F955}',
    color: Color(0xFF22C55E),
    gradientEnd: Color(0xFF86EFAC),
  ),
  FoodCategory(
    name: 'فواكه',
    emoji: '\u{1F34C}',
    color: Color(0xFFF97316),
    gradientEnd: Color(0xFFFDBA74),
  ),
  FoodCategory(
    name: 'لحوم',
    emoji: '\u{1F969}',
    color: Color(0xFFEF4444),
    gradientEnd: Color(0xFFFCA5A5),
  ),
  FoodCategory(
    name: 'ألبان',
    emoji: '\u{1F95A}',
    color: Color(0xFF3B82F6),
    gradientEnd: Color(0xFF93C5FD),
  ),
  FoodCategory(
    name: 'مخبوزات',
    emoji: '\u{1F956}',
    color: Color(0xFFEAB308),
    gradientEnd: Color(0xFFFDE68A),
  ),
  FoodCategory(
    name: 'مشروبات',
    emoji: '\u{1F964}',
    color: Color(0xFF0F766E),
    gradientEnd: Color(0xFF6EE7B7),
  ),
  FoodCategory(
    name: 'حلويات',
    emoji: '\u{1F36A}',
    color: Color(0xFFEC4899),
    gradientEnd: Color(0xFFF9A8D4),
  ),
  FoodCategory(
    name: 'مأكولات بحرية',
    emoji: '\u{1F41F}',
    color: Color(0xFF06B6D4),
    gradientEnd: Color(0xFF67E8F9),
  ),
  FoodCategory(
    name: 'عطارة',
    emoji: '\u{1F33F}',
    color: Color(0xFF8B5CF6),
    gradientEnd: Color(0xFFC4B5FD),
  ),
  FoodCategory(
    name: 'منظفات',
    emoji: '\u{1F9FC}',
    color: Color(0xFF64748B),
    gradientEnd: Color(0xFFCBD5E1),
  ),
  FoodCategory(
    name: 'مستلزمات المنزل',
    emoji: '\u{1F3E0}',
    color: Color(0xFFA8A29E),
    gradientEnd: Color(0xFFD6D3D1),
  ),
  FoodCategory(
    name: 'أطفال',
    emoji: '\u{1F476}',
    color: Color(0xFFF43F5E),
    gradientEnd: Color(0xFFFDA4AF),
  ),
];

// --- Main Screen ---
class CategoriesScreen extends ConsumerStatefulWidget {
  final String? initialCategory;

  const CategoriesScreen({super.key, this.initialCategory});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _simulateLoading();
  }

  Future<void> _simulateLoading() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => _isLoading = false);
  }

  List<FoodCategory> get _filteredCategories {
    final query = _searchController.text.trim();
    if (query.isEmpty) return foodCategories;
    return foodCategories.where((c) => c.name.contains(query)).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: _isLoading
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

  Widget _buildCategoryCard(FoodCategory category) {
    return GestureDetector(
      onTap: () => context.push('/products', extra: category.name),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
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
                  colors: [category.color, category.gradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: category.color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(category.emoji, style: const TextStyle(fontSize: 26)),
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
                    itemBuilder: (_, __) => Container(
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
