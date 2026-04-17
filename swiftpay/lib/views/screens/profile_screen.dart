import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/theme_provider.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../widgets/add_bank_bottom_sheet.dart'; 
import 'pin_login_screen.dart';
import '../../data/models/bank_account_model.dart';

// ─── Dynamic Theme Tokens ─────────────────────────────────────────────────────
class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);

  Color get bg      => isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF);
  Color get surface => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);

  Color get accent      => const Color(0xFF6C63FF);
  Color get accentGlow  => const Color(0x556C63FF);
  Color get expense     => const Color(0xFFFF5B79);
  Color get income      => const Color(0xFF00D4A3); 

  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  List<Color> get balanceGrad => const [Color(0xFF6C63FF), Color(0xFF8B5CF6), Color(0xFF06B6D4)];
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);

    final user = context.read<HomeViewModel>().user;

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: t.textPrimary),
        title: Text('My Profile', style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            // Avatar Info (Animations kept light!)
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: t.balanceGrad),
                      boxShadow: [BoxShadow(color: t.accentGlow, blurRadius: 24, offset: const Offset(0, 8))],
                    ),
                    child: const Center(child: Text('K', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold))),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 16),
                  Text(user?.name ?? 'User Name', style: TextStyle(color: t.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: t.cardGlass, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.borderGlass, width: 1)),
                    child: Text(user?.upiId ?? 'upi@id', style: TextStyle(color: t.textSecondary, fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // ─── Settings Tiles ─────────────────────────────
            _buildSectionHeader('Account Settings', t),
            const SizedBox(height: 12),
            
            _buildGlassTile(
              t: t,
              icon: Icons.account_balance_rounded,
              title: 'Bank Accounts',
              subtitle: 'Manage your linked banks',
              onTap: () => _showBanksBottomSheet(context, t),
            ),
            _buildGlassTile(
              t: t,
              icon: Icons.qr_code_rounded,
              title: 'My QR Code',
              subtitle: 'View and share your QR',
              onTap: () => _showMyQR(context, "upi://pay?pa=${user?.upiId ?? 'unknown'}&pn=${user?.name ?? 'User'}", t),
            ),
            
            const SizedBox(height: 24),
            _buildSectionHeader('Preferences & Security', t),
            const SizedBox(height: 12),

            _buildGlassTile(
              t: t,
              icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              title: 'App Theme',
              subtitle: isDark ? 'Dark Mode Active' : 'Light Mode Active',
              trailing: Switch(value: isDark, activeThumbColor: t.accent, onChanged: (value) => themeProvider.toggleTheme()),
            ),
            _buildGlassTile(
              t: t,
              icon: Icons.lock_outline_rounded,
              title: 'Change App PIN',
              subtitle: 'Update your 4-digit security PIN',
              onTap: () => _showChangePinDialog(context, t),
            ),
            
            const SizedBox(height: 32),
            
            // ─── LOGOUT BUTTON ─────────────────────────────
            GestureDetector(
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  _fadeRoute(const PinLoginScreen()),
                  (Route<dynamic> route) => false,
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(color: t.expense.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: t.expense.withOpacity(0.3), width: 1)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout_rounded, color: t.expense),
                    const SizedBox(width: 8),
                    Text('Log Out', style: TextStyle(color: t.expense, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ─── Dialogs & Bottom Sheets ──────────────────────────────────────────────

  void _showBanksBottomSheet(BuildContext context, _AppTheme t) {
    // Read the linked banks from the global ViewModel
    final linkedBanks = context.read<ProfileViewModel>().linkedBanks;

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
            Text('Linked Bank Accounts', style: TextStyle(color: t.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Render banks using the robust BankAccountModel
            ...linkedBanks.map((bank) => _buildBankTile(bank, t)),
            
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: t.accent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.pop(context); // Close the list view first
                  _triggerAddBankFlow();  // Open the interactive Add Bank sheet
                },
                icon: Icon(Icons.add, color: t.accent),
                label: Text('Add New Bank Account', style: TextStyle(color: t.accent, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

 void _triggerAddBankFlow() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddBankBottomSheet(
        onBankAdded: (newBankMap) {
          final newBankModel = BankAccountModel(
            name: newBankMap['name'],
            account: newBankMap['account'],
            color: newBankMap['color'],
            balance: 15000.0 + (DateTime.now().millisecond * 10), // <-- Gives new banks a random balance!
          );

          context.read<ProfileViewModel>().addBank(newBankModel);
          
          Future.delayed(const Duration(milliseconds: 600), () {
            if (!mounted) return;
            final isDark = context.read<ThemeProvider>().themeMode == ThemeMode.dark;
            _showBanksBottomSheet(context, _AppTheme(isDark));
          });
        },
      ),
    );
  }

  void _showMyQR(BuildContext context, String upiData, _AppTheme t) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Center(child: Text('My UPI QR', style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold))),
        content: Container(
          width: 250, height: 250,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Center(child: QrImageView(data: upiData, version: QrVersions.auto, size: 200.0, backgroundColor: Colors.white)),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Close', style: TextStyle(color: t.accent, fontWeight: FontWeight.bold)))],
      ),
    );
  }

  void _showChangePinDialog(BuildContext context, _AppTheme t) {
    final oldPinController = TextEditingController();
    final newPinController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Change App PIN', style: TextStyle(color: t.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              style: TextStyle(color: t.textPrimary),
              decoration: InputDecoration(labelText: 'Current PIN', labelStyle: TextStyle(color: t.textSecondary)),
            ),
            TextField(
              controller: newPinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              style: TextStyle(color: t.textPrimary),
              decoration: InputDecoration(labelText: 'New 4-Digit PIN', labelStyle: TextStyle(color: t.textSecondary)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: t.accent),
            onPressed: () async {
              final success = await context.read<ProfileViewModel>().changeAppPin(
                oldPinController.text, newPinController.text
              );
              Navigator.pop(dialogContext); 
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? "PIN Changed Successfully!" : "Incorrect Current PIN!"),
                  backgroundColor: success ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Update PIN'),
          )
        ],
      ),
    );
  }

  // --- Helpers (UI Builders) ---
  Widget _buildSectionHeader(String title, _AppTheme t) {
    return Align(alignment: Alignment.centerLeft, child: Text(title, style: TextStyle(color: t.textPrimary, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3)));
  }

  Widget _buildGlassTile({required _AppTheme t, required IconData icon, required String title, required String subtitle, Widget? trailing, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: t.cardGlass, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.borderGlass, width: 1),
        boxShadow: t.isDark ? [] : [BoxShadow(color: t.accent.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: t.accent.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: t.accent, size: 24)),
        title: Text(title, style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
        subtitle: Text(subtitle, style: TextStyle(color: t.textSecondary, fontSize: 13)),
        trailing: trailing ?? Icon(Icons.arrow_forward_ios_rounded, color: t.textSecondary.withOpacity(0.5), size: 16),
        onTap: onTap,
      ),
    );
  }

  // UPGRADED: Now accepts BankAccountModel!
  Widget _buildBankTile(BankAccountModel bank, _AppTheme t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: t.cardGlass,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderGlass),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: bank.color.withOpacity(0.15),
            child: Icon(Icons.account_balance_rounded, color: bank.color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bank.name, style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                Text('A/c No. ${bank.account}', style: TextStyle(color: t.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: t.income.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text('Linked', style: TextStyle(color: t.income, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ─── Navigation Helper ────────────────────────────────────────────────────────
PageRoute<T> _fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    transitionDuration: const Duration(milliseconds: 300),
  );
}