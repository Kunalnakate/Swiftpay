import 'package:flutter/material.dart';
import '../data/mock_api/mock_api_service.dart';
import '../data/models/transaction_model.dart';

class TransactionHistoryViewModel extends ChangeNotifier {
  // Using our Singleton database!
  final MockApiService _apiService = MockApiService();

  List<TransactionModel> _transactions = [];
  bool _isLoading = true;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  TransactionHistoryViewModel() {
    loadHistory();
  }

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    // Fetches the living list of transactions
    _transactions = await _apiService.getRecentTransactions();
    
    _isLoading = false;
    notifyListeners();
  }
}