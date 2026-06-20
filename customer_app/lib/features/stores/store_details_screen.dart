import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';
import '../../data/models/product_model.dart';
import '../../data/models/store_model.dart';
import '../../providers/store_provider.dart';
import '../../providers/product_provider.dart';

// --- Filter Chips (keep as constants for UI) ---
const List<String> categoryFilters = [
  'الكل',
  'خضروات',
  'فواكه',
  'ألبان',
  'مخبوزات',
  'لحوم',
  'مشروبات',
];

// --- Main Screen ---
class StoreDetailsScreen extends ConsumerStatefulWidget {
  final String storeId;

  const StoreDetailsScreen({super.key, this.storeId = '1'});

  @override
  ConsumerState<StoreDetailsScreen> createState() => _StoreDetailsScreenState();
}

class _StoreDetailsScreenState extends ConsumerState<StoreDetailsScreen> {
  String _selectedCategory = 'الكل';
  bool _isFavorited = false;

  @override
  void initState() {
    super.initState();
    final storeId = int.tryParse(widget.storeId);
    if (storeId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(storeProvider.notifier).getStore(storeId);
        ref.read(productProvider.notifier).getProducts(storeId: storeId);
      });
    }
  }

  Future<void> _onRefresh() async {
    final storeId = int.tryParse(widget.storeId);
    if (storeId != null) {
      await ref.read(storeProvider.notifier).getStore(storeId);
      await ref.read(productProvider.notifier).getProducts(storeId: storeId, refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(storeProvider);
    final productState = ref.watch(productProvider);
    final isLoading = storeState.isLoading || productState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: isLoading
            ? _buildShimmerLoading()
            : RefreshIndicator(
                onRefresh: _onRefresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    _buildHeroBanner(storeState.selectedStore),
                    SliverToBoxAdapter(child: _buildCategoryFilters()),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.md),
                        child: Text('منتجات مقترحة', style: AppTextStyles.headlineSmall),
                      ),
                    ),
                    _buildProductGrid(productState.products),
                    const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
                  ],
                ),
              ),
      ),
    );
  }

  // ============ HERO BANNER ============
  Widget _buildHeroBanner(StoreModel? store) {
    final storeName = store?.name ?? 'المتجر';
    final storeRating = store?.rating ?? 0.0;
    final storeDeliveryTime = store?.deliveryTime ?? '';
    final storeDeliveryFee = store?.deliveryFee ?? 0.0;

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
                    color: Colors.white.withValues(alpha: 0.05),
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
                    color: Colors.white.withValues(alpha: 0.05),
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
                      storeName,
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
                        Text(
                          storeRating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        const Icon(Icons.access_time_rounded, color: AppColors.white, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          storeDeliveryTime,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.motorcycle_rounded, color: AppColors.white, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                storeDeliveryFee == 0 ? 'توصيل مجاني' : 'توصيل ${storeDeliveryFee.toStringAsFixed(0)} ج.م',
                                style: const TextStyle(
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
        separatorBuilder: (_, _) => const SizedBox(width: 8),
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
                    : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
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
  Widget _buildProductGrid(List<ProductModel> products) {
    final filteredProducts = _selectedCategory == 'الكل'
        ? products
        : products.where((p) => p.name.contains(_selectedCategory)).toList();

    if (filteredProducts.isEmpty) {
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
          (context, index) => _buildProductCard(filteredProducts[index]),
          childCount: filteredProducts.length,
        ),
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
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
                Text(product.unit, style: AppTextStyles.caption),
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
    return '\u{1F34E}';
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
                    itemBuilder: (_, _) => Container(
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
