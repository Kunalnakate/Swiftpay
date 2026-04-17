import 'package:flutter/material.dart';
import '../data/models/transaction_model.dart';

class AnalyticsViewModel extends ChangeNotifier {
  // Base historical mock data so the chart looks populated
  double baseIncome = 66000.0;
  double baseExpense = 44000.0;
  
  // Historical data for [Jan, Feb, Mar] + Current Month [Apr]
  List<Map<String, double>> chartData = [
    {'income': 15000, 'expense': 8000},
    {'income': 18000, 'expense': 12000},
    {'income': 14000, 'expense': 15000},
    {'income': 19000, 'expense': 9000}, // We will dynamically add to this one!
  ];

  double get dynamicTotalIncome => baseIncome;
  double dynamicTotalExpense = 44000.0;

  void loadLiveStats(List<TransactionModel> realTransactions) {
    double newRealExpenses = 0.0;

    // Loop through the actual transactions saved on your phone's hard drive
    for (var tx in realTransactions) {
      if (tx.status == TransactionStatus.success) {
        newRealExpenses += tx.amount;
      }
    }

    // Update the Totals
    dynamicTotalExpense = baseExpense + newRealExpenses;

    // Update the Current Month (Index 3 / April) on the bar chart!
    chartData[3]['expense'] = 9000.0 + newRealExpenses;
    
    // We don't strictly need notifyListeners() here because we call this during build, 
    // but it's good practice for future expansions.
  }
}