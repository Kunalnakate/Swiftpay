import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/theme_provider.dart';
import 'send_money_screen.dart';

// ─── Dynamic Theme Tokens (Copied here for standalone use) ────────────────────
class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);

  Color get bg      => isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF);
  Color get surface => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);

  Color get accent      => const Color(0xFF6C63FF);
  Color get accentGlow  => const Color(0x556C63FF);
  Color get accentLight => const Color(0xFF9D97FF);

  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  List<Color> get balanceGrad => const [
        Color(0xFF6C63FF),
        Color(0xFF8B5CF6),
        Color(0xFF06B6D4),
      ];
}

// ─── Scan & Pay Screen ────────────────────────────────────────────────────────
class ScanPayScreen extends StatelessWidget {
  const ScanPayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);

    final user = context.read<HomeViewModel>().user;
    final upiString = "upi://pay?pa=${user?.upiId ?? 'unknown@upi'}&pn=${user?.name ?? 'User'}";

    return Scaffold(
      backgroundColor: t.bg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: t.textPrimary),
        elevation: 0,
        title: Text(
          'Scan & Pay',
          style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. The Dummy Camera Viewfinder
          Expanded(
            child: Center(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  color: t.cardGlass,
                  border: Border.all(color: t.accent.withOpacity(0.5), width: 2),
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(color: t.accentGlow, blurRadius: 40, spreadRadius: 5),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.qr_code_scanner_rounded, color: t.accent, size: 80)
                          .animate(onPlay: (controller) => controller.repeat(reverse: true))
                          .scaleXY(end: 1.05, duration: 1.seconds)
                          .tint(color: t.accentLight, duration: 1.seconds),
                      const SizedBox(height: 16),
                      Text(
                        "Align QR within frame",
                        style: TextStyle(color: t.textSecondary, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ).animate().scale(delay: 100.ms, duration: 500.ms, curve: Curves.easeOutBack).fade(),
            ),
          ),

          // 2. Bottom Controls Panel
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))
              ],
            ),
            child: Column(
              children: [
                // Simulate Scan Button (Gradient)
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      _fadeRoute(const SendMoneyScreen()),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Scanned: Merchant@UPI"),
                        backgroundColor: t.accent,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: t.balanceGrad),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: t.accentGlow, blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt_rounded, color: Colors.white),
                        SizedBox(width: 12),
                        Text(
                          'Simulate Scan',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Show My QR Button (Glass/Outlined)
                GestureDetector(
                  onTap: () => _showMyQR(context, upiString, t),
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      color: t.cardGlass,
                      border: Border.all(color: t.borderGlass, width: 1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.qr_code_rounded, color: t.textPrimary),
                        const SizedBox(width: 12),
                        Text(
                          'Show My QR Code',
                          style: TextStyle(color: t.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ).animate().slideY(begin: 0.2, end: 0, delay: 200.ms, duration: 500.ms, curve: Curves.easeOutQuint).fade(),
          )
        ],
      ),
    );
  }

  // ─── Dialog for QR Code ─────────────────────────────────────────────────────
  void _showMyQR(BuildContext context, String upiData, _AppTheme t) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Center(
          child: Text(
            'My UPI QR',
            style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold),
          ),
        ),
        content: Container(
          width: 250,
          height: 250,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white, // Always white so the QR is scannable
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
          ),
          child: Center(
            child: QrImageView(
              data: upiData,
              version: QrVersions.auto,
              size: 200.0,
              backgroundColor: Colors.white,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: TextStyle(color: t.accent, fontWeight: FontWeight.bold, fontSize: 16)),
          )
        ],
      ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack).fade(),
    );
  }

  // Navigation Helper
  PageRoute<T> _fadeRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}