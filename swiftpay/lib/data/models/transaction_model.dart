enum TransactionStatus { processing, success, failed }
enum TransactionType { send, receive, recharge, billPay }

class TransactionModel {
  final String id;
  final String recipientName;
  final double amount;
  final DateTime date;
  final TransactionStatus status;
  final TransactionType type;
  final String? note; // Optional note as requested in the PDF

  TransactionModel({
    required this.id,
    required this.recipientName,
    required this.amount,
    required this.date,
    required this.status,
    required this.type,
    this.note,
  });
}