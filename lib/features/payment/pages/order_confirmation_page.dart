import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/payment_provider.dart';
import '../../../shared/models/cart_model.dart';
import '../../../shared/services/cart_service.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/payment_models.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/address_selection_card.dart';
import '../widgets/coupon_selection_card.dart';
import '../widgets/delivery_memo_input.dart';
import 'payment_method_page.dart';

class OrderConfirmationPage extends StatefulWidget {
  final List<String>? cartItemIds;
  final String? productId;
  final String? skuId;
  final int? quantity;

  const OrderConfirmationPage({
    super.key,
    this.cartItemIds,
    this.productId,
    this.skuId,
    this.quantity,
  });

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage> {
  Cart? _currentCart;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    // 수정된 사용자 ID - 백엔드와 일치하도록 변경
    const userId = '1';

    // 장바구니에서 온 경우, 카트 데이터를 먼저 불러와서 실제 상품 정보 표시
    if (widget.cartItemIds != null && widget.cartItemIds!.isNotEmpty) {
      // 카트 데이터 먼저 로드하여 실제 상품 정보 표시
      await _loadCartData();
    }

    // 배송지와 쿠폰 정보 로드
    await Future.wait([
      paymentProvider.loadAddresses(userId),
      paymentProvider.loadAvailableCoupons(userId),
    ]);
  }

  Future<void> _loadCartData() async {
    try {
      // CartService를 직접 사용하여 서버에서 카트 데이터 불러오기
      final cartService = CartService(ApiClient());
      final cart = await cartService.getServerCart();
      setState(() {
        _currentCart = cart;
      });
      if (kDebugMode) print('카트 데이터 로드 성공: ${cart.items.length}개 항목');
    } catch (e) {
      if (kDebugMode) print('카트 데이터 로드 실패: $e');
      // 실패시 로컬 카트 시도
      try {
        final cartService = CartService(ApiClient());
        final cart = await cartService.getLocalCart();
        setState(() {
          _currentCart = cart;
        });
      if (kDebugMode) print('로컬 카트 로드 성공: ${cart.items.length}개 항목');
      } catch (localError) {
      if (kDebugMode) print('로컬 카트 로드도 실패: $localError');
      }
    }
  }

  Future<void> _createOrder() async {
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    // 수정된 사용자 ID - 백엔드와 일치하도록 변경
    const userId = '1';

    if (paymentProvider.selectedAddress == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('배송지를 선택해주세요.')));
      return;
    }

    try {
      if (widget.cartItemIds != null) {
        // 장바구니에서 주문 생성
        await paymentProvider.createOrderFromCart(
          cartItemIds: widget.cartItemIds!,
          addressId: paymentProvider.selectedAddress!['id'].toString(),
          deliveryMemo: paymentProvider.deliveryMemo,
          couponId: paymentProvider.selectedCoupon?['id']?.toString(),
        );
      } else if (widget.productId != null && widget.quantity != null) {
        // 바로 주문 생성
        await paymentProvider.createDirectOrder(
          productId: widget.productId!,
          skuId: widget.skuId,
          quantity: widget.quantity!,
          addressId: paymentProvider.selectedAddress!['id'].toString(),
          deliveryMemo: paymentProvider.deliveryMemo,
          couponId: paymentProvider.selectedCoupon?['id']?.toString(),
        );
      }

      if (paymentProvider.error == null &&
          paymentProvider.currentOrder != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const PaymentMethodPage()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('주문 생성 실패: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('주문확인', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, child) {
          if (paymentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (paymentProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(paymentProvider.error!),
                  ElevatedButton(
                    onPressed: _loadInitialData,
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 배송지 선택
                AddressSelectionCard(
                  addresses: paymentProvider.addresses,
                  selectedAddress: paymentProvider.selectedAddress,
                  onAddressSelected: paymentProvider.selectAddress,
                ),

                const SizedBox(height: 16),

                // 주문 상품 정보
                Consumer<PaymentProvider>(
                  builder: (context, paymentProvider, child) {
                    if (paymentProvider.currentOrder != null) {
                      return _buildActualOrderItems(
                        paymentProvider.currentOrder!,
                      );
                    } else if (widget.cartItemIds != null &&
                        _currentCart != null &&
                        _currentCart!.isNotEmpty) {
                      // 장바구니 데이터가 있는 경우 실제 상품 정보 표시
                      return _buildCartItemsFromCart(_currentCart!);
                    } else {
                      return _buildOrderItemsPreview();
                    }
                  },
                ),

                const SizedBox(height: 16),

                // 쿠폰 선택
                CouponSelectionCard(
                  availableCoupons: paymentProvider.availableCoupons,
                  selectedCoupon: paymentProvider.selectedCoupon,
                  onCouponSelected: paymentProvider.toggleCoupon,
                ),

                const SizedBox(height: 16),

                // 배송 메모
                DeliveryMemoInput(
                  memo: paymentProvider.deliveryMemo,
                  onMemoChanged: paymentProvider.setDeliveryMemo,
                ),

                const SizedBox(height: 24),

                // 주문 요약
                Consumer<PaymentProvider>(
                  builder: (context, paymentProvider, child) {
                    if (paymentProvider.currentOrder != null) {
                      return _buildActualOrderSummary(paymentProvider);
                    } else if (widget.cartItemIds != null &&
                        _currentCart != null &&
                        _currentCart!.isNotEmpty) {
                      // 장바구니 데이터가 있는 경우 실제 금액 계산하여 표시
                      return _buildCartSummaryFromCart(
                        _currentCart!,
                        paymentProvider,
                      );
                    } else {
                      return _buildOrderSummaryPreview(paymentProvider);
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, child) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed:
                  paymentProvider.isLoading ||
                      paymentProvider.selectedAddress == null
                  ? null
                  : _createOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: paymentProvider.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : const Text(
                      '결제하기',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderItemsPreview() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '주문 상품',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // 장바구니 상품들
            if (widget.cartItemIds != null) ...[
              ...widget.cartItemIds!.asMap().entries.map((entry) {
                final index = entry.key;
                final itemId = entry.value;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < widget.cartItemIds!.length - 1 ? 16 : 0,
                  ),
                  child: _buildCartItemPreview(itemId, index),
                );
              }),
            ]
            // 직접 주문 상품
            else if (widget.productId != null) ...[
              _buildDirectOrderPreview(),
            ]
            // 상품 정보 없음
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 32,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '주문 상품 정보가 없습니다',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCartItemPreview(String itemId, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // 상품 이미지 플레이스홀더
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.grey[100]!, Colors.grey[200]!],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.grey[500],
                  size: 28,
                ),
                const SizedBox(height: 2),
                Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // 상품 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '장바구니',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '선택상품 ${index + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'ID: ${itemId.length > 10 ? '${itemId.substring(0, 10)}...' : itemId}',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 14, color: Colors.blue[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '상세 정보는 주문 생성 후 표시됩니다',
                        style: TextStyle(
                          color: Colors.blue[600],
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 상태 및 가격 정보
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Text(
                  '준비중',
                  style: TextStyle(
                    color: Colors.orange[700],
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '수량: 계산중',
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                '금액: 계산중',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDirectOrderPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // 상품 이미지 플레이스홀더
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor.withValues(alpha: 0.1),
                  AppTheme.primaryColor.withValues(alpha: 0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
                const SizedBox(height: 2),
                Text(
                  '직접주문',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // 상품 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '직접 주문 상품',
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  '상품 ID: ${widget.productId}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                if (widget.skuId != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'SKU ID: ${widget.skuId}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
                const SizedBox(height: 4),
                const Text(
                  '상세 정보는 주문 생성 후 표시됩니다',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),

          // 수량 및 가격 정보
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '수량: ${widget.quantity ?? 1}',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '가격: -',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryPreview(PaymentProvider paymentProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '결제 예상 금액',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('상품금액'), Text('주문 생성 후 표시')],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('쿠폰할인'),
                Text(
                  paymentProvider.selectedCoupon != null
                      ? '- ${_formatCurrency(_getCouponDiscountText(paymentProvider.selectedCoupon!))}'
                      : '0원',
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('배송비'), Text('주문 생성 후 표시')],
            ),
            const Divider(),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '총 결제금액',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '주문 생성 후 표시',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getCouponDiscountText(Map<String, dynamic> coupon) {
    final discountMode = coupon['discount_mode'];
    final discountAmount = coupon['discount_amount'];

    if (discountMode == 'amount') {
      return '$discountAmount원';
    } else {
      return '$discountAmount%';
    }
  }

  String _formatCurrency(String amount) {
    return amount;
  }

  Widget _buildActualOrderItems(Order order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '주문 상품',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '주문 생성 완료',
                    style: TextStyle(
                      color: Colors.green[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            ...order.orderItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildActualOrderItem(item),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActualOrderItem(OrderItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // 상품 이미지 (실제 데이터)
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue[50]!, Colors.blue[100]!],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.blue[600], size: 28),
                const SizedBox(height: 2),
                Text(
                  '확정',
                  style: TextStyle(
                    color: Colors.blue[700],
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // 상품 정보 (실제 데이터)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[100],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '확정상품',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.productName ?? '상품명 없음',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'ID: ${item.productId.length > 10 ? '${item.productId.substring(0, 10)}...' : item.productId}',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                if (item.skuId != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'SKU: ${item.skuId!.length > 8 ? '${item.skuId!.substring(0, 8)}...' : item.skuId!}',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 10,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 수량 및 가격 정보 (실제 데이터)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '수량: ${item.quantity}',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '단가: ${_formatPrice(item.unitPrice.toInt())}원',
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                '소계: ${_formatPrice(item.totalPrice.toInt())}원',
                style: TextStyle(
                  color: Colors.grey[800],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatPrice(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  Widget _buildActualOrderSummary(PaymentProvider paymentProvider) {
    final order = paymentProvider.currentOrder!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '결제 금액',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '계산 완료',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('상품금액'),
                Text('${_formatPrice(order.totalAmount.toInt())}원'),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('할인금액'),
                Text(
                  order.discountAmount > 0
                      ? '- ${_formatPrice(order.discountAmount.toInt())}원'
                      : '0원',
                  style: TextStyle(
                    color: order.discountAmount > 0
                        ? AppTheme.primaryColor
                        : Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('쿠폰할인'),
                Text(
                  paymentProvider.selectedCoupon != null
                      ? '- ${_getCouponDiscountText(paymentProvider.selectedCoupon!)}'
                      : '0원',
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('배송비'),
                Text('${_formatPrice(order.deliveryFee.toInt())}원'),
              ],
            ),

            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '총 결제금액',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_formatPrice(order.finalAmount.toInt())}원',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 카트 데이터를 기반으로 실제 상품 정보 표시
  Widget _buildCartItemsFromCart(Cart cart) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '주문 상품',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '장바구니 ${cart.items.length}개',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            ...cart.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildCartItemFromCart(item),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItemFromCart(CartItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // 상품 이미지
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.image, color: Colors.grey[400], size: 28),
          ),
          const SizedBox(width: 16),

          // 상품 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '장바구니',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.product?.productName ??
                            item.productName ??
                            '상품명 없음',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (item.skuCode != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'SKU: ${item.skuCode}',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 수량 및 가격 정보
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '수량: ${item.quantity}',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '단가: ${_formatPrice(item.unitPrice.toInt())}원',
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                '소계: ${_formatPrice((item.unitPrice * item.quantity).toInt())}원',
                style: TextStyle(
                  color: Colors.grey[800],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartSummaryFromCart(Cart cart, PaymentProvider paymentProvider) {
    final totalAmount = cart.totalAmount;
    final deliveryFee = 3000.0; // 기본 배송비

    // 쿠폰 할인 계산
    double couponDiscount = 0;
    if (paymentProvider.selectedCoupon != null) {
      final discountMode = paymentProvider.selectedCoupon!['discount_mode'];
      final discountAmount = paymentProvider.selectedCoupon!['discount_amount']
          .toDouble();
      final discountMax = paymentProvider.selectedCoupon!['discount_max']
          ?.toDouble();
      final minOrderAmount =
          paymentProvider.selectedCoupon!['min_order_amount']?.toDouble() ?? 0;

      if (totalAmount >= minOrderAmount) {
        if (discountMode == 'amount') {
          couponDiscount = discountAmount;
        } else if (discountMode == 'percent') {
          couponDiscount = totalAmount * (discountAmount / 100);
          if (discountMax != null && couponDiscount > discountMax) {
            couponDiscount = discountMax;
          }
        }
      }
    }

    final finalAmount = totalAmount + deliveryFee - couponDiscount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '결제 금액',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '실시간 계산',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('상품금액'),
                Text('${_formatPrice(totalAmount.toInt())}원'),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('쿠폰할인'),
                Text(
                  couponDiscount > 0
                      ? '- ${_formatPrice(couponDiscount.toInt())}원'
                      : '0원',
                  style: TextStyle(
                    color: couponDiscount > 0
                        ? AppTheme.primaryColor
                        : Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('배송비'),
                Text('${_formatPrice(deliveryFee.toInt())}원'),
              ],
            ),

            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '총 결제금액',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_formatPrice(finalAmount.toInt())}원',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
