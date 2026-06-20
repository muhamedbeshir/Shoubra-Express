import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_theme.dart';
import '../../data/models/store_model.dart';
import '../../providers/store_provider.dart';

// --- Filter Chips (keep as constants for UI filters) ---
const List<String> filterChips = [
  'الكل',
  'البقالة',
  'الفواكه',
  'اللحوم',
  'الألبان',
  'المشروبات',
];

// Generate a consistent color from the store name
Color _colorFromName(String name) {
  final hash = name.hashCode;
  final colors = [
    const Color(0xFF0F766E),
    const Color(0xFFF97316),
    const Color(0xFFEF4444),
    const Color(0xFF3B82F6),
    const Color(0xFF8B5CF6),
    const Color(0xFF10B981),
    const Color(0xFFEAB308),
    const Color(0xFFDC2626),
    const Color(0xFFD97706),
  ];
  return colors[hash.abs() % colors.length];
}

// --- Main Screen ---
class StoresListScreen extends ConsumerStatefulWidget {
  const StoresListScreen({super.key});

  @override
  ConsumerState<StoresListScreen> createState() => _StoresListScreenState();
}

class _StoresListScreenState extends ConsumerState<StoresListScreen> {
  String _selectedFilter = 'الكل';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(storeProvider.notifier).getStores();
    });
  }

  List<StoreModel> get _filteredStores {
    final storeState = ref.watch(storeProvider);
    final query = _searchController.text.trim().toLowerCase();
    return storeState.stores.where((store) {
      final matchesFilter = _selectedFilter == 'الكل' ||
          store.categories.any((c) => c == _selectedFilter);
      final matchesSearch = query.isEmpty || store.name.contains(query);
      return matchesFilter && matchesSearch;
    }).toList();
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
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchBar(),
              _buildFilterChips(),
              const SizedBox(height: AppSpacing.sm),
              Expanded(child: _buildBody()),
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
          Expanded(
            child: Text(
              'المتاجر',
              style: AppTextStyles.headlineMedium,
            ),
          ),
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
          hintText: 'ابحث عن متجر',
          hintTextDirection: TextDirection.rtl,
          hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 22),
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

  // ============ FILTER CHIPS ============
  Widget _buildFilterChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
        itemCount: filterChips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final chip = filterChips[index];
          final isSelected = _selectedFilter == chip;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = chip),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.borderLight,
                  width: 1,
                ),
              ),
              child: Text(
                chip,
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

  // ============ BODY ============
  Widget _buildBody() {
    final storeState = ref.watch(storeProvider);

    if (storeState.isLoading) return _buildShimmerLoading();
    if (storeState.error != null) return _buildErrorState();
    final stores = _filteredStores;
    if (stores.isEmpty) return _buildEmptyState();
    return RefreshIndicator(
      onRefresh: () => ref.read(storeProvider.notifier).getStores(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: stores.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) => _buildStoreCard(stores[index]),
      ),
    );
  }

  // ============ STORE CARD ============
  Widget _buildStoreCard(StoreModel store) {
    // Get initial letters for logo
    final words = store.name.split(' ');
    final initials = words.length >= 2
        ? '${words[0][0]}${words[1][0]}'
        : store.name.substring(0, store.name.length >= 2 ? 2 : 1);
    final brandColor = _colorFromName(store.name);
    final isFreeDelivery = store.deliveryFee == 0;

    return GestureDetector(
      onTap: () => context.push('/store-details/${store.id}'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: AppDecoration.cardShadow,
        child: Row(
          children: [
            // Brand logo initial
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: brandColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Store info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(store.name, style: AppTextStyles.titleMedium),
                  const SizedBox(height: 4),
                  // Rating row
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.starGold, size: 18),
                      const SizedBox(width: 2),
                      Text(
                        store.rating.toStringAsFixed(1),
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 4),
                      const SizedBox(width: AppSpacing.md),
                      const Icon(Icons.access_time_rounded, color: AppColors.textMuted, size: 16),
                      const SizedBox(width: 2),
                      Text(store.deliveryTime, style: AppTextStyles.caption),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Delivery fee row
                  Row(
                    children: [
                      if (isFreeDelivery)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'توصيل مجاني',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondary,
                            ),
                          ),
                        )
                      else
                        Row(
                          children: [
                            const Icon(Icons.motorcycle_rounded, color: AppColors.textMuted, size: 16),
                            const SizedBox(width: 2),
                            Text(
                              'توصيل ${store.deliveryFee.toStringAsFixed(0)} ج.م',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Arrow
            const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 16),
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
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: 5,
        itemBuilder: (_, _) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Container(
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  // ============ ERROR STATE ============
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 64, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'حدث خطأ في تحميل المتاجر',
              style: AppTextStyles.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            ElevatedButton.icon(
              onPressed: () => ref.read(storeProvider.notifier).getStores(refresh: true),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ EMPTY STATE ============
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.store_mall_directory_rounded, size: 64, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'لا توجد متاجر مطابقة',
              style: AppTextStyles.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'لم نجد متاجر تطابق بحثك، حاول بكلمة مختلفة',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
