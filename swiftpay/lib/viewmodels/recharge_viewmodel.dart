import 'package:flutter/material.dart';
import '../data/mock_api/mock_api_service.dart';
import '../data/models/transaction_model.dart';

// Independent state enum just for Recharges
enum RechargeState { idle, processing, success, failed }

class RechargeViewModel extends ChangeNotifier {
  final MockApiService _apiService = MockApiService();

  RechargeState _rechargeState = RechargeState.idle;
  String? _errorMessage;
  
  // ─── NEW: Keep track of the generated transaction! ───
  TransactionModel? _lastTransaction;

  RechargeState get rechargeState => _rechargeState;
  String? get errorMessage => _errorMessage;
  TransactionModel? get lastTransaction => _lastTransaction;

  void reset() {
    _rechargeState = RechargeState.idle;
    _errorMessage = null;
    _lastTransaction = null;
    notifyListeners();
  }

  Future<void> processRecharge({
    required String billerName,
    required String consumerNumber,
    required double amount,
    required double currentBalance,
    VoidCallback? onSuccess, // ─── NEW: Callback to trigger balance deduction ───
  }) async {
    // 1. Specific Biller Validations
    if (consumerNumber.isEmpty) {
      _errorMessage = "Please enter a valid Consumer/Mobile number.";
      notifyListeners();
      return;
    }
    if (amount <= 0 || amount > currentBalance) {
      _errorMessage = "Invalid amount or insufficient balance.";
      notifyListeners();
      return;
    }

    // 2. Trigger Processing State
    _rechargeState = RechargeState.processing;
    _errorMessage = null;
    notifyListeners();

    try {
      // 3. Hit the Mock API
      final result = await _apiService.simulatePayment(
        recipient: billerName,
        amount: amount,
        note: 'Bill Payment: $consumerNumber',
      );

      // ─── NEW: Save the transaction so the UI can use it! ───
      _lastTransaction = result;

      // 4. Update UI State
      if (result.status == TransactionStatus.success) {
        _rechargeState = RechargeState.success;
        if (onSuccess != null) onSuccess(); // Trigger global math update!
      } else {
        _rechargeState = RechargeState.failed;
        _errorMessage = "Biller server offline. Payment failed.";
      }
      
    } catch (e) {
      _rechargeState = RechargeState.failed;
      _errorMessage = "Network error occurred.";
    } finally {
      notifyListeners();
    }
  }
}