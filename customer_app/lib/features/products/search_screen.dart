import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';
import '../../data/models/product_model.dart';
import '../../providers/product_provider.dart';

// --- Recent Searches (keep as constants) ---
const List<String> recentSearches = [
  'طماطم',
  'تفاح',
  'لبن',
  'جبن أبيض',
  'فراخ',
  'عيش',
];

// --- Main Screen ---
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    // Auto-focus the search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        ref.read(productProvider.notifier).searchProducts(query);
      }
    });
  }

  void _onRecentSearchTap(String search) {
    _searchController.text = search;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: search.length),
    );
    ref.read(productProvider.notifier).searchProducts(search);
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final isSearching = _searchController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchBar(),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: isSearching ? _buildResults(productState) : _buildInitialState(),
              ),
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
            'بحث',
            style: AppTextStyles.headlineMedium,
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
        focusNode: _searchFocus,
        textDirection: TextDirection.rtl,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'ابحث عن منتج...',
          hintTextDirection: TextDirection.rtl,
          hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 22),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(productProvider.notifier).clearSearch();
                    _searchFocus.requestFocus();
                  },
                )
              : IconButton(
                  icon: const Icon(Icons.tune_rounded, color: AppColors.textMuted, size: 20),
                  onPressed: () {},
                ),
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
        onChanged: _onSearchChanged,
        onSubmitted: (query) => ref.read(productProvider.notifier).searchProducts(query),
      ),
    );
  }

  // ============ INITIAL STATE (recent searches) ============
  Widget _buildInitialState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Empty state illustration
          Center(
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xxxl),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.search_rounded, size: 40, color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'ابحث عن المنتجات',
                  style: AppTextStyles.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'ابحث عن أي منتج تريده من المتاجر القريبة',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          // Recent searches
          Text(
            'عمليات البحث الأخيرة',
            style: AppTextStyles.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: recentSearches.map((search) {
              return GestureDetector(
                onTap: () => _onRecentSearchTap(search),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.history_rounded, size: 16, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        search,
                        style: AppTextStyles.bodyMedium.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ============ SEARCH RESULTS ============
  Widget _buildResults(ProductState productState) {
    final results = productState.searchResults;
    final isSearching = productState.isSearching;

    if (isSearching) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxxl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off_rounded, size: 64, color: AppColors.textMuted),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'لا توجد نتائج',
                style: AppTextStyles.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'لم نجد منتجات تطابق بحث "${_searchController.text}"',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'تأكد من الإملاء أو جرب كلمة أخرى',
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Results count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Text(
                '${results.length} نتائج',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Product grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: results.length,
            itemBuilder: (context, index) => _buildProductCard(results[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        decoration: AppDecoration.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Center(
                  child: Text(_getProductEmoji(product.name), style: const TextStyle(fontSize: 44)),
                ),
              ),
            ),
            // Details
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(product.unit, style: AppTextStyles.caption),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '${product.price.toStringAsFixed(0)} ج.م',
                        style: AppTextStyles.priceMedium,
                      ),
                      if (product.oldPrice != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          '${product.oldPrice!.toStringAsFixed(0)} ج.م',
                          style: AppTextStyles.priceOld,
                        ),
                      ],
                      const Spacer(),
                      // Add button
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.add_rounded, color: AppColors.white, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getProductEmoji(String name) {
    if (name.contains('طماطم')) return '\u{1F345}';
    if (name.contains('تفاح')) return '\u{1F34E}';
    if (name.contains('لبن')) return '\u{1F95B}';
    if (name.contains('جبن')) return '\u{1F9C0}';
    if (name.contains('فرخ') || name.contains('دجاج')) return '\u{1F414}';
    if (name.contains('عيش')) return '\u{1F956}';
    if (name.contains('خيار')) return '\u{1F952}';
    if (name.contains('بطاطس')) return '\u{1F954}';
    if (name.contains('بصل')) return '\u{1F9C5}';
    if (name.contains('موز')) return '\u{1F34C}';
    if (name.contains('برتقال')) return '\u{1F34A}';
    if (name.contains('عنب')) return '\u{1F347}';
    return '\u{1F4E6}';
  }
}
