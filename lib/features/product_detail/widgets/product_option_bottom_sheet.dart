import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/models/product_option_model.dart';

class ProductOptionBottomSheet extends StatefulWidget {
  final Product product;
  final int initialQuantity;
  final bool isBuyNow;
  final Function(int quantity, Map<String, String> options) onConfirm;

  const ProductOptionBottomSheet({
    super.key,
    required this.product,
    required this.initialQuantity,
    required this.isBuyNow,
    required this.onConfirm,
  });

  @override
  State<ProductOptionBottomSheet> createState() =>
      _ProductOptionBottomSheetState();
}

class _ProductOptionBottomSheetState extends State<ProductOptionBottomSheet> {
  int _quantity = 1;
  final Map<String, String> _selectedOptions = {};

  // 샘플 옵션 데이터 (실제로는 API에서 가져와야 함)
  late List<ProductOption> _availableOptions;

  @override
  void initState() {
    super.initState();
    _quantity = widget.initialQuantity;
    _initializeOptions();
  }

  void _initializeOptions() {
    // 카테고리별로 다른 옵션 제공
    _availableOptions = [];

    if (widget.product.categoryCode.contains('CLOTHING') ||
        widget.product.categoryCode.contains('SHOES')) {
      // 의류/신발류 옵션
      _availableOptions.addAll([
        ProductOption(
          name: '사이즈',
          type: ProductOptionType.chips,
          isRequired: true,
          values: [
            ProductOptionValue(value: 'S'),
            ProductOptionValue(value: 'M'),
            ProductOptionValue(value: 'L'),
            ProductOptionValue(value: 'XL', extraPrice: 2000),
            ProductOptionValue(value: 'XXL', extraPrice: 4000),
          ],
        ),
        ProductOption(
          name: '색상',
          type: ProductOptionType.dropdown,
          isRequired: true,
          values: [
            ProductOptionValue(value: '블랙'),
            ProductOptionValue(value: '화이트'),
            ProductOptionValue(value: '네이비'),
            ProductOptionValue(value: '그레이'),
            ProductOptionValue(value: '베이지'),
          ],
        ),
      ]);
    } else if (widget.product.categoryCode.contains('DIGITAL')) {
      // 디지털 제품 옵션
      _availableOptions.addAll([
        ProductOption(
          name: '용량',
          type: ProductOptionType.dropdown,
          isRequired: true,
          values: [
            ProductOptionValue(value: '64GB'),
            ProductOptionValue(value: '128GB', extraPrice: 50000),
            ProductOptionValue(value: '256GB', extraPrice: 100000),
            ProductOptionValue(value: '512GB', extraPrice: 200000),
          ],
        ),
        ProductOption(
          name: '색상',
          type: ProductOptionType.chips,
          isRequired: false,
          values: [
            ProductOptionValue(value: '스페이스그레이'),
            ProductOptionValue(value: '실버'),
            ProductOptionValue(value: '골드'),
          ],
        ),
      ]);
    } else if (widget.product.categoryCode.contains('HOME') ||
        widget.product.categoryCode.contains('KITCHEN')) {
      // 홈/주방용품 옵션
      _availableOptions.addAll([
        ProductOption(
          name: '소재',
          type: ProductOptionType.dropdown,
          isRequired: false,
          values: [
            ProductOptionValue(value: '스테인리스'),
            ProductOptionValue(value: '세라믹'),
            ProductOptionValue(value: '논스틱'),
          ],
        ),
      ]);
    }

    // 공통 옵션 - 배송 관련
    if (_availableOptions.isNotEmpty) {
      _availableOptions.add(
        ProductOption(
          name: '배송 방법',
          type: ProductOptionType.dropdown,
          isRequired: false,
          values: [
            ProductOptionValue(value: '일반배송'),
            ProductOptionValue(value: '당일배송', extraPrice: 3000),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          _buildProductInfo(context),
          if (_availableOptions.isNotEmpty) _buildOptionsSelector(context),
          _buildQuantitySelector(context),
          _buildTotalPrice(context),
          _buildConfirmButton(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.isBuyNow ? '바로 구매' : '장바구니 담기',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            iconSize: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Row(
        children: [
          // 상품 이미지
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: widget.product.mainImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      widget.product.mainImage!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.shopping_bag_outlined,
                        size: 32,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  )
                : Icon(
                    Icons.shopping_bag_outlined,
                    size: 32,
                    color: AppTheme.textSecondary,
                  ),
          ),
          const SizedBox(width: 12),

          // 상품 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.productName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                if (widget.product.hasDiscount) ...[
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.saleColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${widget.product.formattedDiscountRate}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.product.formattedPrice,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  widget.product.formattedFinalPrice,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantitySelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        border: Border.symmetric(
          horizontal: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '수량',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.3),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: _quantity > 1
                      ? () {
                          setState(() {
                            _quantity--;
                          });
                        }
                      : null,
                  icon: const Icon(Icons.remove),
                  iconSize: 20,
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                ),
                Container(
                  width: 60,
                  alignment: Alignment.center,
                  child: Text(
                    _quantity.toString(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _quantity < (widget.product.stock ?? 99)
                      ? () {
                          setState(() {
                            _quantity++;
                          });
                        }
                      : null,
                  icon: const Icon(Icons.add),
                  iconSize: 20,
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsSelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        border: Border.symmetric(
          horizontal: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _availableOptions.map((option) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    option.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (option.isRequired)
                    Text(
                      ' *',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _buildOptionValues(context, option),
              if (_availableOptions.indexOf(option) <
                  _availableOptions.length - 1)
                const SizedBox(height: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOptionValues(BuildContext context, ProductOption option) {
    if (option.type == ProductOptionType.chips) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: option.values.map((value) {
          final isSelected = _selectedOptions[option.name] == value.value;
          return FilterChip(
            label: Text(
              value.extraPrice > 0
                  ? '${value.value} (+${NumberFormat('#,###원').format(value.extraPrice.toInt())})'
                  : value.value,
            ),
            selected: isSelected,
            onSelected: value.isAvailable
                ? (selected) {
                    setState(() {
                      if (selected) {
                        _selectedOptions[option.name] = value.value;
                      } else {
                        _selectedOptions.remove(option.name);
                      }
                    });
                  }
                : null,
            backgroundColor: value.isAvailable
                ? null
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            labelStyle: TextStyle(
              color: !value.isAvailable
                  ? Theme.of(context).colorScheme.outline
                  : null,
            ),
          );
        }).toList(),
      );
    } else {
      // Dropdown
      final selectedValue = _selectedOptions[option.name];
      return DropdownButtonFormField<String>(
        value: selectedValue,
        hint: Text('${option.name} 선택'),
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
        items: option.values.where((value) => value.isAvailable).map((value) {
          return DropdownMenuItem(
            value: value.value,
            child: Text(
              value.extraPrice > 0
                  ? '${value.value} (+${NumberFormat('#,###원').format(value.extraPrice.toInt())})'
                  : value.value,
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            if (value != null) {
              _selectedOptions[option.name] = value;
            } else {
              _selectedOptions.remove(option.name);
            }
          });
        },
      );
    }
  }

  Widget _buildTotalPrice(BuildContext context) {
    // 옵션 추가 가격 계산
    double extraPrice = 0.0;
    for (final option in _availableOptions) {
      final selectedValue = _selectedOptions[option.name];
      if (selectedValue != null) {
        final optionValue = option.values.firstWhere(
          (v) => v.value == selectedValue,
          orElse: () => ProductOptionValue(value: selectedValue),
        );
        extraPrice += optionValue.extraPrice;
      }
    }

    final basePrice = widget.product.finalPrice;
    final totalPrice = (basePrice + extraPrice) * _quantity;
    final originalTotalPrice = (widget.product.price + extraPrice) * _quantity;

    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '총 금액',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (widget.product.hasDiscount) ...[
                Text(
                  NumberFormat('#,###원').format(originalTotalPrice.toInt()),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: AppTheme.textLight,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                NumberFormat('#,###원').format(totalPrice.toInt()),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              if (_quantity > 1)
                Text(
                  '(${widget.product.formattedFinalPrice} × $_quantity개)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    // 필수 옵션 검증
    final missingRequiredOptions = <String>[];
    for (final option in _availableOptions) {
      if (option.isRequired && !_selectedOptions.containsKey(option.name)) {
        missingRequiredOptions.add(option.name);
      }
    }

    final hasRequiredOptions = _availableOptions.any(
      (option) => option.isRequired,
    );
    final isRequiredOptionsMissing = missingRequiredOptions.isNotEmpty;

    return Container(
      padding: EdgeInsets.only(
        left: AppConstants.defaultPadding,
        right: AppConstants.defaultPadding,
        bottom:
            AppConstants.defaultPadding + MediaQuery.of(context).padding.bottom,
        top: 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 필수 옵션 경고 메시지
          if (isRequiredOptionsMissing) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.errorContainer.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Theme.of(context).colorScheme.error,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '필수 옵션을 선택해주세요: ${missingRequiredOptions.join(', ')}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 확인 버튼
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: widget.product.isInStock && !isRequiredOptionsMissing
                  ? () {
                      Navigator.of(context).pop();
                      widget.onConfirm(_quantity, _selectedOptions);
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: !widget.product.isInStock
                    ? Colors.grey[400]
                    : isRequiredOptionsMissing
                    ? Colors.grey[400]
                    : AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: widget.product.isInStock && !isRequiredOptionsMissing
                    ? 2
                    : 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    !widget.product.isInStock
                        ? Icons.block
                        : isRequiredOptionsMissing
                        ? Icons.warning_amber_rounded
                        : (widget.isBuyNow
                              ? Icons.flash_on
                              : Icons.shopping_cart_outlined),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    !widget.product.isInStock
                        ? '품절'
                        : isRequiredOptionsMissing
                        ? '필수 옵션 선택'
                        : (widget.isBuyNow ? '바로 구매' : '장바구니 담기'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
