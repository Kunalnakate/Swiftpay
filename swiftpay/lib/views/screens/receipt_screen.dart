import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';

// --- NEW IMPORTS ---
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../viewmodels/theme_provider.dart';

// ─── Dynamic Theme Tokens ─────────────────────────────────────────────────────
class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);

  Color get bg      => isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF);
  Color get surface => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);

  Color get accent      => const Color(0xFF6C63FF);
  Color get income      => const Color(0xFF00D4A3);
  
  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
}

class ReceiptScreen extends StatelessWidget {
  final String recipientName;
  final double amount;
  final String transactionId;
  final String date;

  // Initialize the controller that will "snap" the photo of the receipt
  final ScreenshotController screenshotController = ScreenshotController();

  ReceiptScreen({
    super.key,
    required this.recipientName,
    required this.amount,
    required this.transactionId,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: t.textPrimary),
        title: Text('E-Receipt', style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // ─── THE RECEIPT CARD (Wrapped in Screenshot!) ────────────────
            Expanded(
              child: Screenshot(
                controller: screenshotController,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: t.borderGlass, width: 1),
                    // We remove the shadow so the screenshot itself looks perfectly clean
                  ),
                  child: Column(
                    children: [
                      // Top Half: Success & Amount
                      Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: t.income.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check_circle_rounded, color: t.income, size: 48),
                            ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                            const SizedBox(height: 24),
                            Text('Payment Success', style: TextStyle(color: t.textSecondary, fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Text('₹${amount.toStringAsFixed(2)}', style: TextStyle(color: t.textPrimary, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1)),
                          ],
                        ),
                      ),

                      // The Dashed Divider
                      Row(
                        children: [
                          Container(width: 12, height: 24, decoration: BoxDecoration(color: t.bg, borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)))),
                          Expanded(child: _DashedLine(color: t.borderGlass)),
                          Container(width: 12, height: 24, decoration: BoxDecoration(color: t.bg, borderRadius: const BorderRadius.horizontal(left: Radius.circular(24)))),
                        ],
                      ),

                      // Bottom Half: Transaction Details
                      Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            _ReceiptRow(label: 'To', value: recipientName, t: t),
                            const SizedBox(height: 20),
                            _ReceiptRow(label: 'From', value: 'My HDFC Bank', t: t),
                            const SizedBox(height: 20),
                            _ReceiptRow(label: 'Date & Time', value: date, t: t),
                            const SizedBox(height: 20),
                            _ReceiptRow(label: 'Ref No.', value: transactionId, t: t, isCopyable: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate(delay: 200.ms).fade().slideY(begin: 0.1),

            const SizedBox(height: 32),

            // ─── ACTION BUTTONS ───────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: t.accent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      // Show loading feedback
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating receipt...')));
                      
                      try {
                        // 1. Take a screenshot of the card
                        final Uint8List? imageBytes = await screenshotController.capture(
                          pixelRatio: 2.0, // Makes the image high-res!
                          delay: const Duration(milliseconds: 10),
                        );

                        if (imageBytes != null) {
                          // 2. Trigger the native phone sharing menu
                          final xFile = XFile.fromData(imageBytes, mimeType: 'image/png', name: 'receipt.png');
                          await Share.shareXFiles([xFile], text: 'Here is my payment receipt from SwiftPay!');
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to share receipt.')));
                      }
                    },
                    icon: Icon(Icons.ios_share_rounded, color: t.accent),
                    label: Text('Share', style: TextStyle(color: t.accent, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ).animate(delay: 400.ms).fade().slideY(begin: 0.2),
                
                const SizedBox(width: 16),
                
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: t.accent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                    child: const Text('Done', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ).animate(delay: 500.ms).fade().slideY(begin: 0.2),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// Custom Dashed Line Widget
class _DashedLine extends StatelessWidget {
  final Color color;
  const _DashedLine({required this.color});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 8.0;
        const dashHeight = 2.0;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            );
          }),
        );
      },
    );
  }
}

// Helper for Detail Rows
class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final _AppTheme t;
  final bool isCopyable;

  const _ReceiptRow({required this.label, required this.value, required this.t, this.isCopyable = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: t.textSecondary, fontSize: 14, fontWeight: FontWeight.w500)),
        const Spacer(),
        Row(
          children: [
            Text(value, style: TextStyle(color: t.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
            if (isCopyable) ...[
              const SizedBox(width: 8),
              Icon(Icons.copy_rounded, color: t.accent, size: 16),
            ]
          ],
        ),
      ],
    );
  }
}