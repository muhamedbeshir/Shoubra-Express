import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';

// --- Data Models ---
class GridProduct {
  final String name;
  final String weight;
  final double price;
  final double? oldPrice;
  final String imageUrl;
  int quantity;

  GridProduct({
    required this.name,
    required this.weight,
    required this.price,
    this.oldPrice,
    this.imageUrl = '',
    this.quantity = 0,
  });
}

// --- Mock Data ---
const List<String> subcategoryFilters = [
  'الكل',
  'طماطم',
  'خيار',
  'بطاطس',
  'بصل',
  'جزر',
  'فلفل',
  'كوسة',
  'باذنجان',
];

List<GridProduct> mockProducts = [
  GridProduct(name: 'طماطم', weight: '١ كجم', price: 15.0, oldPrice: 20.0),
  GridProduct(name: 'خيار', weight: '١ كجم', price: 12.0),
  GridProduct(name: 'بطاطس', weight: '١ كجم', price: 10.0, oldPrice: 14.0),
  GridProduct(name: 'بصل أحمر', weight: '١ كجم', price: 8.0),
  GridProduct(name: 'جزر', weight: '٥٠٠ جم', price: 7.0),
  GridProduct(name: 'فلفل أخضر', weight: '٢٥٠ جم', price: 5.0),
  GridProduct(name: 'كوسة', weight: '١ كجم', price: 11.0),
  GridProduct(name: 'باذنجان', weight: '١ كجم', price: 9.0),
  GridProduct(name: 'ليمون', weight: '٥٠٠ جم', price: 6.0),
  GridProduct(name: 'ثوم', weight: '٢٥٠ جم', price: 8.0),
  GridProduct(name: 'بصل أخضر', weight: 'حزمة', price: 3.0),
  GridProduct(name: 'نعناع', weight: 'حزمة', price: 2.5),
  GridProduct(name: 'كزبرة', weight: 'حزمة', price: 2.5),
  GridProduct(name: 'سبانخ', weight: '٢٥٠ جم', price: 5.0),
  GridProduct(name: 'ملوخية', weight: '٢٥٠ جم', price: 4.0),
  GridProduct(name: 'فاصوليا', weight: '٥٠٠ جم', price: 9.0),
];

enum SortOption { bestSelling, priceLow, priceHigh, newest }

extension SortOptionExtension on SortOption {
  String get label {
    switch (this) {
      case SortOption.bestSelling:
        return 'الأكثر مبيعاً';
      case SortOption.priceLow:
        return 'الأقل سعراً';
      case SortOption.priceHigh:
        return 'الأعلى سعراً';
      case SortOption.newest:
        return 'الأحدث';
    }
  }
}

// --- Main Screen ---
class ProductsGridScreen extends ConsumerStatefulWidget {
  final String categoryTitle;

  const ProductsGridScreen({super.key, this.categoryTitle = 'خضروات'});

  static String titleFromContext(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    return (extra is String && extra.isNotEmpty) ? extra : 'خضروات';
  }

  @override
  ConsumerState<ProductsGridScreen> createState() => _ProductsGridScreenState();
}

class _ProductsGridScreenState extends ConsumerState<ProductsGridScreen> {
  String _selectedSubcategory = 'الكل';
  SortOption _sortOption = SortOption.bestSelling;
  bool _isLoading = false;
  bool _showSortMenu = false;
  late String _categoryTitle;

  @override
  void initState() {
    super.initState();
    _categoryTitle = ProductsGridScreen.titleFromContext(context);
    _simulateLoading();
  }

  Future<void> _simulateLoading() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  List<GridProduct> get _filteredAndSortedProducts {
    // Filter
    var products = _selectedSubcategory == 'الكل'
        ? mockProducts
        : mockProducts.where((p) => p.name.contains(_selectedSubcategory)).toList();

    // Sort
    switch (_sortOption) {
      case SortOption.bestSelling:
        break;
      case SortOption.priceLow:
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHigh:
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.newest:
        break;
    }

    return products;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? _buildShimmerLoading()
          : Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                children: [
                  _buildHeader(),
                  _buildSubcategoryFilters(),
                  _buildProductCountAndSort(),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: _buildProductGrid(),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ============ HEADER ============
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            onPressed: () => context.pop(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              _categoryTitle,
              style: AppTextStyles.headlineMedium,
            ),
          ),
        ],
      ),
    );
  }

  // ============ SUBCATEGORY FILTERS ============
  Widget _buildSubcategoryFilters() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        itemCount: subcategoryFilters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = subcategoryFilters[index];
          final isSelected = _selectedSubcategory == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedSubcategory = filter),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.borderLight,
                ),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.white : AppColors.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============ PRODUCT COUNT + SORT BUTTON ============
  Widget _buildProductCountAndSort() {
    final count = _filteredAndSortedProducts.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
      child: Row(
        children: [
          Text(
            '$count منتج',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _showSortMenu = !_showSortMenu),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _sortOption.label,
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 12, color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _showSortMenu ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============ PRODUCT GRID ============
  Widget _buildProductGrid() {
    final products = _filteredAndSortedProducts;

    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_rounded, size: 64, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'لا توجد منتجات',
              style: AppTextStyles.headlineSmall,
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          physics: const AlwaysScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.72,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) => _buildProductCard(products[index]),
        ),
        // Sort overlay menu
        if (_showSortMenu) _buildSortOverlay(),
      ],
    );
  }

  Widget _buildProductCard(GridProduct product) {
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
                      // Quantity stepper
                      _buildQuantityStepper(product),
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

  Widget _buildQuantityStepper(GridProduct product) {
    if (product.quantity == 0) {
      return GestureDetector(
        onTap: () => setState(() => product.quantity = 1),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.add_rounded, color: AppColors.white, size: 20),
        ),
      );
    }

    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => setState(() {
              if (product.quantity > 0) product.quantity--;
            }),
            child: Container(
              width: 30,
              height: 32,
              alignment: Alignment.center,
              child: const Icon(Icons.remove_rounded, color: AppColors.white, size: 18),
            ),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 28),
            alignment: Alignment.center,
            child: Text(
              '${product.quantity}',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => product.quantity++),
            child: Container(
              width: 30,
              height: 32,
              alignment: Alignment.center,
              child: const Icon(Icons.add_rounded, color: AppColors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortOverlay() {
    return Stack(
      children: [
        // Dismiss layer
        GestureDetector(
          onTap: () => setState(() => _showSortMenu = false),
          child: Container(color: Colors.transparent),
        ),
        // Sort menu positioned at top-right
        Positioned(
          top: 0,
          left: 16,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            color: AppColors.white,
            child: Container(
              width: 180,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: SortOption.values.map((option) {
                  final isSelected = _sortOption == option;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _sortOption = option;
                        _showSortMenu = false;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary.withOpacity(0.08) : Colors.transparent,
                        borderRadius: option == SortOption.values.first
                            ? const BorderRadius.vertical(top: Radius.circular(12))
                            : option == SortOption.values.last
                                ? const BorderRadius.vertical(bottom: Radius.circular(12))
                                : null,
                      ),
                      child: Row(
                        children: [
                          if (isSelected)
                            const Icon(Icons.check_rounded, color: AppColors.primary, size: 18),
                          if (isSelected) const SizedBox(width: 8),
                          Text(
                            option.label,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _getProductEmoji(String name) {
    if (name.contains('طماطم')) return '\u{1F345}';
    if (name.contains('خيار')) return '\u{1F952}';
    if (name.contains('بطاطس')) return '\u{1F954}';
    if (name.contains('بصل')) return '\u{1F9C5}';
    if (name.contains('جزر')) return '\u{1F955}';
    if (name.contains('فلفل')) return '\u{1F336}';
    if (name.contains('كوسة')) return '\u{1F966}';
    if (name.contains('باذنجان')) return '\u{1F346}';
    if (name.contains('ليمون')) return '\u{1F34B}';
    if (name.contains('ثوم')) return '\u{1F9C4}';
    if (name.contains('نعناع')) return '\u{1F33F}';
    if (name.contains('كزبرة')) return '\u{1F33F}';
    if (name.contains('سبانخ')) return '\u{1F9C6}';
    if (name.contains('ملوخية')) return '\u{1F9C6}';
    if (name.contains('فاصوليا')) return '\u{1F95A}';
    return '\u{1F34E}';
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
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: Row(
                  children: [
                    Container(width: 40, height: 40, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                    const SizedBox(width: 12),
                    Container(width: 100, height: 24, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 36,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  itemCount: 5,
                  itemBuilder: (_, __) => Container(
                    width: 70,
                    height: 34,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    Container(width: 60, height: 16, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                    const Spacer(),
                    Container(width: 100, height: 30, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: 6,
                    itemBuilder: (_, __) => Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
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
