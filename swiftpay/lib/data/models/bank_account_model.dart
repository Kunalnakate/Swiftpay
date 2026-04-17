import 'package:flutter/material.dart';

class BankAccountModel {
  final String name;
  final String account;
  final Color color;
  final double balance; // <-- NEW: Every bank now has its own balance!

  BankAccountModel({
    required this.name,
    required this.account,
    required this.color,
    required this.balance, 
  });
}