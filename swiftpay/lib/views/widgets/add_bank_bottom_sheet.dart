import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/theme_provider.dart';

// ─── Dynamic Theme Tokens ─────────────────────────────────────────────────────
class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);
  Color get surface => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);
  Color get accent      => const Color(0xFF6C63FF);
  Color get income      => const Color(0xFF00D4A3);
  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  List<Color> get balanceGrad => const [Color(0xFF6C63FF), Color(0xFF8B5CF6), Color(0xFF06B6D4)];
}

enum _SheetState { select, verifying, success }

class AddBankBottomSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onBankAdded;
  const AddBankBottomSheet({super.key, required this.onBankAdded});

  @override
  State<AddBankBottomSheet> createState() => _AddBankBottomSheetState();
}

class _AddBankBottomSheetState extends State<AddBankBottomSheet> {
  _SheetState _currentState = _SheetState.select;
  Map<String, dynamic>? _selectedBank;
  String _loadingText = 'Verifying mobile number...';

  final List<Map<String, dynamic>> _banks = [
    {'name': 'HDFC Bank', 'color': Colors.blue.shade700},
    {'name': 'SBI', 'color': Colors.lightBlue},
    {'name': 'ICICI Bank', 'color': Colors.orange.shade700},
    {'name': 'Axis Bank', 'color': Colors.red.shade800},
    {'name': 'Kotak', 'color': Colors.redAccent},
    {'name': 'Yes Bank', 'color': Colors.teal},
  ];

  void _onBankSelected(Map<String, dynamic> bank) async {
    setState(() {
      _selectedBank = bank;
      _currentState = _SheetState.verifying;
    });

    // Simulate UPI SMS Verification
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _loadingText = 'Fetching accounts linked to +91 98765 43210...');

    // Simulate Bank Fetching
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _currentState = _SheetState.success);

    // Close and pass data back
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    Navigator.pop(context);
    widget.onBankAdded({
      'name': bank['name'],
      'color': bank['color'],
      'account': '**** ${DateTime.now().millisecond.toString().padLeft(4, '0')}', // Random account number
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: _buildCurrentState(t),
        ),
      ),
    );
  }

  Widget _buildCurrentState(_AppTheme t) {
    switch (_currentState) {
      case _SheetState.select:
        return _buildSelectView(t);
      case _SheetState.verifying:
        return _buildVerifyingView(t);
      case _SheetState.success:
        return _buildSuccessView(t);
    }
  }

  Widget _buildSelectView(_AppTheme t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      key: const ValueKey('select'),
      children: [
        Container(width: 40, height: 4, decoration: BoxDecoration(color: t.borderGlass, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 24),
        Text('Select Your Bank', style: TextStyle(color: t.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('We will securely link your account via UPI', style: TextStyle(color: t.textSecondary, fontSize: 14)),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.85
          ),
          itemCount: _banks.length,
          itemBuilder: (context, index) {
            final bank = _banks[index];
            return GestureDetector(
              onTap: () => _onBankSelected(bank),
              child: Container(
                decoration: BoxDecoration(
                  color: t.cardGlass, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.borderGlass)
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(backgroundColor: (bank['color'] as Color).withOpacity(0.15), child: Icon(Icons.account_balance, color: bank['color'])),
                    const SizedBox(height: 12),
                    Text(bank['name'], textAlign: TextAlign.center, style: TextStyle(color: t.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ).animate(delay: Duration(milliseconds: index * 50)).fade().slideY(begin: 0.1);
          },
        ),
      ],
    );
  }

  Widget _buildVerifyingView(_AppTheme t) {
    return Padding(
      key: const ValueKey('verify'),
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: t.balanceGrad)),
            child: const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms),
          const SizedBox(height: 32),
          Text(_loadingText, textAlign: TextAlign.center, style: TextStyle(color: t.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSuccessView(_AppTheme t) {
    return Padding(
      key: const ValueKey('success'),
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(shape: BoxShape.circle, color: t.income.withOpacity(0.15), border: Border.all(color: t.income.withOpacity(0.4), width: 2)),
            child: Icon(Icons.check_rounded, color: t.income, size: 40),
          ).animate().scale(curve: Curves.easeOutBack),
          const SizedBox(height: 24),
          Text('Bank Linked!', style: TextStyle(color: t.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('${_selectedBank?['name']} is ready for payments.', style: TextStyle(color: t.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }
}