import 'package:flutter/material.dart';

enum PaymentMethod {
  wallet('CareNear wallet', Icons.account_balance_wallet_rounded),
  card('Debit card', Icons.credit_card_rounded),
  transfer('Bank transfer', Icons.account_balance_rounded),
  ussd('USSD', Icons.dialpad_rounded);

  const PaymentMethod(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum PaymentStatus { pending, success, failed }

class PaymentResult {
  const PaymentResult({required this.reference, required this.status, required this.amount, this.message});
  final String reference;
  final PaymentStatus status;
  final int amount;
  final String? message;

  bool get isSuccess => status == PaymentStatus.success;

  factory PaymentResult.fromJson(Map<String, dynamic> j) => PaymentResult(
        reference: j['reference'] as String,
        status: PaymentStatus.values.byName(j['status'] as String),
        amount: j['amount'] as int,
        message: j['message'] as String?,
      );
}

enum TransactionType { credit, debit, refund }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
  });

  final String id;
  final String title;
  final int amount;
  final DateTime date;
  final TransactionType type;

  factory WalletTransaction.fromJson(Map<String, dynamic> j) => WalletTransaction(
        id: j['id'] as String,
        title: j['title'] as String,
        amount: j['amount'] as int,
        date: DateTime.parse(j['date'] as String),
        type: TransactionType.values.byName(j['type'] as String),
      );
}

class Wallet {
  const Wallet({required this.balance, required this.transactions});
  final int balance;
  final List<WalletTransaction> transactions;
}

class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.pricePerMonth,
    required this.includedConsults,
    required this.members,
    required this.perks,
  });

  final String id;
  final String name;
  final int pricePerMonth;
  final int includedConsults;
  final int members;
  final List<String> perks;
}
