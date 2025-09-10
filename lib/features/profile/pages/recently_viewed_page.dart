import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/models/product_model.dart';
import '../providers/recently_viewed_provider.dart';
import '../../../shared/widgets/loading_indicator.dart';

class RecentlyViewedPage extends ConsumerStatefulWidget {
  const RecentlyViewedPage({super.key});

  @override
  ConsumerState<RecentlyViewedPage> createState() => _RecentlyViewedPageState();
}

class _RecentlyViewedPageState extends ConsumerState<RecentlyViewedPage> {
  Future<void> _removeProduct(String productId) async {
    final notifier = ref.read(recentlyViewedNotifierProvider.notifier);
    await notifier.removeProduct(productId);
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('전체 삭제'),
        content: const Text('최근 본 상품을 모두 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final notifier = ref.read(recentlyViewedNotifierProvider.notifier);
      await notifier.clearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final recentlyViewedAsync = ref.watch(recentlyViewedNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('최근 본 상품'),
        centerTitle: true,
        actions: [
          recentlyViewedAsync.whenOrNull(
                data: (products) => products.isNotEmpty
                    ? TextButton(
                        onPressed: _clearAll,
                        child: const Text('전체삭제'),
                      )
                    : null,
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: recentlyViewedAsync.when(
        data: (products) => _buildProductList(products),
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, stackTrace) => _buildErrorState(),
      ),
    );
  }

  Widget _buildProductList(List<Product> products) {
    if (products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              '최근 본 상품이 없습니다',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final notifier = ref.read(recentlyViewedNotifierProvider.notifier);
        await notifier.refresh();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 화면 너비에 따라 열 개수 결정
          int crossAxisCount;
          double childAspectRatio;

          if (constraints.maxWidth > 1200) {
            crossAxisCount = 6; // 데스크탑 대형
            childAspectRatio = 0.8;
          } else if (constraints.maxWidth > 800) {
            crossAxisCount = 4; // 데스크탑/태블릿
            childAspectRatio = 0.75;
          } else if (constraints.maxWidth > 600) {
            crossAxisCount = 3; // 태블릿
            childAspectRatio = 0.7;
          } else {
            crossAxisCount = 2; // 모바일
            childAspectRatio = 0.75;
          }

          return GridView.builder(
            padding: EdgeInsets.all(constraints.maxWidth > 600 ? 16 : 12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: constraints.maxWidth > 600 ? 16 : 12,
              mainAxisSpacing: constraints.maxWidth > 600 ? 16 : 12,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return _buildProductGridCard(product);
            },
          );
        },
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('최근 본 상품을 불러오는데 실패했습니다.'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final notifier = ref.read(
                recentlyViewedNotifierProvider.notifier,
              );
              notifier.refresh();
            },
            child: const Text('다시 시도'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGridCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          context.push('/product/${product.id}');
        },
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지와 삭제 버튼
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      child: product.mainImage != null
                          ? Image.network(
                              product.mainImage!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[100],
                                  child: Icon(
                                    Icons.image,
                                    color: Colors.grey[400],
                                    size: 32,
                                  ),
                                );
                              },
                            )
                          : Container(
                              color: Colors.grey[100],
                              child: Icon(
                                Icons.image,
                                color: Colors.grey[400],
                                size: 32,
                              ),
                            ),
                    ),
                  ),
                  // 삭제 버튼
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => _removeProduct(product.id),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                  // 품절 표시
                  if (!product.isAvailable)
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Text(
                          '품절',
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // 상품 정보
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 상품명
                    Text(
                      product.displayName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    const Spacer(),
                    // 가격 정보
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (product.hasDiscount) ...[
                          Row(
                            children: [
                              if (product.formattedDiscountRate != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Text(
                                    product.formattedDiscountRate!,
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  product.formattedPrice,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey[500],
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                        ],
                        Text(
                          product.formattedFinalPrice,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
