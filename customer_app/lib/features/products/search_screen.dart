import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';

// --- Data Models ---
class SearchProduct {
  final String name;
  final String weight;
  final double price;
  final double? oldPrice;
  final String imageUrl;
  int quantity;

  SearchProduct({
    required this.name,
    required this.weight,
    required this.price,
    this.oldPrice,
    this.imageUrl = '',
    this.quantity = 0,
  });
}

// --- Mock Data ---
const List<String> recentSearches = [
  'طماطم',
  'تفاح',
  'لبن',
  'جبن أبيض',
  'فراخ',
  'عيش',
];

List<SearchProduct> allSearchProducts = [
  SearchProduct(name: 'طماطم', weight: '١ كجم', price: 15.0, oldPrice: 20.0),
  SearchProduct(name: 'تفاح أحمر', weight: '١ كجم', price: 35.0),
  SearchProduct(name: 'لبن كامل الدسم', weight: '١ لتر', price: 22.0),
  SearchProduct(name: 'جبن أبيض', weight: '٥٠٠ جم', price: 28.0, oldPrice: 35.0),
  SearchProduct(name: 'فرخة كاملة', weight: '١.٢ كجم', price: 85.0),
  SearchProduct(name: 'عيش فينو', weight: 'كيس', price: 7.5),
  SearchProduct(name: 'خيار', weight: '١ كجم', price: 12.0),
  SearchProduct(name: 'بطاطس', weight: '١ كجم', price: 10.0),
  SearchProduct(name: 'بصل أحمر', weight: '١ كجم', price: 8.0),
  SearchProduct(name: 'موز', weight: '١ كجم', price: 18.0),
  SearchProduct(name: 'برتقال', weight: '١ كجم', price: 12.0),
  SearchProduct(name: 'عنب', weight: '٥٠٠ جم', price: 25.0),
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
  bool _isSearching = false;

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
        setState(() {
          _isSearching = query.trim().isNotEmpty;
        });
      }
    });
  }

  List<SearchProduct> get _searchResults {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return [];
    return allSearchProducts.where((product) {
      return product.name.contains(query);
    }).toList();
  }

  void _onRecentSearchTap(String search) {
    _searchController.text = search;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: search.length),
    );
    setState(() => _isSearching = true);
  }

  @override
  Widget build(BuildContext context) {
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
                child: _isSearching ? _buildResults() : _buildInitialState(),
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
                    setState(() => _isSearching = false);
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
        onSubmitted: (_) => setState(() => _isSearching = true),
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
                    color: AppColors.primary.withOpacity(0.1),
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
  Widget _buildResults() {
    final results = _searchResults;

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

  Widget _buildProductCard(SearchProduct product) {
    return GestureDetector(
      onTap: () => context.push('/product/${Uri.encodeComponent(product.name)}'),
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
                  Text(product.weight, style: AppTextStyles.caption),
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
