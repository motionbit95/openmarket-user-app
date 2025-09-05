// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Address _$AddressFromJson(Map<String, dynamic> json) => Address(
      id: json['id'] as String?,
      userId: json['userId'] as String?,
      recipient: json['recipient'] as String,
      phone: json['phone'] as String,
      postcode: json['postcode'] as String,
      address1: json['address1'] as String,
      address2: json['address2'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      memo: json['memo'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$AddressToJson(Address instance) => <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'recipient': instance.recipient,
      'phone': instance.phone,
      'postcode': instance.postcode,
      'address1': instance.address1,
      'address2': instance.address2,
      'isDefault': instance.isDefault,
      'memo': instance.memo,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
