import 'package:json_annotation/json_annotation.dart';

part 'address_model.g.dart';

@JsonSerializable()
class Address {
  final String? id;
  final String? userId;
  final String recipient;
  final String phone;
  final String postcode;
  final String address1;
  final String? address2;
  final bool isDefault;
  final String? memo;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Address({
    this.id,
    this.userId,
    required this.recipient,
    required this.phone,
    required this.postcode,
    required this.address1,
    this.address2,
    this.isDefault = false,
    this.memo,
    this.createdAt,
    this.updatedAt,
  });

  factory Address.fromJson(Map<String, dynamic> json) => _$AddressFromJson(json);
  Map<String, dynamic> toJson() => _$AddressToJson(this);

  Address copyWith({
    String? id,
    String? userId,
    String? recipient,
    String? phone,
    String? postcode,
    String? address1,
    String? address2,
    bool? isDefault,
    String? memo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Address(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recipient: recipient ?? this.recipient,
      phone: phone ?? this.phone,
      postcode: postcode ?? this.postcode,
      address1: address1 ?? this.address1,
      address2: address2 ?? this.address2,
      isDefault: isDefault ?? this.isDefault,
      memo: memo ?? this.memo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get fullAddress {
    final addr2 = address2?.isNotEmpty == true ? ' $address2' : '';
    return '($postcode) $address1$addr2';
  }

  @override
  String toString() {
    return 'Address(id: $id, recipient: $recipient, phone: $phone, fullAddress: $fullAddress, isDefault: $isDefault)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Address &&
        other.id == id &&
        other.userId == userId &&
        other.recipient == recipient &&
        other.phone == phone &&
        other.postcode == postcode &&
        other.address1 == address1 &&
        other.address2 == address2 &&
        other.isDefault == isDefault &&
        other.memo == memo;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        recipient.hashCode ^
        phone.hashCode ^
        postcode.hashCode ^
        address1.hashCode ^
        address2.hashCode ^
        isDefault.hashCode ^
        memo.hashCode;
  }
}