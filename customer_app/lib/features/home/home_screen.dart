import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';
import '../../data/models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/store_provider.dart';

// --- Static UI Models ---
class PromoBanner {
  final String emoji;
  final String title;
  final String subtitle;
  final String buttonText;

  const PromoBanner({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.buttonText,
  });
}

class CategoryChip {
  final String emoji;
  final String name;

  const CategoryChip({required this.emoji, required this.name});
}

class CategoryCard {
  final String emoji;
  final String name;
  final Color color1;
  final Color color2;

  const CategoryCard({
    required this.emoji,
    required this.name,
    required this.color1,
    required this.color2,
  });
}

// --- Static Mock Data (UI-only) ---
const List<PromoBanner> promoBanners = [
  PromoBanner(
    emoji: '\u{1F69A}',
    title: 'توصيل مجاني',
    subtitle: 'للطلبات فوق ١٠٠ ج.م.',
    buttonText: 'تسوق الآن',
  ),
  PromoBanner(
    emoji: '\u{1F389}',
    title: 'أول طلب لك',
    subtitle: 'مجاني تمامًا',
    buttonText: 'اطلب الآن',
  ),
  PromoBanner(
    emoji: '\u{1F31F}',
    title: 'خصم ٢٠٪',
    subtitle: 'على أول طلب عبر التطبيق',
    buttonText: 'استفد الآن',
  ),
];

const List<CategoryChip> quickCategories = [
  CategoryChip(emoji: '\u{1F955}', name: 'خضروات'),
  CategoryChip(emoji: '\u{1F34C}', name: 'فواكه'),
  CategoryChip(emoji: '\u{1F95A}', name: 'ألبان'),
  CategoryChip(emoji: '\u{1F956}', name: 'مخبوزات'),
  CategoryChip(emoji: '\u{1F969}', name: 'لحوم'),
  CategoryChip(emoji: '\u{1F964}', name: 'مشروبات'),
  CategoryChip(emoji: '\u{1F9FC}', name: 'منظفات'),
];

const List<CategoryCard> shopCategories = [
  CategoryCard(emoji: '\u{1F955}', name: 'خضروات', color1: Color(0xFF22C55E), color2: Color(0xFF4ADE80)),
  CategoryCard(emoji: '\u{1F34C}', name: 'فواكه', color1: Color(0xFFF97316), color2: Color(0xFFFB923C)),
  CategoryCard(emoji: '\u{1F969}', name: 'لحوم', color1: Color(0xFFEF4444), color2: Color(0xFFF87171)),
  CategoryCard(emoji: '\u{1F95A}', name: 'ألبان', color1: Color(0xFF3B82F6), color2: Color(0xFF60A5FA)),
  CategoryCard(emoji: '\u{1F956}', name: 'مخبوزات', color1: Color(0xFFEAB308), color2: Color(0xFFFACC15)),
  CategoryCard(emoji: '\u{1F964}', name: 'مشروبات', color1: Color(0xFF0F766E), color2: Color(0xFF10B981)),
];

// --- Main Screen ---
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentCarouselIndex = 0;
  final GlobalKey<RefreshIndicatorState> _refreshKey = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productProvider.notifier).getProducts();
      ref.read(storeProvider.notifier).getStores();
    });
  }

  Future<void> _onRefresh() async {
    await ref.read(productProvider.notifier).getProducts(refresh: true);
    await ref.read(storeProvider.notifier).getStores(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final storeState = ref.watch(storeProvider);
    final isLoading = productState.isLoading || storeState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: (productState.products.isEmpty && storeState.stores.isEmpty && isLoading)
          ? _buildShimmerLoading()
          : _buildBody(),
    );
  }

  // ============ SHIMMER LOADING ============
  Widget _buildShimmerLoading() {
    return SafeArea(
      child: Shimmer.fromColors(
        baseColor: AppColors.shimmerBase,
        highlightColor: AppColors.shimmerHighlight,
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header shimmer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(width: 200, height: 20, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                  Container(width: 40, height: 40, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              // Search bar shimmer
              Container(height: 48, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12))),
              const SizedBox(height: AppSpacing.xl),
              // Carousel shimmer
              Container(height: 160, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
              const SizedBox(height: AppSpacing.xxl),
              // Category chips shimmer
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 6,
                  itemBuilder: (_, _) => const Padding(
                    padding: EdgeInsets.only(left: 12),
                    child: Column(
                      children: [
                        CircleAvatar(radius: 28, backgroundColor: Colors.white),
                        SizedBox(height: 6),
                        SizedBox(width: 50, height: 10, child: DecoratedBox(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.all(Radius.circular(2))))),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              // Section title shimmer
              Container(width: 120, height: 18, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: AppSpacing.md),
              // Product cards shimmer
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 4,
                  itemBuilder: (_, _) => Container(
                    width: 150,
                    margin: const EdgeInsets.only(left: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============ MAIN BODY ============
  Widget _buildBody() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: RefreshIndicator(
          key: _refreshKey,
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusBar(),
                _buildHeader(),
                const SizedBox(height: AppSpacing.lg),
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.xl),
                _buildPromoCarousel(),
                const SizedBox(height: AppSpacing.xxl),
                _buildQuickCategories(),
                const SizedBox(height: AppSpacing.xxl),
                _buildDealsSection(),
                const SizedBox(height: AppSpacing.xxl),
                _buildShopByCategory(),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============ STATUS BAR AREA ============
  Widget _buildStatusBar() {
    return Container(
      height: MediaQuery.of(context).padding.top,
      color: AppColors.primary,
    );
  }

  // ============ HEADER ============
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.md, left: AppSpacing.lg, right: AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Location
              Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: AppColors.white, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'توصيل إلى',
                              style: AppTextStyles.caption.copyWith(color: AppColors.white.withValues(alpha: 0.8)),
                            ),
                            Text(
                              'شبرا الخيمة، المطرية',
                              style: AppTextStyles.titleSmall.copyWith(color: AppColors.white),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.white, size: 20),
                    ],
                  ),
                ),
              ),
              // Notification bell
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_rounded, color: AppColors.white),
                    onPressed: () {},
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text('3', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  // ============ SEARCH BAR ============
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: GestureDetector(
        onTap: () => context.push('/search'),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'ابحث عن منتج...',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.tune_rounded, color: AppColors.primary, size: 16),
                    SizedBox(width: 4),
                    Text('فلتر', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============ PROMO CAROUSEL ============
  Widget _buildPromoCarousel() {
    return Column(
      children: [
        CarouselSlider(
          items: promoBanners.map((banner) => _buildPromoCard(banner)).toList(),
          options: CarouselOptions(
            height: 160,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            enlargeCenterPage: true,
            enlargeFactor: 0.3,
            viewportFraction: 0.85,
            onPageChanged: (index, _) => setState(() => _currentCarouselIndex = index),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Dots indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: promoBanners.asMap().entries.map((entry) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _currentCarouselIndex == entry.key ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentCarouselIndex == entry.key ? AppColors.primary : AppColors.primary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPromoCard(PromoBanner banner) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF0F766E), const Color(0xFF0D9488)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -10,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        banner.title,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        banner.subtitle,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          color: AppColors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          banner.buttonText,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Text(
                  banner.emoji,
                  style: const TextStyle(fontSize: 56),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============ QUICK CATEGORIES ============
  Widget _buildQuickCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            'أقسام سريعة',
            style: AppTextStyles.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: quickCategories.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final cat = quickCategories[index];
              return GestureDetector(
                onTap: () => context.push('/categories', extra: cat.name),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(cat.emoji, style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(cat.name, style: AppTextStyles.caption.copyWith(fontSize: 12, color: AppColors.textPrimary)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ============ DEALS SECTION ============
  Widget _buildDealsSection() {
    final productState = ref.watch(productProvider);
    final dealProducts = productState.products
        .where((p) => p.oldPrice != null && p.oldPrice! > p.price)
        .take(10)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Text('أفضل العروض', style: AppTextStyles.headlineSmall),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Row(
                  children: [
                    Text('عرض الكل', style: TextStyle(color: AppColors.primary, fontFamily: 'Cairo')),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (dealProducts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              'لا توجد عروض حالياً',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
            ),
          )
        else
          SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: dealProducts.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) => _buildDealCard(dealProducts[index]),
            ),
          ),
      ],
    );
  }

  Widget _buildDealCard(ProductModel product) {
    final discountPercent = product.discountPercentage ?? 0;

    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        width: 155,
        decoration: AppDecoration.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with discount badge
            Stack(
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Center(
                    child: Text(
                      _getProductEmoji(product.name),
                      style: const TextStyle(fontSize: 42),
                    ),
                  ),
                ),
                if (discountPercent > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.discountRed,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '%-$discountPercent',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
              ],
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
    if (name.contains('جبن')) return '\u{1F9C0}';
    if (name.contains('لبن')) return '\u{1F95B}';
    if (name.contains('فرخ') || name.contains('دجاج')) return '\u{1F414}';
    if (name.contains('عيش')) return '\u{1F956}';
    if (name.contains('خيار')) return '\u{1F952}';
    if (name.contains('بطاطس')) return '\u{1F954}';
    if (name.contains('بصل')) return '\u{1F9C5}';
    return '\u{1F4E6}';
  }

  // ============ SHOP BY CATEGORY ============
  Widget _buildShopByCategory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Text('تسوق حسب الفئة', style: AppTextStyles.headlineSmall),
              const Spacer(),
              TextButton(
                onPressed: () => context.push('/categories'),
                child: const Row(
                  children: [
                    Text('عرض الكل', style: TextStyle(color: AppColors.primary, fontFamily: 'Cairo')),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: shopCategories.length,
            itemBuilder: (context, index) => _buildCategoryGridCard(shopCategories[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGridCard(CategoryCard category) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [category.color1, category.color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push('/products', extra: category.name),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(category.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    category.name,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.white, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
