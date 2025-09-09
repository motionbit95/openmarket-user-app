// 결제 관련 모델들

enum PaymentMethod {
  card('CARD', '신용/체크카드', 'assets/icons/payment_card.png'),
  virtualAccount('VIRTUAL_ACCOUNT', '가상계좌', 'assets/icons/payment_bank.png'),
  bankTransfer('BANK_TRANSFER', '계좌이체', 'assets/icons/payment_transfer.png'),
  phone('PHONE', '휴대폰 결제', 'assets/icons/payment_phone.png');

  const PaymentMethod(this.value, this.displayName, this.iconPath);

  final String value;
  final String displayName;
  final String iconPath;
}

enum PaymentStatus {
  pending('PENDING', '결제 대기'),
  completed('COMPLETED', '결제 완료'),
  failed('FAILED', '결제 실패'),
  cancelled('CANCELLED', '결제 취소'),
  refunded('REFUNDED', '환불 완료');

  const PaymentStatus(this.value, this.displayName);

  final String value;
  final String displayName;

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

class PaymentRequest {
  final String orderId;
  final PaymentMethod paymentMethod;
  final String returnUrl;
  final String? notiUrl;
  final String? hppMethod;

  PaymentRequest({
    required this.orderId,
    required this.paymentMethod,
    required this.returnUrl,
    this.notiUrl,
    this.hppMethod,
  });

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'paymentMethod': paymentMethod.value,
      'returnUrl': returnUrl,
      if (notiUrl != null) 'notiUrl': notiUrl,
      if (hppMethod != null) 'hppMethod': hppMethod,
    };
  }
}

class PaymentResponse {
  final String message;
  final String paymentUrl;
  final String method;
  final String charset;
  final Map<String, dynamic> params;
  final PaymentOrderInfo order;

  PaymentResponse({
    required this.message,
    required this.paymentUrl,
    required this.method,
    required this.charset,
    required this.params,
    required this.order,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      message: json['message'],
      paymentUrl: json['paymentUrl'],
      method: json['method'],
      charset: json['charset'],
      params: Map<String, dynamic>.from(json['params']),
      order: PaymentOrderInfo.fromJson(json['order']),
    );
  }
}

class PaymentOrderInfo {
  final String orderNumber;
  final double finalAmount;
  final String goodsName;

  PaymentOrderInfo({
    required this.orderNumber,
    required this.finalAmount,
    required this.goodsName,
  });

  factory PaymentOrderInfo.fromJson(Map<String, dynamic> json) {
    return PaymentOrderInfo(
      orderNumber: json['orderNumber'],
      finalAmount: json['finalAmount'].toDouble(),
      goodsName: json['goodsName'],
    );
  }
}

class PaymentResult {
  final bool success;
  final String message;
  final String? error;
  final String? statusCode;
  final String? resultMessage;
  final Order? order;
  final PaymentInfo? payment;

  PaymentResult({
    required this.success,
    required this.message,
    this.error,
    this.statusCode,
    this.resultMessage,
    this.order,
    this.payment,
  });

  factory PaymentResult.fromJson(Map<String, dynamic> json) {
    return PaymentResult(
      success: json['success'],
      message: json['message'],
      error: json['error'],
      statusCode: json['statusCode'],
      resultMessage: json['resultMessage'],
      order: json['order'] != null ? Order.fromJson(json['order']) : null,
      payment: json['payment'] != null ? PaymentInfo.fromJson(json['payment']) : null,
    );
  }
}

class PaymentInfo {
  final String? tid;
  final String? merchantId;
  final String? orderNumber;
  final String? amount;
  final String? paymentMethod;
  final String? authDate;
  final String? buyerName;
  final String? transactionId;  // 승인번호
  final String? cardInfo;       // 카드 정보
  final String? virtualAccountInfo; // 가상계좌 정보
  final DateTime? paidAt;       // 결제완료시각
  final CardInfo? card;
  final VirtualAccountInfo? virtualAccount;
  final PhoneInfo? phone;
  final BankTransferInfo? bankTransfer;
  final CashReceiptInfo? cashReceipt;

  PaymentInfo({
    this.tid,
    this.merchantId,
    this.orderNumber,
    this.amount,
    this.paymentMethod,
    this.authDate,
    this.buyerName,
    this.transactionId,
    this.cardInfo,
    this.virtualAccountInfo,
    this.paidAt,
    this.card,
    this.virtualAccount,
    this.phone,
    this.bankTransfer,
    this.cashReceipt,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      tid: json['tid'],
      merchantId: json['merchantId'],
      orderNumber: json['orderNumber'],
      amount: json['amount'],
      paymentMethod: json['paymentMethod'],
      authDate: json['authDate'],
      buyerName: json['buyerName'],
      card: json['card'] != null ? CardInfo.fromJson(json['card']) : null,
      virtualAccount: json['virtualAccount'] != null 
          ? VirtualAccountInfo.fromJson(json['virtualAccount']) : null,
      phone: json['phone'] != null ? PhoneInfo.fromJson(json['phone']) : null,
      bankTransfer: json['bankTransfer'] != null 
          ? BankTransferInfo.fromJson(json['bankTransfer']) : null,
      cashReceipt: json['cashReceipt'] != null 
          ? CashReceiptInfo.fromJson(json['cashReceipt']) : null,
    );
  }
}

class CardInfo {
  final String? authNo;
  final String? cardNumber;
  final bool? isInterestFree;
  final String? installmentPeriod;
  final String? cardCode;
  final String? cardName;
  final String? cardType;
  final String? cardCorpFlag;
  final bool? partialCancelAvailable;
  final String? pointUsed;
  final bool? couponUsed;
  final String? couponDiscount;

  CardInfo({
    this.authNo,
    this.cardNumber,
    this.isInterestFree,
    this.installmentPeriod,
    this.cardCode,
    this.cardName,
    this.cardType,
    this.cardCorpFlag,
    this.partialCancelAvailable,
    this.pointUsed,
    this.couponUsed,
    this.couponDiscount,
  });

  factory CardInfo.fromJson(Map<String, dynamic> json) {
    return CardInfo(
      authNo: json['authNo'],
      cardNumber: json['cardNumber'],
      isInterestFree: json['isInterestFree'],
      installmentPeriod: json['installmentPeriod'],
      cardCode: json['cardCode'],
      cardName: json['cardName'],
      cardType: json['cardType'],
      cardCorpFlag: json['cardCorpFlag'],
      partialCancelAvailable: json['partialCancelAvailable'],
      pointUsed: json['pointUsed'],
      couponUsed: json['couponUsed'],
      couponDiscount: json['couponDiscount'],
    );
  }
}

class VirtualAccountInfo {
  final String? accountNumber;
  final String? bankCode;
  final String? bankName;
  final String? depositorName;
  final String? expireDate;
  final String? expireTime;

  VirtualAccountInfo({
    this.accountNumber,
    this.bankCode,
    this.bankName,
    this.depositorName,
    this.expireDate,
    this.expireTime,
  });

  factory VirtualAccountInfo.fromJson(Map<String, dynamic> json) {
    return VirtualAccountInfo(
      accountNumber: json['accountNumber'],
      bankCode: json['bankCode'],
      bankName: json['bankName'],
      depositorName: json['depositorName'],
      expireDate: json['expireDate'],
      expireTime: json['expireTime'],
    );
  }
}

class PhoneInfo {
  final String? phoneNumber;
  final String? carrier;
  final String? bankCode;
  final String? bankName;

  PhoneInfo({
    this.phoneNumber,
    this.carrier,
    this.bankCode,
    this.bankName,
  });

  factory PhoneInfo.fromJson(Map<String, dynamic> json) {
    return PhoneInfo(
      phoneNumber: json['phoneNumber'],
      carrier: json['carrier'],
      bankCode: json['bankCode'],
      bankName: json['bankName'],
    );
  }
}

class BankTransferInfo {
  final String? bankCode;
  final String? bankName;

  BankTransferInfo({
    this.bankCode,
    this.bankName,
  });

  factory BankTransferInfo.fromJson(Map<String, dynamic> json) {
    return BankTransferInfo(
      bankCode: json['bankCode'],
      bankName: json['bankName'],
    );
  }
}

class CashReceiptInfo {
  final String? resultCode;
  final String? resultMessage;
  final String? totalAmount;
  final String? type;
  final String? issueDate;
  final String? authNumber;

  CashReceiptInfo({
    this.resultCode,
    this.resultMessage,
    this.totalAmount,
    this.type,
    this.issueDate,
    this.authNumber,
  });

  factory CashReceiptInfo.fromJson(Map<String, dynamic> json) {
    return CashReceiptInfo(
      resultCode: json['resultCode'],
      resultMessage: json['resultMessage'],
      totalAmount: json['totalAmount'],
      type: json['type'],
      issueDate: json['issueDate'],
      authNumber: json['authNumber'],
    );
  }
}

// Order 모델이 이미 있다면 이 부분은 제거하고 기존 것을 사용
class Order {
  final String id;
  final String orderNumber;
  final String userId;
  final String recipient;
  final String phone;
  final String address1;
  final String? address2;
  final String postcode;
  final String? deliveryMemo;
  final double totalAmount;
  final double discountAmount;
  final double deliveryFee;
  final double finalAmount;
  final String orderStatus;
  final String paymentStatus;
  final String paymentMethod;
  final String? paymentId;
  final DateTime? paidAt;
  final DateTime createdAt;
  final List<OrderItem> orderItems;

  Order({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.recipient,
    required this.phone,
    required this.address1,
    this.address2,
    required this.postcode,
    this.deliveryMemo,
    required this.totalAmount,
    required this.discountAmount,
    required this.deliveryFee,
    required this.finalAmount,
    required this.orderStatus,
    required this.paymentStatus,
    required this.paymentMethod,
    this.paymentId,
    this.paidAt,
    required this.createdAt,
    required this.orderItems,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'].toString(),
      orderNumber: json['orderNumber'],
      userId: json['userId'].toString(),
      recipient: json['recipient'],
      phone: json['phone'],
      address1: json['address1'],
      address2: json['address2'],
      postcode: json['postcode'],
      deliveryMemo: json['deliveryMemo'],
      totalAmount: json['totalAmount'].toDouble(),
      discountAmount: json['discountAmount'].toDouble(),
      deliveryFee: json['deliveryFee'].toDouble(),
      finalAmount: json['finalAmount'].toDouble(),
      orderStatus: json['orderStatus'],
      paymentStatus: json['paymentStatus'],
      paymentMethod: json['paymentMethod'],
      paymentId: json['paymentId'],
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
      createdAt: DateTime.parse(json['createdAt']),
      orderItems: (json['orderItems'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class OrderItem {
  final String id;
  final String productId;
  final String? skuId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String productName;
  final String? skuCode;
  final String? skuDisplayName;

  OrderItem({
    required this.id,
    required this.productId,
    this.skuId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.productName,
    this.skuCode,
    this.skuDisplayName,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'].toString(),
      productId: json['productId'].toString(),
      skuId: json['skuId']?.toString(),
      quantity: json['quantity'],
      unitPrice: json['unitPrice'].toDouble(),
      totalPrice: json['totalPrice'].toDouble(),
      productName: json['productName'],
      skuCode: json['skuCode'],
      skuDisplayName: json['skuDisplayName'],
    );
  }
}