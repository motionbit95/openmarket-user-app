import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class ProductOptionSelector extends StatefulWidget {
  final List<ProductOption> options;
  final Function(Map<String, String>) onOptionsChanged;
  final Function(int) onQuantityChanged;
  final int initialQuantity;

  const ProductOptionSelector({
    super.key,
    required this.options,
    required this.onOptionsChanged,
    required this.onQuantityChanged,
    this.initialQuantity = 1,
  });

  @override
  State<ProductOptionSelector> createState() => _ProductOptionSelectorState();
}

class _ProductOptionSelectorState extends State<ProductOptionSelector> {
  final Map<String, String> _selectedOptions = {};
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _quantity = widget.initialQuantity;

    // 기본 옵션 선택
    for (final option in widget.options) {
      if (option.values.isNotEmpty) {
        _selectedOptions[option.name] = option.values.first.value;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onOptionsChanged(_selectedOptions);
      widget.onQuantityChanged(_quantity);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowColor.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 제목
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '구매 옵션',
                style: AppTheme.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 옵션들
          ...widget.options.map((option) => _buildOptionGroup(option)),

          if (widget.options.isNotEmpty) const SizedBox(height: 16),

          // 수량 선택기
          _buildQuantitySelector(),
        ],
      ),
    );
  }

  Widget _buildOptionGroup(ProductOption option) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 옵션 제목
          Row(
            children: [
              Text(
                option.name,
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (option.isRequired)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.saleColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '필수',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.saleColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // 옵션 값들
          if (option.type == ProductOptionType.dropdown)
            _buildDropdownOption(option)
          else if (option.type == ProductOptionType.chips)
            _buildChipOption(option)
          else
            _buildButtonOption(option),
        ],
      ),
    );
  }

  Widget _buildDropdownOption(ProductOption option) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedOptions[option.name],
          hint: Text(
            '${option.name}을 선택하세요',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textTertiary),
          ),
          isExpanded: true,
          items: option.values.map((value) {
            return DropdownMenuItem<String>(
              value: value.value,
              child: Row(
                children: [
                  Expanded(
                    child: Text(value.value, style: AppTheme.bodyMedium),
                  ),
                  if (value.extraPrice > 0)
                    Text(
                      '+${value.extraPrice.toStringAsFixed(0)}원',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  if (!value.isAvailable)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.textLight.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '품절',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textLight,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedOptions[option.name] = value;
              });
              widget.onOptionsChanged(_selectedOptions);
            }
          },
        ),
      ),
    );
  }

  Widget _buildChipOption(ProductOption option) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: option.values.map((value) {
        final isSelected = _selectedOptions[option.name] == value.value;
        return FilterChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value.value,
                style: AppTheme.bodyMedium.copyWith(
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (value.extraPrice > 0)
                Text(
                  ' (+${value.extraPrice.toStringAsFixed(0)}원)',
                  style: AppTheme.bodySmall.copyWith(
                    color: isSelected ? Colors.white70 : AppTheme.textSecondary,
                  ),
                ),
            ],
          ),
          selected: isSelected,
          onSelected: value.isAvailable
              ? (selected) {
                  if (selected) {
                    setState(() {
                      _selectedOptions[option.name] = value.value;
                    });
                    widget.onOptionsChanged(_selectedOptions);
                  }
                }
              : null,
          backgroundColor: value.isAvailable
              ? AppTheme.surfaceVariant
              : AppTheme.textLight.withValues(alpha: 0.1),
          selectedColor: AppTheme.primaryColor,
          checkmarkColor: Colors.white,
          side: BorderSide(
            color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildButtonOption(ProductOption option) {
    return Column(
      children: option.values.map((value) {
        final isSelected = _selectedOptions[option.name] == value.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: value.isAvailable
                  ? () {
                      setState(() {
                        _selectedOptions[option.name] = value.value;
                      });
                      widget.onOptionsChanged(_selectedOptions);
                    }
                  : null,
              style: OutlinedButton.styleFrom(
                backgroundColor: isSelected
                    ? AppTheme.primaryColor.withValues(alpha: 0.1)
                    : null,
                side: BorderSide(
                  color: isSelected
                      ? AppTheme.primaryColor
                      : value.isAvailable
                      ? AppTheme.borderColor
                      : AppTheme.textLight,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value.value,
                      style: AppTheme.bodyMedium.copyWith(
                        color: isSelected
                            ? AppTheme.primaryColor
                            : value.isAvailable
                            ? AppTheme.textPrimary
                            : AppTheme.textLight,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (value.extraPrice > 0)
                    Text(
                      '+${value.extraPrice.toStringAsFixed(0)}원',
                      style: AppTheme.bodySmall.copyWith(
                        color: isSelected
                            ? AppTheme.primaryColor
                            : AppTheme.textSecondary,
                      ),
                    ),
                  if (!value.isAvailable)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.textLight.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '품절',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textLight,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuantitySelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '수량',
          style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.borderColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _buildQuantityButton(
                icon: Icons.remove,
                onPressed: _quantity > 1
                    ? () {
                        setState(() {
                          _quantity--;
                        });
                        widget.onQuantityChanged(_quantity);
                      }
                    : null,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  '$_quantity',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _buildQuantityButton(
                icon: Icons.add,
                onPressed: _quantity < 99
                    ? () {
                        setState(() {
                          _quantity++;
                        });
                        widget.onQuantityChanged(_quantity);
                      }
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            size: 18,
            color: onPressed != null
                ? AppTheme.textPrimary
                : AppTheme.textLight,
          ),
        ),
      ),
    );
  }
}

// 상품 옵션 모델들
class ProductOption {
  final String name;
  final ProductOptionType type;
  final List<ProductOptionValue> values;
  final bool isRequired;

  ProductOption({
    required this.name,
    required this.type,
    required this.values,
    this.isRequired = false,
  });
}

enum ProductOptionType { dropdown, chips, buttons }

class ProductOptionValue {
  final String value;
  final double extraPrice;
  final bool isAvailable;

  ProductOptionValue({
    required this.value,
    this.extraPrice = 0.0,
    this.isAvailable = true,
  });
}
