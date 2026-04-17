import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/send_money_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/theme_provider.dart';
import '../../viewmodels/profile_viewmodel.dart'; 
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
  Color get accentLight => const Color(0xFF9D97FF);
  Color get income      => const Color(0xFF00D4A3);
  Color get expense     => const Color(0xFFFF5B79);

  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color get inputFill     => isDark ? const Color(0xFF1E2635) : const Color(0xFFF8FAFF);
  Color get inputBorder   => isDark ? const Color(0xFF2D3748) : const Color(0xFFDDE3F5);

  List<Color> get balanceGrad => const [
        Color(0xFF6C63FF),
        Color(0xFF8B5CF6),
        Color(0xFF06B6D4),
      ];

  List<BoxShadow> get cardShadow => isDark
      ? []
      : [
          BoxShadow(
            color: const Color(0xFF6C63FF).withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ];
}

// ─── Send Money Screen ────────────────────────────────────────────────────────
class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _recipientController = TextEditingController();
  final _amountController    = TextEditingController();
  final _noteController      = TextEditingController();
  
  BankAccountModel? _selectedBank;

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showContactsSheet(BuildContext context, _AppTheme t) {
    final contacts = context.read<SendMoneyViewModel>().recentContacts;

    showModalBottomSheet(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Select from Contacts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: t.textPrimary)),
            const SizedBox(height: 16),
            ...contacts.map((contact) => ListTile(
              leading: CircleAvatar(
                backgroundColor: contact.avatarColor,
                child: Text(contact.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              title: Text(contact.name, style: TextStyle(fontWeight: FontWeight.bold, color: t.textPrimary)),
              subtitle: Text(contact.upiId, style: TextStyle(color: t.textSecondary)),
              onTap: () {
                setState(() {
                  _recipientController.text = contact.upiId;
                });
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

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
              trailing: _selectedBank?.account == bank.account ? Icon(Icons.check_circle_rounded, color: t.accent) : null,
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

  @override
  Widget build(BuildContext context) {
    final themeProvider  = context.watch<ThemeProvider>();
    final isDark         = themeProvider.themeMode == ThemeMode.dark;
    final t              = _AppTheme(isDark);
    
    final linkedBanks = context.watch<ProfileViewModel>().linkedBanks;
    if (_selectedBank == null && linkedBanks.isNotEmpty) {
      _selectedBank = linkedBanks.first;
    }

    final currentBalance = _selectedBank?.balance ?? context.read<HomeViewModel>().user?.balance ?? 0.0;

    return Scaffold(
      backgroundColor: t.bg,
      appBar: _buildAppBar(t, isDark),
      body: Consumer<SendMoneyViewModel>(
        builder: (context, vm, _) {
          switch (vm.paymentState) {
            case PaymentState.processing:
              return _buildProcessingView(t);
            case PaymentState.success:
              return _buildSuccessView(context, t);
            case PaymentState.failed:
              return _buildFailedView(context, vm, t);
            case PaymentState.idle:
            default:
              return _buildInputForm(context, vm, t, currentBalance, linkedBanks);
          }
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(_AppTheme t, bool isDark) {
    return AppBar(
      backgroundColor: t.bg,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.only(left: 16),
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: t.cardGlass,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: t.borderGlass, width: 1),
          ),
          child: Icon(Icons.arrow_back_ios_new_rounded, color: t.textSecondary, size: 18),
        ),
      ),
      title: Text('Send Money', style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.4)),
      centerTitle: true,
    );
  }

  Widget _buildInputForm(BuildContext context, SendMoneyViewModel vm, _AppTheme t, double currentBalance, List<BankAccountModel> banks) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(label: 'Recipient', t: t).animate().fade().slideY(begin: 0.1, end: 0),
          const SizedBox(height: 10),
          _StyledField(
            controller: _recipientController,
            t: t,
            hint: 'UPI ID or Name',
            prefixIcon: Icons.person_outline_rounded,
            suffixIcon: IconButton(icon: Icon(Icons.contacts_rounded, color: t.accent), onPressed: () => _showContactsSheet(context, t)),
          ).animate(delay: 60.ms).fade().slideY(begin: 0.1, end: 0),

          const SizedBox(height: 28),
          _SectionLabel(label: 'Amount', t: t).animate(delay: 100.ms).fade().slideY(begin: 0.1, end: 0),
          const SizedBox(height: 10),
          _AmountCard(controller: _amountController, currentBalance: currentBalance, t: t).animate(delay: 140.ms).fade().slideY(begin: 0.1, end: 0),

          const SizedBox(height: 28),
          _SectionLabel(label: 'Note (Optional)', t: t).animate(delay: 180.ms).fade().slideY(begin: 0.1, end: 0),
          const SizedBox(height: 10),
          _StyledField(controller: _noteController, t: t, hint: 'What\'s this for?', prefixIcon: Icons.edit_note_rounded).animate(delay: 220.ms).fade().slideY(begin: 0.1, end: 0),

          const SizedBox(height: 32),
          if (vm.errorMessage != null)
            Container(
              width: double.infinity, margin: const EdgeInsets.only(bottom: 20), padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: t.expense.withOpacity(0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: t.expense.withOpacity(0.3))),
              child: Row(children: [
                Icon(Icons.error_outline_rounded, color: t.expense, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(vm.errorMessage!, style: TextStyle(color: t.expense, fontWeight: FontWeight.w600, fontSize: 13))),
              ]),
            ).animate().shake(),

          if (_selectedBank != null)
            Container(
              margin: const EdgeInsets.only(bottom: 24), padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: t.cardGlass, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.borderGlass)),
              child: Row(children: [
                CircleAvatar(radius: 18, backgroundColor: _selectedBank!.color.withOpacity(0.15), child: Icon(Icons.account_balance_rounded, color: _selectedBank!.color, size: 18)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Paying from', style: TextStyle(color: t.textSecondary, fontSize: 12)),
                  Text('${_selectedBank!.name} • ${_selectedBank!.account.substring(_selectedBank!.account.length - 4)}', style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                ])),
                TextButton(onPressed: () => _showPayingFromSheet(banks, t), child: Text('Change', style: TextStyle(color: t.accent, fontWeight: FontWeight.bold)))
              ]),
            ).animate(delay: 250.ms).fade().slideY(begin: 0.1, end: 0),

          _PayButton(t: t, onTap: () => _onPayTapped(context, vm, currentBalance))
              .animate(delay: 280.ms).fade().slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  void _onPayTapped(BuildContext context, SendMoneyViewModel vm, double currentBalance) {
    FocusScope.of(context).unfocus();
    final recipient = _recipientController.text.trim();
    final amount    = double.tryParse(_amountController.text) ?? 0.0;
    final note      = _noteController.text.trim();

    if (recipient.isEmpty || amount <= 0 || amount > currentBalance) {
      vm.sendMoney(recipient: recipient, amount: amount, currentBalance: currentBalance, note: note);
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      builder: (_) => PinBottomSheet(
        amount: amount,
        title: 'Enter PIN for ${_selectedBank?.name ?? "Bank"}',
        onSuccess: () => vm.sendMoney(
          recipient: recipient,
          amount: amount,
          currentBalance: currentBalance,
          note: note,
          onSuccess: () {
            // FIX: One-time deduction calls
            if (_selectedBank != null) {
              context.read<ProfileViewModel>().deductBalance(_selectedBank!, amount);
            }
            if (vm.lastTransaction != null) {
              // Deduplication in registerSuccessfulPayment handles the rest
              context.read<HomeViewModel>().registerSuccessfulPayment(amount, vm.lastTransaction!);
            }
          },
        ),
      ),
    );
  }

  Widget _buildProcessingView(_AppTheme t) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: t.balanceGrad), boxShadow: [BoxShadow(color: t.accentGlow, blurRadius: 28)]),
          child: const Padding(padding: EdgeInsets.all(22), child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white)),
        ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms),
        const SizedBox(height: 32),
        Text('Processing Payment…', style: TextStyle(color: t.textPrimary, fontSize: 20, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _buildSuccessView(BuildContext context, _AppTheme t) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(shape: BoxShape.circle, color: t.income.withOpacity(0.15), border: Border.all(color: t.income.withOpacity(0.4))),
            child: Icon(Icons.check_rounded, color: t.income, size: 52),
          ).animate().scale(curve: Curves.easeOutBack).fade(),
          const SizedBox(height: 28),
          Text('Payment Successful!', style: TextStyle(color: t.textPrimary, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 48),
          _GradientButton(
            t: t, label: 'View E-Receipt', icon: Icons.receipt_long_rounded, 
            onTap: () => Navigator.push(context, _fadeRoute(ReceiptScreen(
              recipientName: _recipientController.text.trim(),
              amount: double.tryParse(_amountController.text) ?? 0.0,
              transactionId: 'TXN${DateTime.now().millisecondsSinceEpoch}',
              date: DateTime.now().toString().substring(0, 16),
            ))),
          ),
          const SizedBox(height: 16),
          _GradientButton(
            t: t, label: 'Done', icon: Icons.home_rounded,
            onTap: () {
              context.read<SendMoneyViewModel>().reset();
              Navigator.pop(context);
            },
          ),
        ]),
      ),
    );
  }

  Widget _buildFailedView(BuildContext context, SendMoneyViewModel vm, _AppTheme t) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.close_rounded, color: t.expense, size: 80).animate().shake(),
          const SizedBox(height: 28),
          Text('Payment Failed', style: TextStyle(color: t.textPrimary, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(vm.errorMessage ?? 'Please try again.', textAlign: TextAlign.center, style: TextStyle(color: t.textSecondary)),
          const SizedBox(height: 48),
          _GradientButton(t: t, label: 'Try Again', icon: Icons.refresh_rounded, onTap: vm.reset),
        ]),
      ),
    );
  }
}

// ─── Amount Card ──────────────────────────────────────────────────────────────
class _AmountCard extends StatelessWidget {
  final TextEditingController controller;
  final double currentBalance;
  final _AppTheme t;
  const _AmountCard({required this.controller, required this.currentBalance, required this.t});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: t.cardGlass, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.borderGlass)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('₹', style: TextStyle(color: t.textSecondary, fontSize: 36)),
          Flexible(child: IntrinsicWidth(child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(color: t.textPrimary, fontSize: 48, fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(hintText: '0', border: InputBorder.none),
          ))),
        ]),
        const Divider(),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.account_balance_wallet_outlined, color: t.textSecondary, size: 15),
          const SizedBox(width: 6),
          Text('Available: ₹${currentBalance.toStringAsFixed(2)}', style: TextStyle(color: t.income, fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }
}

// ─── Styled Components ────────────────────────────────────────────────────────
class _StyledField extends StatelessWidget {
  final TextEditingController controller;
  final _AppTheme t;
  final String hint;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  const _StyledField({required this.controller, required this.t, required this.hint, required this.prefixIcon, this.suffixIcon});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: TextStyle(color: t.textPrimary),
      decoration: InputDecoration(
        hintText: hint, prefixIcon: Icon(prefixIcon), suffixIcon: suffixIcon,
        filled: true, fillColor: t.inputFill, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final _AppTheme t;
  const _SectionLabel({required this.label, required this.t});
  @override
  Widget build(BuildContext context) => Text(label, style: TextStyle(color: t.textSecondary, fontWeight: FontWeight.bold));
}

class _PayButton extends StatelessWidget {
  final _AppTheme t;
  final VoidCallback onTap;
  const _PayButton({required this.t, required this.onTap});
  @override
  Widget build(BuildContext context) => _GradientButton(t: t, label: 'Pay Now', icon: Icons.send_rounded, onTap: onTap);
}

class _GradientButton extends StatelessWidget {
  final _AppTheme t;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _GradientButton({required this.t, required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity, height: 58,
        decoration: BoxDecoration(gradient: LinearGradient(colors: t.balanceGrad), borderRadius: BorderRadius.circular(18)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Colors.white), const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
        ]),
      ),
    );
  }
}

PageRoute<T> _fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
);