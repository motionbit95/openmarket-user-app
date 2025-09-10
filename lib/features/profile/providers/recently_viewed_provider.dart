import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/providers/auth_provider.dart';
import '../services/recently_viewed_service.dart';

// Recently Viewed Service Provider
final recentlyViewedServiceProvider = Provider<RecentlyViewedService>((ref) {
  return RecentlyViewedService();
});

// Recently Viewed Products Provider - 단순화하여 무한루프 방지
final recentlyViewedProductsProvider =
    FutureProvider.family<List<Product>, String?>((ref, userId) async {
      if (userId == null) {
        return [];
      }

      final service = ref.read(recentlyViewedServiceProvider);

      try {
        final recentlyViewedProducts = await service.getRecentlyViewedProducts(
          userId,
        );

        // RecentlyViewedProduct를 Product로 변환
        return recentlyViewedProducts
            .map(
              (item) => Product(
                id: item.productId,
                displayName: item.productName,
                brand: 'Unknown',
                categoryCode: item.categoryName ?? 'general',
                prices: ProductPrices(
                  id: '${item.productId}_price',
                  productId: item.productId,
                  originalPrice: item.originalPrice ?? item.price,
                  salePrice: item.price,
                  discountRate: item.hasDiscount
                      ? item.discountPercent.toDouble()
                      : 0.0,
                  flexzonePrice: item.price,
                ),
                images: item.imageUrl != null
                    ? [
                        ProductImage(
                          id: '${item.productId}_image',
                          productId: item.productId,
                          url: item.imageUrl!,
                          isMain: true,
                          sortOrder: 0,
                        ),
                      ]
                    : null,
                averageRating: 4.5,
                reviewCount: 128,
                likeCount: 45,
                orderCount: 89,
                saleStatus: item.isAvailable ? 'ON_SALE' : 'SOLD_OUT',
                displayStatus: 'DISPLAYED',
                createdAt: item.viewedAt,
                updatedAt: item.viewedAt,
                isFeatured: false,
                isNewProduct: false,
                isOnSale: item.hasDiscount,
                freeShipping: false,
              ),
            )
            .toList();
      } catch (e) {
        return [];
      }
    });

// Recently Viewed Count Provider
final recentlyViewedCountProvider = FutureProvider<int>((ref) async {
  final authState = ref.read(authProvider);
  final service = ref.read(recentlyViewedServiceProvider);

  if (authState.user?.id == null) {
    return 0;
  }

  try {
    return await service.getRecentlyViewedCount(authState.user!.id);
  } catch (e) {
    return 0;
  }
});

// Recently Viewed Notifier for state management
class RecentlyViewedNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    final authState = ref.read(authProvider);
    if (authState.user?.id == null) {
      return [];
    }

    // 직접 service를 호출해서 데이터 가져오기
    final service = ref.read(recentlyViewedServiceProvider);
    final recentlyViewedProducts = await service.getRecentlyViewedProducts(
      authState.user!.id,
    );

    // RecentlyViewedProduct를 Product로 변환
    return recentlyViewedProducts
        .map(
          (item) => Product(
            id: item.productId,
            displayName: item.productName,
            brand: 'Unknown',
            categoryCode: item.categoryName ?? 'general',
            prices: ProductPrices(
              id: '${item.productId}_price',
              productId: item.productId,
              originalPrice: item.originalPrice ?? item.price,
              salePrice: item.price,
              discountRate: item.hasDiscount
                  ? item.discountPercent.toDouble()
                  : 0.0,
              flexzonePrice: item.price,
            ),
            images: item.imageUrl != null
                ? [
                    ProductImage(
                      id: '${item.productId}_image',
                      productId: item.productId,
                      url: item.imageUrl!,
                      isMain: true,
                      sortOrder: 0,
                    ),
                  ]
                : null,
            averageRating: 4.5,
            reviewCount: 128,
            likeCount: 45,
            orderCount: 89,
            saleStatus: item.isAvailable ? 'ON_SALE' : 'SOLD_OUT',
            displayStatus: 'DISPLAYED',
            createdAt: item.viewedAt,
            updatedAt: item.viewedAt,
            isFeatured: false,
            isNewProduct: false,
            isOnSale: item.hasDiscount,
            freeShipping: false,
          ),
        )
        .toList();
  }

  Future<void> addProduct(
    String productId,
    String productName,
    double price, {
    double? originalPrice,
    String? imageUrl,
    String? categoryName,
    bool isAvailable = true,
  }) async {
    final authState = ref.read(authProvider);
    final service = ref.read(recentlyViewedServiceProvider);

    if (authState.user?.id == null) return;

    try {
      await service.addRecentlyViewedProduct(
        authState.user!.id,
        productId,
        productName,
        price,
        originalPrice: originalPrice,
        imageUrl: imageUrl,
        categoryName: categoryName,
        isAvailable: isAvailable,
      );

      // Refresh the notifier
      ref.invalidateSelf();
    } catch (e) {
      // Handle error silently for now
    }
  }

  Future<void> removeProduct(String productId) async {
    final authState = ref.read(authProvider);
    final service = ref.read(recentlyViewedServiceProvider);

    if (authState.user?.id == null) return;

    try {
      await service.removeRecentlyViewedProduct(authState.user!.id, productId);

      // Refresh the notifier
      ref.invalidateSelf();
    } catch (e) {
      // Handle error silently for now
    }
  }

  Future<void> clearAll() async {
    final authState = ref.read(authProvider);
    final service = ref.read(recentlyViewedServiceProvider);

    if (authState.user?.id == null) return;

    try {
      await service.clearRecentlyViewedProducts(authState.user!.id);

      // Refresh the notifier
      ref.invalidateSelf();
    } catch (e) {
      // Handle error silently for now
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final recentlyViewedNotifierProvider =
    AsyncNotifierProvider<RecentlyViewedNotifier, List<Product>>(() {
      return RecentlyViewedNotifier();
    });
