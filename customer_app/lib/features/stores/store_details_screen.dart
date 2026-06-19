import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';

// --- Data Models ---
class StoreProduct {
  final String name;
  final String weight;
  final double price;
  final double? oldPrice;
  final String imageUrl;

  const StoreProduct({
    required this.name,
    required this.weight,
    required this.price,
    this.oldPrice,
    this.imageUrl = '',
  });
}

// --- Mock Data ---
const List<String> categoryFilters = [
  'الكل',
  'خضروات',
  'فواكه',
  'ألبان',
  'مخبوزات',
  'لحوم',
  'مشروبات',
];

const List<StoreProduct> storeProducts = [
  StoreProduct(name: 'طماطم', weight: '١ كجم', price: 15.0, oldPrice: 20.0),
  StoreProduct(name: 'خيار', weight: '١ كجم', price: 12.0),
  StoreProduct(name: 'بطاطس', weight: '١ كجم', price: 10.0, oldPrice: 14.0),
  StoreProduct(name: 'بصل أحمر', weight: '١ كجم', price: 8.0),
  StoreProduct(name: 'جزر', weight: '٥٠٠ جم', price: 7.0),
  StoreProduct(name: 'فلفل أخضر', weight: '٢٥٠ جم', price: 5.0),
  StoreProduct(name: 'كوسة', weight: '١ كجم', price: 11.0),
  StoreProduct(name: 'باذنجان', weight: '١ كجم', price: 9.0),
  StoreProduct(name: 'ليمون', weight: '٥٠٠ جم', price: 6.0),
  StoreProduct(name: 'ثوم', weight: '٢٥٠ جم', price: 8.0),
];

// --- Main Screen ---
class StoreDetailsScreen extends ConsumerStatefulWidget {
  final String storeId;

  const StoreDetailsScreen({super.key, this.storeId = 'سوبر ماركت العز'});

  @override
  ConsumerState<StoreDetailsScreen> createState() => _StoreDetailsScreenState();
}

class _StoreDetailsScreenState extends ConsumerState<StoreDetailsScreen> {
  String _selectedCategory = 'الكل';
  bool _isFavorited = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _isLoading
            ? _buildShimmerLoading()
            : RefreshIndicator(
                onRefresh: _onRefresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    _buildHeroBanner(),
                    SliverToBoxAdapter(child: _buildCategoryFilters()),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.md),
                        child: Text('منتجات مقترحة', style: AppTextStyles.headlineSmall),
                      ),
                    ),
                    _buildProductGrid(),
                    const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
                  ],
                ),
              ),
      ),
    );
  }

  // ============ HERO BANNER ============
  Widget _buildHeroBanner() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: Stack(
            children: [
              // Decorative elements
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: -40,
                left: -20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              // Content
              Positioned(
                bottom: 24,
                right: 16,
                left: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.storeId,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: AppColors.starGold, size: 20),
                        const SizedBox(width: 4),
                        const Text(
                          '٤.٨',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(١٢٥٠ تقييم)',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            color: AppColors.white.withOpacity(0.85),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        const Icon(Icons.access_time_rounded, color: AppColors.white, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          '٢٠-٣٠ دقيقة',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            color: AppColors.white.withOpacity(0.85),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.motorcycle_rounded, color: AppColors.white, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'توصيل ١٥ ج.م',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Back button + favorite button
      leading: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: IconButton(
          icon: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textPrimary, size: 18),
          ),
          onPressed: () => context.pop(),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: IconButton(
            icon: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isFavorited ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                color: _isFavorited ? AppColors.error : AppColors.textMuted,
                size: 20,
              ),
            ),
            onPressed: () => setState(() => _isFavorited = !_isFavorited),
          ),
        ),
      ],
    );
  }

  // ============ CATEGORY FILTERS ============
  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        itemCount: categoryFilters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = categoryFilters[index];
          final isSelected = _selectedCategory == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = filter),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.borderLight,
                ),
                boxShadow: isSelected
                    ? []
                    : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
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

  // ============ PRODUCT GRID ============
  Widget _buildProductGrid() {
    final products = _selectedCategory == 'الكل'
        ? storeProducts
        : storeProducts.where((p) => p.name == categoryFilters[categoryFilters.indexOf(_selectedCategory)]).toList();

    if (products.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxxl),
          child: Center(
            child: Column(
              children: [
                const Icon(Icons.inventory_2_rounded, size: 48, color: AppColors.textMuted),
                const SizedBox(height: AppSpacing.md),
                Text('لا توجد منتجات', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.7,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildProductCard(products[index]),
          childCount: products.length,
        ),
      ),
    );
  }

  Widget _buildProductCard(StoreProduct product) {
    return Container(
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
          // Product details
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
                const SizedBox(height: 4),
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
    );
  }

  String _getProductEmoji(String name) {
    switch (name) {
      case 'طماطم':
        return '\u{1F345}';
      case 'خيار':
        return '\u{1F952}';
      case 'بطاطس':
        return '\u{1F954}';
      case 'بصل أحمر':
        return '\u{1F9C5}';
      case 'جزر':
        return '\u{1F955}';
      case 'فلفل أخضر':
        return '\u{1F336}';
      case 'كوسة':
        return '\u{1F966}';
      case 'باذنجان':
        return '\u{1F346}';
      case 'ليمون':
        return '\u{1F34B}';
      case 'ثوم':
        return '\u{1F9C4}';
      default:
        return '\u{1F34E}';
    }
  }

  // ============ SHIMMER LOADING ============
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: false,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: List.generate(4, (_) => Container(
                      width: 80,
                      height: 34,
                      margin: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    )),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Container(
                    width: 120,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: 4,
                    itemBuilder: (_, __) => Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
