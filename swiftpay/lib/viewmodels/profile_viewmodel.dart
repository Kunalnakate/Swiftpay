import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/bank_account_model.dart';

class ProfileViewModel extends ChangeNotifier {
  final List<BankAccountModel> _linkedBanks = [
    BankAccountModel(name: 'HDFC Bank', account: '**** 1234', color: Colors.blue.shade700, balance: 45200.50),
    BankAccountModel(name: 'State Bank of India', account: '**** 5678', color: Colors.lightBlue, balance: 12400.00),
  ];

  List<BankAccountModel> get linkedBanks => _linkedBanks;

  void addBank(BankAccountModel newBank) {
    _linkedBanks.add(newBank);
    notifyListeners(); 
  }

  // ─── NEW: Method to deduct money from a specific bank! ───
  void deductBalance(BankAccountModel bank, double amount) {
    final index = _linkedBanks.indexWhere((b) => b.account == bank.account);
    if (index != -1) {
      _linkedBanks[index] = BankAccountModel(
        name: bank.name,
        account: bank.account,
        color: bank.color,
        balance: bank.balance - amount, // Subtract the money!
      );
      notifyListeners();
    }
  }

  Future<bool> changeAppPin(String currentPin, String newPin) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString('app_pin') ?? '1234';
    if (currentPin != savedPin) return false;
    await prefs.setString('app_pin', newPin);
    return true;
  }
}