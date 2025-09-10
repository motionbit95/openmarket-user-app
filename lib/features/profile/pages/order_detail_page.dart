import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../core/theme/app_theme.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;

  const OrderDetailPage({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  final OrderService _orderService = OrderService();
  Order? _order;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrderDetail();
  }

  Future<void> _loadOrderDetail() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final order = await _orderService.getOrderById(widget.orderId);
      
      setState(() {
        _order = order;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelOrder() async {
    if (_order == null || !_order!.canCancel) return;

    final confirm = await _showCancelDialog();
    if (!confirm) return;

    try {
      await _orderService.cancelOrder(_order!.id, '사용자 취소 요청');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('주문이 취소되었습니다.')),
        );
        _loadOrderDetail();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('주문 취소에 실패했습니다: $e')),
        );
      }
    }
  }

  Future<bool> _showCancelDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('주문 취소'),
        content: const Text('정말로 주문을 취소하시겠습니까?\n취소된 주문은 되돌릴 수 없습니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('아니오'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('예', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '주문 상세',
        showBackButton: true,
        actions: _order?.canCancel == true
            ? [
                TextButton(
                  onPressed: _cancelOrder,
                  child: const Text(
                    '주문취소',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ]
            : null,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '주문 정보를 불러오는데 실패했습니다.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadOrderDetail,
              child: const Text('다시 시도'),
            ),
          ],
        ),
      );
    }

    if (_order == null) {
      return const Center(
        child: Text('주문 정보를 찾을 수 없습니다.'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderInfo(),
          const SizedBox(height: 16),
          _buildProductList(),
          const SizedBox(height: 16),
          _buildDeliveryInfo(),
          const SizedBox(height: 16),
          _buildTrackingInfo(),
          const SizedBox(height: 16),
          _buildPaymentInfo(),
          const SizedBox(height: 16),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '주문 정보',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              _buildStatusChip(_order!.orderStatus),
            ],
          ),
          const Divider(height: 20),
          _buildInfoRow('주문번호', _order!.orderNumber),
          _buildInfoRow('주문일시', _formatDateTime(_order!.createdAt)),
          if (_order!.deliveryMemo != null)
            _buildInfoRow('배송메모', _order!.deliveryMemo!),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '주문 상품 (${_order!.products.length}개)',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 20),
          ...(_order!.products.asMap().entries.map((entry) {
            final index = entry.key;
            final product = entry.value;
            return Column(
              children: [
                if (index > 0) const Divider(height: 16),
                _buildProductItem(product),
              ],
            );
          }).toList()),
        ],
      ),
    );
  }

  Widget _buildProductItem(OrderProduct product) {
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: product.imageUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                      );
                    },
                  ),
                )
              : const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.grey,
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.productName,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${product.formattedPrice} × ${product.quantity}개',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Text(
          product.formattedTotalPrice,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '배송 정보',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 20),
          _buildInfoRow('받는사람', _order!.recipient),
          _buildInfoRow('연락처', _order!.phone),
          _buildInfoRow('배송지', _order!.fullAddress),
        ],
      ),
    );
  }

  Widget _buildPaymentInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '결제 정보',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              _buildPaymentStatusChip(_order!.paymentStatus),
            ],
          ),
          const Divider(height: 20),
          _buildInfoRow('결제방법', _order!.paymentMethod),
          _buildInfoRow('상품금액', _order!.formattedTotalAmount),
          if (_order!.totalAmount != _order!.finalAmount) ...[
            _buildInfoRow('할인금액', '- ${_formatPrice(_order!.totalAmount - _order!.finalAmount)}'),
          ],
          const Divider(height: 16),
          Row(
            children: [
              Text(
                '최종 결제금액',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                _order!.formattedFinalAmount,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.displayName,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: _getStatusColor(status),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildPaymentStatusChip(PaymentStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getPaymentStatusColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.displayName,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: _getPaymentStatusColor(status),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.confirmed:
        return Colors.blue;
      case OrderStatus.preparing:
        return Colors.purple;
      case OrderStatus.shipped:
        return Colors.teal;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
      case OrderStatus.refunded:
        return Colors.red;
    }
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.pending:
        return Colors.orange;
      case PaymentStatus.completed:
        return Colors.green;
      case PaymentStatus.failed:
      case PaymentStatus.cancelled:
        return Colors.red;
      case PaymentStatus.refunded:
        return Colors.blue;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}.${dateTime.month.toString().padLeft(2, '0')}.${dateTime.day.toString().padLeft(2, '0')} '
           '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatPrice(double price) {
    return '₩${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  Widget _buildTrackingInfo() {
    if (_order!.orderStatus == OrderStatus.pending || 
        _order!.orderStatus == OrderStatus.confirmed ||
        _order!.orderStatus == OrderStatus.cancelled ||
        _order!.orderStatus == OrderStatus.refunded) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_shipping_outlined,
                color: AppTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '배송 추적',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (_order!.orderStatus == OrderStatus.shipped)
                TextButton(
                  onPressed: _showTrackingDetails,
                  child: Text(
                    '배송조회',
                    style: TextStyle(color: AppTheme.primaryColor),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTrackingProgress(),
        ],
      ),
    );
  }

  Widget _buildTrackingProgress() {
    final steps = _getTrackingSteps();
    final currentStepIndex = _getCurrentStepIndex();

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isCompleted = index <= currentStepIndex;
        final isCurrent = index == currentStepIndex;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted ? AppTheme.primaryColor : Colors.grey[300],
                      border: isCurrent ? Border.all(color: AppTheme.primaryColor, width: 2) : null,
                    ),
                    child: isCompleted
                        ? Icon(
                            Icons.check,
                            size: 12,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  if (index < steps.length - 1)
                    Container(
                      width: 2,
                      height: 40,
                      color: isCompleted ? AppTheme.primaryColor : Colors.grey[300],
                      margin: const EdgeInsets.only(top: 4),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step['title']!,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCompleted ? AppTheme.primaryColor : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      step['description']!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    if (isCompleted && step['time'] != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        step['time']!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  List<Map<String, String>> _getTrackingSteps() {
    final steps = <Map<String, String>>[
      {
        'title': '상품 준비',
        'description': '판매자가 상품을 준비하고 있습니다.',
      },
      {
        'title': '상품 발송',
        'description': '상품이 배송 업체로 전달되었습니다.',
      },
      {
        'title': '배송 중',
        'description': '상품이 고객님께 배송 중입니다.',
      },
      {
        'title': '배송 완료',
        'description': '상품이 배송 완료되었습니다.',
      },
    ];
    
    // 시간 정보 추가
    for (int i = 0; i < steps.length; i++) {
      String? time;
      
      switch (i) {
        case 0: // 상품 준비
          if (_order!.orderStatus.index >= OrderStatus.preparing.index) {
            time = _formatDateTime(_order!.updatedAt.subtract(const Duration(hours: 12)));
          }
          break;
        case 1: // 상품 발송
          if (_order!.orderStatus.index >= OrderStatus.shipped.index) {
            time = _formatDateTime(_order!.updatedAt.subtract(const Duration(hours: 6)));
          }
          break;
        case 2: // 배송 중
          if (_order!.orderStatus.index >= OrderStatus.shipped.index) {
            time = _formatDateTime(_order!.updatedAt.subtract(const Duration(hours: 3)));
          }
          break;
        case 3: // 배송 완료
          if (_order!.orderStatus == OrderStatus.delivered) {
            time = _formatDateTime(_order!.updatedAt);
          }
          break;
      }
      
      if (time != null) {
        steps[i]['time'] = time;
      }
    }
    
    return steps;
  }

  int _getCurrentStepIndex() {
    switch (_order!.orderStatus) {
      case OrderStatus.preparing:
        return 0;
      case OrderStatus.shipped:
        return 2;
      case OrderStatus.delivered:
        return 3;
      default:
        return -1;
    }
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // 주문 번호 복사
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _copyOrderNumber,
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('주문번호 복사'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // 주문 취소 (가능한 경우)
        if (_order!.canCancel) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _cancelOrder,
              icon: const Icon(Icons.cancel_outlined, size: 18),
              label: const Text('주문 취소'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        
        // 배송완료된 주문에 대한 액션들
        if (_order!.orderStatus == OrderStatus.delivered) ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showExchangeRefundDialog(),
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: const Text('교환/반품'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _writeReview(),
                  icon: const Icon(Icons.rate_review, size: 18),
                  label: const Text('리뷰 작성'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        
        // 고객센터 문의
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: _contactCustomerService,
            icon: const Icon(Icons.headset_mic_outlined, size: 18),
            label: const Text('고객센터 문의'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  void _copyOrderNumber() {
    Clipboard.setData(ClipboardData(text: _order!.orderNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('주문번호가 복사되었습니다.')),
    );
  }

  void _showTrackingDetails() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('배송 조회'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('송장번호: ${_getDummyTrackingNumber()}'),
            const SizedBox(height: 8),
            Text('택배사: 로젠택배'),
            const SizedBox(height: 16),
            const Text('실제 환경에서는 택배사 홈페이지로 연결됩니다.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _launchTrackingUrl();
            },
            child: const Text('배송조회 사이트로 이동'),
          ),
        ],
      ),
    );
  }

  void _launchTrackingUrl() async {
    final url = 'https://www.logen.co.kr/eng/reservation/tracking.php';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  String _getDummyTrackingNumber() {
    return '${_order!.orderNumber.replaceAll('-', '')}${DateTime.now().millisecondsSinceEpoch % 10000}';
  }

  void _showExchangeRefundDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('교환/반품 신청'),
        content: const Text('교환/반품을 신청하시겠습니까?\n신청 후 고객센터에서 연락드립니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('교환/반품 신청이 접수되었습니다.')),
              );
            },
            child: const Text('신청'),
          ),
        ],
      ),
    );
  }

  void _writeReview() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('리뷰 작성 페이지로 이동합니다.')),
    );
    // 실제로는 리뷰 작성 페이지로 이동
  }

  void _contactCustomerService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('고객센터 문의'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('어떤 방식으로 문의하시겠습니까?'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _makePhoneCall(),
                icon: const Icon(Icons.phone),
                label: const Text('전화 문의\n1588-1234'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _sendEmail(),
                icon: const Icon(Icons.email),
                label: const Text('이메일 문의\nsupport@openmarket.com'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
        ],
      ),
    );
  }

  void _makePhoneCall() async {
    const phoneNumber = 'tel:1588-1234';
    try {
      final Uri phoneUri = Uri.parse(phoneNumber);
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('전화 연결에 실패했습니다.')),
      );
    }
    Navigator.of(context).pop();
  }

  void _sendEmail() async {
    final String subject = '주문 문의 - 주문번호: ${_order!.orderNumber}';
    final String body = '''
주문번호: ${_order!.orderNumber}
주문일자: ${_formatDateTime(_order!.createdAt)}
문의내용: 

''';

    final String emailUrl = 'mailto:support@openmarket.com'
        '?subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(body)}';

    try {
      final Uri emailUri = Uri.parse(emailUrl);
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이메일 앱을 열 수 없습니다.')),
      );
    }
    Navigator.of(context).pop();
  }
}