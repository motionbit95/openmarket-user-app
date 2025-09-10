import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../core/theme/app_theme.dart';
import '../services/coupon_service.dart';
import '../models/coupon_model.dart';

class CouponWalletPage extends ConsumerStatefulWidget {
  const CouponWalletPage({super.key});

  @override
  ConsumerState<CouponWalletPage> createState() => _CouponWalletPageState();
}

class _CouponWalletPageState extends ConsumerState<CouponWalletPage>
    with TickerProviderStateMixin {
  late TabController _tabController;

  List<Coupon> _downloadedCoupons = []; // 내가 다운로드한 쿠폰
  List<Coupon> _availableForDownload = []; // 다운로드 가능한 쿠폰
  List<Coupon> _expiredCoupons = [];

  final Set<String> _downloadedCouponIds = {}; // 다운로드한 쿠폰 ID 추적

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
      final couponService = ref.read(couponServiceProvider);

      // For now, use a dummy user ID since we don't have authentication set up
      final userId = authState.user?.id ?? '1';
      final allCoupons = await couponService.getUserCoupons(userId);

      setState(() {
        // 다운로드한 쿠폰 (현재는 빈 상태로 시작)
        _downloadedCoupons = allCoupons
            .where((coupon) => _downloadedCouponIds.contains(coupon.id))
            .where((coupon) => coupon.isAvailable)
            .toList();

        // 다운로드 가능한 쿠폰 (아직 다운로드하지 않은 쿠폰들)
        _availableForDownload = allCoupons
            .where((coupon) => !_downloadedCouponIds.contains(coupon.id))
            .where((coupon) => coupon.isAvailable)
            .toList();

        // 만료된 쿠폰
        _expiredCoupons = allCoupons
            .where(
              (coupon) =>
                  coupon.isExpired || coupon.status == CouponStatus.expired,
            )
            .toList();
      });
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

  // 오류: _availableCoupons가 정의되어 있지 않음. _downloadedCoupons로 수정
  List<Coupon> get _availableCoupons => _downloadedCoupons;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '쿠폰함',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCoupons,
            tooltip: '새로고침',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: '내쿠폰 (${_availableCoupons.length})'),
            Tab(text: '쿠폰받기'),
            Tab(text: '만료쿠폰 (${_expiredCoupons.length})'),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadCoupons, child: const Text('다시 시도')),
          ],
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildCouponList(_availableCoupons, showDownloadButton: false),
        _buildAvailableCouponsTab(),
        _buildCouponList(_expiredCoupons, showDownloadButton: false),
      ],
    );
  }

  Widget _buildCouponList(
    List<Coupon> coupons, {
    bool showDownloadButton = false,
  }) {
    if (coupons.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.card_giftcard, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              '쿠폰이 없습니다',
              style: TextStyle(fontSize: 16, color: Colors.grey),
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
          return _buildCouponCard(
            coupon,
            showDownloadButton: showDownloadButton,
          );
        },
      ),
    );
  }

  Widget _buildAvailableCouponsTab() {
    // 사용자가 다운로드할 수 있는 모든 쿠폰을 표시
    // 지금은 사용가능한 쿠폰들을 다운로드 버튼과 함께 표시
    return _buildCouponList(_availableForDownload, showDownloadButton: true);
  }

  Widget _buildCouponCard(Coupon coupon, {bool showDownloadButton = false}) {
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
              padding: EdgeInsets.only(
                left: 16,
                top: 16,
                bottom: 16,
                right: showDownloadButton ? 60 : 16, // 다운로드 버튼 공간 확보
              ),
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
                      if (coupon.isAvailable &&
                          coupon.daysUntilExpiry <= 7 &&
                          !showDownloadButton)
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
                      color: isExpired || isUsed
                          ? Colors.grey
                          : Colors.grey[600],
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
                        color: isExpired || isUsed
                            ? Colors.grey
                            : _getCouponColor(coupon.type),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          coupon.discountText,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isExpired || isUsed
                                ? Colors.grey
                                : _getCouponColor(coupon.type),
                          ),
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
                      Expanded(
                        child: Text(
                          coupon.conditionText,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '${coupon.formattedExpiresAt}까지',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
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
            // 다운로드 버튼을 오른쪽에 배치
            if (showDownloadButton && !isExpired && !isUsed)
              Positioned(
                right: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: () => _downloadCoupon(coupon),
                      icon: const Icon(
                        Icons.download,
                        color: Colors.white,
                        size: 20,
                      ),
                      tooltip: '쿠폰 다운로드',
                    ),
                  ),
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
      case CouponType.amount:
        return Colors.blue;
      case CouponType.percent:
        return Colors.purple;
      case CouponType.freeShipping:
        return Colors.green;
      case CouponType.all:
        return Colors.orange;
    }
  }

  void _downloadCoupon(Coupon coupon) {
    // 쿠폰 다운로드 로직
    // 실제로는 서버에 다운로드 요청을 보내고, 성공 시 _downloadedCouponIds에 추가해야 함
    setState(() {
      _downloadedCouponIds.add(coupon.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${coupon.name} 쿠폰이 내 쿠폰함에 추가되었습니다!'),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: '확인',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );

    // 쿠폰 다운로드 후 새로고침
    _loadCoupons();
  }

  void _showUseCouponDialog(Coupon coupon) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('쿠폰 사용'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${coupon.name} 쿠폰을 사용하시겠습니까?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '할인 혜택: ${coupon.discountText}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '사용 조건: ${coupon.conditionText}',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '쿠폰은 결제 시 자동으로 적용됩니다.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToShopping(coupon);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('쇼핑하러 가기'),
          ),
        ],
      ),
    );
  }

  void _navigateToShopping(Coupon coupon) {
    // 오류: Navigator.of(context).pop()을 두 번 호출하면 안됨.
    // 이 함수는 쿠폰함 페이지를 닫는 용도가 아니라, 단순히 안내 메시지를 띄우는 용도로 사용
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${coupon.name} 쿠폰이 선택되었습니다. 결제 시 적용됩니다.'),
        backgroundColor: AppTheme.primaryColor,
        action: SnackBarAction(
          label: '확인',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}.${dateTime.month.toString().padLeft(2, '0')}.${dateTime.day.toString().padLeft(2, '0')} '
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
