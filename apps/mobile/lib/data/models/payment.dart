import 'package:flutter/foundation.dart';

enum PaymentStatus { paid, due }

@immutable
final class Payment {
  const Payment({
    required this.id,
    required this.orderId,
    required this.memberId,
    required this.amount,
    required this.status,
    this.paidAt,
    this.method = 'UPI (mock)',
  });

  factory Payment.fromJson(Map<String, Object?> json) => Payment(
    id: json['id']! as String,
    orderId: json['orderId']! as String,
    memberId: json['memberId']! as String,
    amount: (json['amount']! as num).toInt(),
    status: PaymentStatus.values.byName(json['status']! as String),
    paidAt: json['paidAt'] == null
        ? null
        : DateTime.parse(json['paidAt']! as String),
    method: (json['method'] as String?) ?? 'UPI (mock)',
  );

  final String id;
  final String orderId;
  final String memberId;
  final int amount;
  final PaymentStatus status;
  final DateTime? paidAt;
  final String method;

  Payment copyWith({
    String? id,
    String? orderId,
    String? memberId,
    int? amount,
    PaymentStatus? status,
    DateTime? paidAt,
    bool clearPaidAt = false,
    String? method,
  }) {
    return Payment(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      memberId: memberId ?? this.memberId,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
      method: method ?? this.method,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'orderId': orderId,
    'memberId': memberId,
    'amount': amount,
    'status': status.name,
    'paidAt': paidAt?.toIso8601String(),
    'method': method,
  };
}
