import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/transaction_model.dart';

class MockApiService {
  static final MockApiService _instance = MockApiService._internal();
  factory MockApiService() => _instance;
  MockApiService._internal();

  UserModel _mockUser = UserModel(
    id: 'user_123',
    name: 'Kunal Kishor Nakate',
    upiId: 'kunal@ybl',
    balance: 24500.75,
  );

  List<TransactionModel> _mockTransactions = [];
  bool _isInitialized = false;

  // --- THE NEW MEMORY SYSTEM ---

  // 1. Load data from the Hard Drive
  Future<void> _initData() async {
    if (_isInitialized) return; // Only run this once per app boot
    
    final prefs = await SharedPreferences.getInstance();

    // Load Balance
    final savedBalance = prefs.getDouble('balance');
    if (savedBalance != null) {
      _mockUser = UserModel(
        id: _mockUser.id,
        name: _mockUser.name,
        upiId: _mockUser.upiId,
        balance: savedBalance,
      );
    }

    // Load Transactions
    final savedTx = prefs.getString('transactions');
    if (savedTx != null) {
      final List<dynamic> decoded = jsonDecode(savedTx);
      _mockTransactions = decoded.map((e) => TransactionModel(
        id: e['id'],
        recipientName: e['recipientName'],
        amount: e['amount'],
        date: DateTime.parse(e['date']),
        status: TransactionStatus.values.firstWhere((s) => s.name == e['status']),
        type: TransactionType.values.firstWhere((t) => t.name == e['type']),
        note: e['note'],
      )).toList();
    } else {
      // If no data exists (first time opening app), load the defaults
      _mockTransactions = [
        TransactionModel(
          id: 'txn_001',
          recipientName: 'Amazon',
          amount: 1299.00,
          date: DateTime.now().subtract(const Duration(hours: 2)),
          status: TransactionStatus.success,
          type: TransactionType.billPay,
        ),
        TransactionModel(
          id: 'txn_002',
          recipientName: 'Rahul Sharma',
          amount: 500.00,
          date: DateTime.now().subtract(const Duration(days: 1)),
          status: TransactionStatus.success,
          type: TransactionType.send,
          note: 'Dinner split',
        ),
      ];
    }
    _isInitialized = true;
  }

  // 2. Save data to the Hard Drive
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Save Balance
    await prefs.setDouble('balance', _mockUser.balance);

    // Save Transactions (Convert to JSON string)
    final txList = _mockTransactions.map((tx) => {
      'id': tx.id,
      'recipientName': tx.recipientName,
      'amount': tx.amount,
      'date': tx.date.toIso8601String(),
      'status': tx.status.name,
      'type': tx.type.name,
      'note': tx.note,
    }).toList();

    await prefs.setString('transactions', jsonEncode(txList));
  }

  // --- EXISTING APP LOGIC ---

  Future<UserModel> getUserProfile() async {
    await _initData(); // Check hard drive first
    await Future.delayed(const Duration(milliseconds: 500)); 
    return _mockUser; 
  }

  Future<List<TransactionModel>> getRecentTransactions() async {
    await _initData(); // Check hard drive first
    await Future.delayed(const Duration(milliseconds: 500)); 
    return _mockTransactions; 
  }

  Future<TransactionModel> simulatePayment({
    required String recipient,
    required double amount,
    String? note,
  }) async {
    await _initData();
    await Future.delayed(const Duration(seconds: 3)); 

    final isSuccess = Random().nextDouble() > 0.2;

    final newTransaction = TransactionModel(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      recipientName: recipient,
      amount: amount,
      date: DateTime.now(),
      status: isSuccess ? TransactionStatus.success : TransactionStatus.failed,
      type: TransactionType.send,
      note: note,
    );

    _mockTransactions.insert(0, newTransaction);

    if (isSuccess) {
      _mockUser = UserModel(
        id: _mockUser.id,
        name: _mockUser.name,
        upiId: _mockUser.upiId,
        balance: _mockUser.balance - amount,
      );
    }

    await _saveData(); // <--- MAGIC HAPPENS HERE: Save to disk instantly!
    
    return newTransaction;
  }
}