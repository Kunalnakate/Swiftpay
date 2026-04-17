import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/theme_provider.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/bank_account_model.dart';
import '../widgets/pin_bottom_sheet.dart';
import 'receipt_screen.dart';

// ─── Dynamic Theme Tokens ─────────────────────────────────────────────────────
class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);

  Color get bg          => isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF);
  Color get surface     => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);

  Color get accent      => const Color(0xFF6C63FF);
  Color get accentGlow  => const Color(0x556C63FF);
  Color get expense     => const Color(0xFFFF5B79);

  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color get inputFill     => isDark ? const Color(0xFF1E2635) : const Color(0xFFF8FAFF);
  Color get inputBorder   => isDark ? const Color(0xFF2D3748) : const Color(0xFFDDE3F5);
  
  List<Color> get balanceGrad => const [Color(0xFF6C63FF), Color(0xFF8B5CF6), Color(0xFF06B6D4)];
}

class RechargeDetailScreen extends StatefulWidget {
  final String categoryId;
  final String title;
  final IconData icon;
  final Color themeColor;

  const RechargeDetailScreen({
    super.key,
    required this.categoryId,
    required this.title,
    required this.icon,
    required this.themeColor,
  });

  @override
  State<RechargeDetailScreen> createState() => _RechargeDetailScreenState();
}

class _RechargeDetailScreenState extends State<RechargeDetailScreen> {
  // ─── State: Bank Selector ───
  BankAccountModel? _selectedBank;

  // ─── State: Mobile Recharge Form ───
  String? _selectedOperator;
  Map<String, dynamic>? _selectedPlan;
  final _phoneController = TextEditingController();

  // ─── State: Generalized Bill Payment Form ───
  String? _selectedBiller;
  final _consumerController = TextEditingController();
  final _amountController = TextEditingController();

  // ─── Mock Data ───
  final List<String> _operators = ['Jio', 'Airtel', 'Vi', 'BSNL'];
  final List<Map<String, dynamic>> _mobilePlans = [
    {'id': 'p1', 'price': 299.0, 'data': '2.0 GB/day', 'validity': '28 Days', 'desc': 'Truly Unlimited Calls + SMS'},
    {'id': 'p2', 'price': 666.0, 'data': '1.5 GB/day', 'validity': '84 Days', 'desc': 'Unlimited Calls + 5G Data'},
    {'id': 'p3', 'price': 899.0, 'data': '2.5 GB/day', 'validity': '90 Days', 'desc': 'Premium OTT Subscriptions Included'},
  ];

  final Map<String, List<String>> _billers = {
    'dth': ['Tata Play', 'Airtel Digital TV', 'Dish TV', 'Sun Direct'],
    'electricity': ['Adani Electricity', 'Tata Power', 'BESCOM', 'MSEB'],
    'water': ['MCGM Water', 'Delhi Jal Board', 'BWSSB'],
    'broadband': ['JioFiber', 'Airtel Xstream', 'ACT Fibernet', 'Hathway'],
    'gas': ['Mahanagar Gas', 'Indraprastha Gas', 'Gujarat Gas'],
  };

  @override
  void dispose() {
    _phoneController.dispose();
    _consumerController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // ─── HELPER: Get Dynamic Amount ───
  double get _currentAmount {
    if (widget.categoryId == 'mobile') {
      return _selectedPlan?['price'] ?? 0.0;
    }
    return double.tryParse(_amountController.text) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);
    
    // Auto-select the first bank if none is selected yet
    final linkedBanks = context.watch<ProfileViewModel>().linkedBanks;
    if (_selectedBank == null && linkedBanks.isNotEmpty) {
      _selectedBank = linkedBanks.first;
    }

    // Determine if we should show the bottom payment bar
    final showPayBar = widget.categoryId != 'mobile' || _selectedPlan != null;

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg, elevation: 0, surfaceTintColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
            decoration: BoxDecoration(color: t.cardGlass, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.borderGlass, width: 1)),
            child: Icon(Icons.arrow_back_ios_new_rounded, color: t.textSecondary, size: 18),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, color: widget.themeColor, size: 22),
            const SizedBox(width: 8),
            Text(widget.title, style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.4)),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // ─── DYNAMIC FORM ───
          widget.categoryId == 'mobile' 
              ? _buildMobileForm(t) 
              : _buildGeneralizedBillForm(t),
          
          // ─── STICKY PAY BUTTON & BANK SELECTOR ───
          if (showPayBar && _selectedBank != null)
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                decoration: BoxDecoration(
                  color: t.surface,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Bank Selector UI
                    Row(
                      children: [
                        CircleAvatar(radius: 14, backgroundColor: _selectedBank!.color.withOpacity(0.15), child: Icon(Icons.account_balance_rounded, color: _selectedBank!.color, size: 14)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('Paying from ${_selectedBank!.name} (${_selectedBank!.account.substring(_selectedBank!.account.length - 4)})', style: TextStyle(color: t.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                        GestureDetector(
                          onTap: () => _showPayingFromSheet(linkedBanks, t),
                          child: Text('Change', style: TextStyle(color: t.accent, fontWeight: FontWeight.bold, fontSize: 13)),
                        )
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildPayButton(t),
                  ],
                ),
              ).animate().slideY(begin: 1.0, duration: 400.ms, curve: Curves.easeOutBack),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, _AppTheme t) {
    return Text(title, style: TextStyle(color: t.textSecondary, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5));
  }

  // ─── BOTTOM SHEET: Bank Selector ───
  void _showPayingFromSheet(List<BankAccountModel> banks, _AppTheme t) {
    showModalBottomSheet(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Bank Account', style: TextStyle(color: t.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...banks.map((bank) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: bank.color.withOpacity(0.15), child: Icon(Icons.account_balance_rounded, color: bank.color)),
              title: Text(bank.name, style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold)),
              subtitle: Text('A/c No. ${bank.account}', style: TextStyle(color: t.textSecondary)),
              trailing: _selectedBank == bank ? Icon(Icons.check_circle_rounded, color: t.accent) : null,
              onTap: () {
                setState(() => _selectedBank = bank);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  // ─── GENERALIZED BILL FORM (Electricity, Water, DTH) ───
  Widget _buildGeneralizedBillForm(_AppTheme t) {
    final billerList = _billers[widget.categoryId] ?? ['Generic Provider'];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 160), 
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Select Provider', t),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: billerList.map((biller) {
                final isSelected = _selectedBiller == biller;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ChoiceChip(
                    label: Text(biller, style: TextStyle(color: isSelected ? Colors.white : t.textPrimary, fontWeight: FontWeight.bold)),
                    selected: isSelected,
                    selectedColor: widget.themeColor,
                    backgroundColor: t.cardGlass,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? widget.themeColor : t.borderGlass)),
                    onSelected: (selected) => setState(() => _selectedBiller = biller),
                  ),
                );
              }).toList(),
            ),
          ).animate().fade().slideX(),

          const SizedBox(height: 24),
          _buildSectionHeader('Consumer / Account Number', t),
          const SizedBox(height: 12),
          TextField(
            controller: _consumerController,
            style: TextStyle(color: t.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: 'Enter Account ID',
              hintStyle: TextStyle(color: t.textSecondary.withOpacity(0.5)),
              prefixIcon: Icon(Icons.tag_rounded, color: t.textSecondary),
              filled: true, fillColor: t.inputFill,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: t.inputBorder)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: t.inputBorder)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: widget.themeColor, width: 2)),
            ),
          ).animate(delay: 100.ms).fade().slideX(),

          const SizedBox(height: 24),
          _buildSectionHeader('Bill Amount', t),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(color: t.textPrimary, fontSize: 24, fontWeight: FontWeight.w800),
            decoration: InputDecoration(
              hintText: '₹ 0.00',
              hintStyle: TextStyle(color: t.textSecondary.withOpacity(0.5), fontSize: 24),
              prefixIcon: Icon(Icons.currency_rupee_rounded, color: t.textSecondary, size: 24),
              filled: true, fillColor: t.inputFill,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: t.inputBorder)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: t.inputBorder)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: widget.themeColor, width: 2)),
            ),
            onChanged: (val) => setState(() {}), // Trigger rebuild to update Pay button text
          ).animate(delay: 200.ms).fade().slideX(),
        ],
      ),
    );
  }

  // ─── MOBILE RECHARGE FORM (Plans & SIMs) ───
  Widget _buildMobileForm(_AppTheme t) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Enter Mobile Number', t),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            style: TextStyle(color: t.textPrimary, fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 2),
            decoration: InputDecoration(
              hintText: '98765 43210',
              hintStyle: TextStyle(color: t.textSecondary.withOpacity(0.5), letterSpacing: 2),
              prefixIcon: Icon(Icons.phone_iphone_rounded, color: t.textSecondary),
              filled: true, fillColor: t.inputFill,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: t.inputBorder)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: t.inputBorder)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: t.accent, width: 2)),
              counterText: "",
            ),
          ).animate().fade().slideX(),

          const SizedBox(height: 24),
          _buildSectionHeader('Select Operator', t),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _operators.map((operator) {
                final isSelected = _selectedOperator == operator;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ChoiceChip(
                    label: Text(operator, style: TextStyle(color: isSelected ? Colors.white : t.textPrimary, fontWeight: FontWeight.bold)),
                    selected: isSelected,
                    selectedColor: t.accent,
                    backgroundColor: t.cardGlass,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? t.accent : t.borderGlass)),
                    onSelected: (selected) {
                      setState(() {
                        _selectedOperator = operator;
                        _selectedPlan = null; 
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ).animate().fade().slideX(begin: 0.1),

          if (_selectedOperator != null) ...[
            const SizedBox(height: 32),
            _buildSectionHeader('Recommended Plans', t),
            const SizedBox(height: 16),
            ..._mobilePlans.map((plan) => _buildPlanCard(plan, t)),
          ]
        ],
      ),
    );
  }

  // ─── INDIVIDUAL PLAN CARD ───
  Widget _buildPlanCard(Map<String, dynamic> plan, _AppTheme t) {
    final isSelected = _selectedPlan?['id'] == plan['id'];
    return GestureDetector(
      onTap: () => setState(() => _selectedPlan = plan),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? t.accent.withOpacity(0.05) : t.cardGlass,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? t.accent : t.borderGlass, width: isSelected ? 2 : 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: t.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text('₹${plan['price'].toStringAsFixed(0)}', style: TextStyle(color: t.accent, fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.data_usage_rounded, size: 14, color: t.textSecondary),
                      const SizedBox(width: 4),
                      Text(plan['data'], style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(width: 12),
                      Icon(Icons.calendar_month_rounded, size: 14, color: t.textSecondary),
                      const SizedBox(width: 4),
                      Text(plan['validity'], style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(plan['desc'], style: TextStyle(color: t.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, color: t.accent),
          ],
        ),
      ),
    ).animate().fade().slideY(begin: 0.1);
  }

  // ─── FINAL PAY BUTTON ───
  Widget _buildPayButton(_AppTheme t) {
    return GestureDetector(
      onTap: () => _processPayment(t),
      child: Container(
        width: double.infinity, height: 58,
        decoration: BoxDecoration(gradient: LinearGradient(colors: t.balanceGrad), borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: t.accentGlow, blurRadius: 24, offset: const Offset(0, 8))]),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text('Pay ₹${_currentAmount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
          ],
        ),
      ),
    );
  }

  // ─── PROCESSING LOGIC ───
  void _processPayment(_AppTheme t) {
    final amount = _currentAmount;

    // 1. Validations
    if (amount <= 0) return;
    
    if (widget.categoryId == 'mobile') {
      if (_phoneController.text.length < 10) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Enter a valid 10-digit number'), backgroundColor: t.expense));
        return;
      }
    } else {
      if (_selectedBiller == null || _consumerController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Please select a provider and enter your Account ID'), backgroundColor: t.expense));
        return;
      }
    }

    // 2. Check Bank Balance
    if (_selectedBank != null && amount > _selectedBank!.balance) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Insufficient balance in selected bank!'), backgroundColor: t.expense));
      return;
    }

    // 3. Launch PIN Sheet
    showModalBottomSheet(
      context: context, isScrollControlled: true, isDismissible: false, backgroundColor: Colors.transparent,
      builder: (_) => PinBottomSheet(
        amount: amount,
        title: 'Enter PIN for ${_selectedBank?.name ?? "Bank"}',
        onSuccess: () {
          // Dynamic Transaction setup based on category
          final isMobile = widget.categoryId == 'mobile';
          final txId = 'REC${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
          
          final tx = TransactionModel(
            id: txId,
            type: isMobile ? TransactionType.recharge : TransactionType.billPay, // Dynamic Enum!
            recipientName: isMobile ? '${_selectedOperator!} Recharge' : '${_selectedBiller!} Bill',
            amount: amount,
            date: DateTime.now(),
            status: TransactionStatus.success,
            note: isMobile 
                ? 'Num: ${_phoneController.text} | ${_selectedPlan!['validity']}'
                : 'A/c: ${_consumerController.text}',
          );

          // Deduct from specific Bank
          if (_selectedBank != null) {
            context.read<ProfileViewModel>().deductBalance(_selectedBank!, amount);
          }

          // Save to history & deduct global balance
          context.read<HomeViewModel>().registerSuccessfulPayment(amount, tx);

          // Go to Receipt
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => ReceiptScreen(
                recipientName: isMobile ? '${_selectedOperator!} Mobile' : '${_selectedBiller!} Bill',
                amount: amount,
                transactionId: txId,
                date: DateTime.now().toString().substring(0, 16),
              ),
              transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
            ),
          );
        },
      ),
    );
  }
}