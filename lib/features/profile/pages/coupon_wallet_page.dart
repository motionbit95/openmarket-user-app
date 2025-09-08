import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/auth_provider.dart';
import '../services/coupon_service.dart';
import '../models/coupon_model.dart';
import '../../../shared/widgets/loading_indicator.dart';

class CouponWalletPage extends ConsumerStatefulWidget {
  const CouponWalletPage({super.key});

  @override
  ConsumerState<CouponWalletPage> createState() => _CouponWalletPageState();
}

class _CouponWalletPageState extends ConsumerState<CouponWalletPage>
    with TickerProviderStateMixin {
  final CouponService _couponService = CouponService();
  late TabController _tabController;
  
  List<Coupon> _availableCoupons = [];
  List<Coupon> _usedCoupons = [];
  List<Coupon> _expiredCoupons = [];
  
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadCoupons();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCoupons() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final authState = ref.read(authProvider);
      if (authState.user?.id != null) {
        final allCoupons = await _couponService.getUserCoupons(authState.user!.id);
        
        setState(() {
          _availableCoupons = allCoupons
              .where((coupon) => coupon.isAvailable)
              .toList();
          _usedCoupons = allCoupons
              .where((coupon) => coupon.status == CouponStatus.used)
              .toList();
          _expiredCoupons = allCoupons
              .where((coupon) => coupon.isExpired || coupon.status == CouponStatus.expired)
              .toList();
        });
      }
    } catch (e) {
      setState(() {
        _error = '쿠폰을 불러오는데 실패했습니다.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('쿠폰함'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: '사용가능 (${_availableCoupons.length})'),
            Tab(text: '사용완료 (${_usedCoupons.length})'),
            Tab(text: '기간만료 (${_expiredCoupons.length})'),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: LoadingIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCoupons,
              child: const Text('다시 시도'),
            ),
          ],
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildCouponList(_availableCoupons),
        _buildCouponList(_usedCoupons),
        _buildCouponList(_expiredCoupons),
      ],
    );
  }

  Widget _buildCouponList(List<Coupon> coupons) {
    if (coupons.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.card_giftcard,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              '쿠폰이 없습니다',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCoupons,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: coupons.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final coupon = coupons[index];
          return _buildCouponCard(coupon);
        },
      ),
    );
  }

  Widget _buildCouponCard(Coupon coupon) {
    final isExpired = coupon.isExpired || coupon.status == CouponStatus.expired;
    final isUsed = coupon.status == CouponStatus.used;
    
    return Card(
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: isExpired || isUsed
              ? null
              : LinearGradient(
                  colors: [
                    _getCouponColor(coupon.type).withValues(alpha: 0.1),
                    _getCouponColor(coupon.type).withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getCouponColor(coupon.type),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          coupon.type.displayName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (coupon.isAvailable && coupon.daysUntilExpiry <= 7)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            coupon.expiryStatusText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    coupon.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isExpired || isUsed ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    coupon.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: isExpired || isUsed ? Colors.grey : Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.local_offer,
                        size: 16,
                        color: isExpired || isUsed ? Colors.grey : _getCouponColor(coupon.type),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        coupon.discountText,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isExpired || isUsed ? Colors.grey : _getCouponColor(coupon.type),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        coupon.conditionText,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${coupon.formattedExpiresAt}까지',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (isUsed) ...[
                        const SizedBox(width: 16),
                        Icon(
                          Icons.check_circle,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '사용완료',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (isExpired || isUsed)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Transform.rotate(
                      angle: -0.3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          border: Border.all(color: Colors.red, width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isExpired ? '기간만료' : '사용완료',
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getCouponColor(CouponType type) {
    switch (type) {
      case CouponType.discount:
        return Colors.blue;
      case CouponType.freeShipping:
        return Colors.green;
      case CouponType.cashback:
        return Colors.orange;
    }
  }
}