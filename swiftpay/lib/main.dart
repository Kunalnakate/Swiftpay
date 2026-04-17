import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/send_money_viewmodel.dart';
import 'viewmodels/transaction_history_viewmodel.dart';
import 'viewmodels/recharge_viewmodel.dart';
import 'viewmodels/theme_provider.dart'; // <-- 1. Added Theme import
import 'viewmodels/profile_viewmodel.dart';

import 'views/screens/pin_login_screen.dart';
import 'viewmodels/analytics_viewmodel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => SendMoneyViewModel()),
        ChangeNotifierProvider(create: (_) => TransactionHistoryViewModel()),
        ChangeNotifierProvider(create: (_) => RechargeViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => AnalyticsViewModel()),
         // <-- 2. Added Theme Provider
      ],
      // 3. Listen to ThemeProvider here!
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'SwiftPay', 
            debugShowCheckedModeBanner: false,
            
            theme: ThemeData.light(useMaterial3: true).copyWith(
              primaryColor: Colors.deepPurple,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            ),
            darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
              primaryColor: Colors.deepPurple,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.deepPurple, 
                brightness: Brightness.dark,
              ),
            ),
            themeMode: themeProvider.themeMode, // <-- 4. App now reacts to the toggle!
            
            home: const PinLoginScreen(), 
          );
        }
      ),
    );
  }
}