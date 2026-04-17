import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/models/transaction_model.dart';
import '../data/mock_api/mock_api_service.dart';

class HomeViewModel extends ChangeNotifier {
  // Instance of our mock backend
  final MockApiService _apiService = MockApiService();

  // Private state variables
  UserModel? _user;
  List<TransactionModel> _transactions = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Public getters for the UI to read
  UserModel? get user => _user;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Constructor automatically fetches data when the ViewModel is created
  HomeViewModel() {
    fetchDashboardData();
  }

 // Inside HomeViewModel
Future<void> fetchDashboardData() async {
  // ... loading logic
  try {
    final results = await Future.wait([
      _apiService.getUserProfile(),
      _apiService.getRecentTransactions(),
    ]);

    _user = results[0] as UserModel;
    
    // REPLACEMENT: Don't use .addAll(), use simple assignment.
    // This wipes the local "optimistic" list and replaces it with the "Server" truth.
    _transactions = results[1] as List<TransactionModel>;
    
  } catch (e) {
    _errorMessage = "Error message here";
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}

// Inside HomeViewModel
void registerSuccessfulPayment(double amount, TransactionModel tx) {
  // 1. DEDUPLICATION: This is the most important line.
  final alreadyExists = _transactions.any((existingTx) => existingTx.id == tx.id);
  
  if (alreadyExists) return; // Stop here if it's already in the list!

  // 2. Local Update (Optimistic UI)
  _transactions.insert(0, tx);
  
  if (_user != null) {
    _user = _user!.copyWith(balance: _user!.balance - amount); 
  }
  
  notifyListeners(); 
}
}