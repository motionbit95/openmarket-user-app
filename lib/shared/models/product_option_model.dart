enum ProductOptionType {
  chips,     // 버튼 형태로 선택
  dropdown,  // 드롭다운 형태로 선택
}

class ProductOptionValue {
  final String value;
  final int extraPrice;
  final bool isAvailable;

  const ProductOptionValue({
    required this.value,
    this.extraPrice = 0,
    this.isAvailable = true,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductOptionValue &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class ProductOption {
  final String name;
  final ProductOptionType type;
  final bool isRequired;
  final List<ProductOptionValue> values;

  const ProductOption({
    required this.name,
    required this.type,
    this.isRequired = false,
    required this.values,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductOption &&
          runtimeType == other.runtimeType &&
          name == other.name;

  @override
  int get hashCode => name.hashCode;
}