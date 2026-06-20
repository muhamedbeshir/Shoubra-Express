import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';
import '../../data/models/product_model.dart';
import '../../providers/product_provider.dart';

// --- Main Screen ---
class ProductDetailsScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailsScreen({super.key, this.productId = '1'});

  @override
  ConsumerState<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  final int _currentImageIndex = 0;
  int _quantity = 1;
  String _selectedSize = '١ كجم';
  bool _isExpanded = false;

  final List<String> _sizeOptions = ['١ كجم', '٢ كجم', '٥ كجم'];

  @override
  void initState() {
    super.initState();
    final productId = int.tryParse(widget.productId);
    if (productId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(productProvider.notifier).getProduct(productId);
        // Also fetch related products from the same category
        ref.read(productProvider.notifier).getProducts();
      });
    }
  }

  double get _currentPrice {
    final product = ref.watch(productProvider).selectedProduct;
    if (product == null) return 0.0;
    switch (_selectedSize) {
      case '١ كجم':
        return product.price;
      case '٢ كجم':
        return product.price * 1.8;
      case '٥ كجم':
        return product.price * 4;
      default:
        return product.price;
    }
  }

  double get _oldPrice {
    final product = ref.watch(productProvider).selectedProduct;
    if (product?.oldPrice == null) return 0.0;
    switch (_selectedSize) {
      case '١ كجم':
        return product!.oldPrice!;
      case '٢ كجم':
        return product!.oldPrice! * 1.8;
      case '٥ كجم':
        return product!.oldPrice! * 4;
      default:
        return product!.oldPrice!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final product = productState.selectedProduct;
    final isLoading = productState.isLoading && product == null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: isLoading
          ? _buildShimmerLoading()
          : Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildImageGallery(product),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildProductInfo(product),
                                const SizedBox(height: AppSpacing.lg),
                                _buildSizeSelector(),
                                const SizedBox(height: AppSpacing.xl),
                                _buildQuantitySelector(),
                                const SizedBox(height: AppSpacing.xl),
                                _buildDescription(product),
                                const SizedBox(height: AppSpacing.xxl),
                                _buildSimilarProducts(productState.products, product),
                                const SizedBox(height: AppSpacing.xxxl),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildBottomBar(product),
                ],
              ),
            ),
    );
  }

  // ============ IMAGE GALLERY ============
  Widget _buildImageGallery(ProductModel? product) {
    final productName = product?.name ?? widget.productId;
    final emoji = _getProductEmoji(productName);
    final imageUrls = [emoji, emoji, emoji];

    return Stack(
      children: [
        // Image
        Container(
          height: 320,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFFF1F5F9),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
          ),
          child: Center(
            child: Text(
              imageUrls[_currentImageIndex],
              style: const TextStyle(fontSize: 100),
            ),
          ),
        ),
        // Image dots indicator
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(imageUrls.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentImageIndex == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentImageIndex == index ? AppColors.primary : AppColors.primary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
        // Back button
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          right: 16,
          child: GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textPrimary, size: 18),
            ),
          ),
        ),
        // Share button
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.share_rounded, color: AppColors.textPrimary, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  // ============ PRODUCT INFO ============
  Widget _buildProductInfo(ProductModel? product) {
    final productName = product?.name ?? widget.productId;
    final price = _currentPrice;
    final oldPrice = _oldPrice;
    final hasDiscount = oldPrice > 0 && oldPrice > price;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.xl),
        // Product name
        Text(
          productName,
          style: AppTextStyles.headlineLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        // Subtitle
        Text(
          product?.description.isNotEmpty == true ? product!.description : 'منتج طازج - جودة عالية',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.md),
        // Rating row
        Row(
          children: [
            const Icon(Icons.star_rounded, color: AppColors.starGold, size: 22),
            const SizedBox(width: 4),
            Text(
              (product?.rating ?? 0.0).toStringAsFixed(1),
              style: AppTextStyles.titleSmall,
            ),
            const SizedBox(width: 4),
            Text(
              '(${(product?.ratingsCount ?? 0).toString()} تقييم)',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // Price row
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${price.toStringAsFixed(0)} ج.م',
              style: AppTextStyles.priceLarge,
            ),
            if (hasDiscount) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${oldPrice.toStringAsFixed(0)} ج.م',
                style: AppTextStyles.priceOld.copyWith(fontSize: 16),
              ),
            ],
            const SizedBox(width: AppSpacing.sm),
            Text(
              '/ $_selectedSize',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
        if (hasDiscount) ...[
          const SizedBox(height: AppSpacing.sm),
          // Savings badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'وفر ${(oldPrice - price).toStringAsFixed(0)} ج.م',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ============ SIZE SELECTOR ============
  Widget _buildSizeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'اختر الحجم',
          style: AppTextStyles.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: _sizeOptions.map((size) {
            final isSelected = _selectedSize == size;
            return GestureDetector(
              onTap: () => setState(() => _selectedSize = size),
              child: Container(
                margin: const EdgeInsets.only(left: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.borderLight,
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))]
                      : [],
                ),
                child: Text(
                  size,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppColors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ============ QUANTITY SELECTOR ============
  Widget _buildQuantitySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'الكمية',
            style: AppTextStyles.titleSmall,
          ),
          Row(
            children: [
              // Minus
              GestureDetector(
                onTap: () {
                  if (_quantity > 1) setState(() => _quantity--);
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _quantity > 1 ? AppColors.primary : AppColors.borderLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.remove_rounded, color: AppColors.white, size: 20),
                ),
              ),
              // Quantity
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '$_quantity',
                  style: AppTextStyles.headlineSmall.copyWith(fontSize: 20),
                ),
              ),
              // Plus
              GestureDetector(
                onTap: () => setState(() => _quantity++),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add_rounded, color: AppColors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============ DESCRIPTION ============
  Widget _buildDescription(ProductModel? product) {
    final description = product?.description ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Row(
            children: [
              Text(
                'تفاصيل المنتج',
                style: AppTextStyles.titleMedium,
              ),
              const Spacer(),
              Icon(
                _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Text(
            description.isNotEmpty
                ? description
                : 'منتج طازج وممتاز، تم اختياره بعناية من أفضل المصادر. يتميز بالجودة العالية والطعم اللذيذ.',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, height: 1.6),
          ),
          crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
      ],
    );
  }

  // ============ SIMILAR PRODUCTS ============
  Widget _buildSimilarProducts(List<ProductModel> allProducts, ProductModel? currentProduct) {
    // Filter out current product to show similar ones
    final similar = allProducts
        .where((p) => currentProduct == null || p.id != currentProduct.id)
        .take(6)
        .toList();

    if (similar.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'منتجات مشابهة',
          style: AppTextStyles.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: similar.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final product = similar[index];
              return GestureDetector(
                onTap: () => context.push('/product/${product.id}'),
                child: Container(
                  width: 130,
                  decoration: AppDecoration.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                          ),
                          child: Center(
                            child: Text(_getProductEmoji(product.name), style: const TextStyle(fontSize: 36)),
                          ),
                        ),
                      ),
                      // Details
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: AppTextStyles.titleSmall.copyWith(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(product.unit, style: AppTextStyles.caption),
                            const SizedBox(height: 4),
                            Text(
                              '${product.price.toStringAsFixed(0)} ج.م',
                              style: AppTextStyles.priceMedium.copyWith(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
    return '\u{1F34E}';
  }

  // ============ BOTTOM BAR ============
  Widget _buildBottomBar(ProductModel? product) {
    final total = _currentPrice * _quantity;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              // Total
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'المجموع',
                    style: AppTextStyles.caption.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${total.toStringAsFixed(0)} ج.م',
                    style: AppTextStyles.priceLarge,
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.lg),
              // Add to cart button
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'تمت إضافة $_quantity ${product?.name ?? widget.productId} إلى السلة',
                          textAlign: TextAlign.right,
                        ),
                        backgroundColor: AppColors.primary,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_rounded, color: AppColors.white, size: 20),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'أضف إلى السلة',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ],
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

  // ============ SHIMMER LOADING ============
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 320,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 28, width: 150, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                      const SizedBox(height: 8),
                      Container(height: 16, width: 200, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                      const SizedBox(height: 12),
                      Container(height: 18, width: 120, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(height: 32, width: 80, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                          const SizedBox(width: 12),
                          Container(height: 32, width: 80, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(height: 48, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12))),
                      const SizedBox(height: 20),
                      Container(height: 18, width: 120, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                      const SizedBox(height: 8),
                      Container(height: 60, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
