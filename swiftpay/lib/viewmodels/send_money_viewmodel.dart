import 'package:flutter/material.dart';
import '../data/mock_api/mock_api_service.dart';
import '../data/models/transaction_model.dart';
import '../data/models/contact_model.dart';

enum PaymentState { idle, processing, success, failed }

class SendMoneyViewModel extends ChangeNotifier {
  final MockApiService _apiService = MockApiService();

  PaymentState _paymentState = PaymentState.idle;
  TransactionModel? _lastTransaction;
  String? _errorMessage;

  final List<ContactModel> _recentContacts = [
    ContactModel(name: 'Rahul Sharma', upiId: 'rahul@ybl', avatarColor: Colors.orange),
    ContactModel(name: 'Priya Patel', upiId: 'priya@okhdfcbank', avatarColor: Colors.purple),
    ContactModel(name: 'Amit Kumar', upiId: 'amitk@icici', avatarColor: Colors.teal),
    ContactModel(name: 'Neha Gupta', upiId: 'neha@sbi', avatarColor: Colors.pink),
  ];

  PaymentState get paymentState => _paymentState;
  TransactionModel? get lastTransaction => _lastTransaction;
  String? get errorMessage => _errorMessage;
  List<ContactModel> get recentContacts => _recentContacts;

  void reset() {
    _paymentState = PaymentState.idle;
    _lastTransaction = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> sendMoney({
    required String recipient,
    required double amount,
    required double currentBalance,
    String? note,
    VoidCallback? onSuccess, // <-- NEW CALLBACK
  }) async {
    if (recipient.isEmpty) {
      _errorMessage = "Please enter a valid UPI ID or name.";
      notifyListeners();
      return;
    }
    if (amount <= 0) {
      _errorMessage = "Amount must be greater than ₹0.";
      notifyListeners();
      return;
    }
    if (amount > currentBalance) {
      _errorMessage = "Insufficient balance.";
      notifyListeners();
      return;
    }

    _paymentState = PaymentState.processing;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.simulatePayment(
        recipient: recipient,
        amount: amount,
        note: note,
      );

      _lastTransaction = result;

      if (result.status == TransactionStatus.success) {
        _paymentState = PaymentState.success;
        if (onSuccess != null) onSuccess(); // <-- TRIGGER THE DEDUCTION!
      } else {
        _paymentState = PaymentState.failed;
        _errorMessage = "Bank server did not respond. Payment failed.";
      }
    } catch (e) {
      _paymentState = PaymentState.failed;
      _errorMessage = "An unexpected network error occurred.";
    } finally {
      notifyListeners();
    }
  }
}