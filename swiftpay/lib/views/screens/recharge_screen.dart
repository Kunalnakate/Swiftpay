import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/theme_provider.dart';
import 'recharge_detail_screen.dart'; // <-- Imports the detail screen!

// ─── Dynamic Theme Tokens ─────────────────────────────────────────────────────
class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);

  Color get bg          => isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF);
  Color get surface     => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);
  Color get accent      => const Color(0xFF6C63FF);
  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
}

class RechargeScreen extends StatelessWidget {
  const RechargeScreen({super.key});

  // ─── Mock Data for Categories ───
  final List<Map<String, dynamic>> _billCategories = const [
    {'id': 'mobile', 'name': 'Mobile', 'icon': Icons.phone_android_rounded, 'color': Colors.blue},
    {'id': 'dth', 'name': 'DTH / Cable', 'icon': Icons.tv_rounded, 'color': Colors.orange},
    {'id': 'electricity', 'name': 'Electricity', 'icon': Icons.lightbulb_outline_rounded, 'color': Colors.amber},
    {'id': 'water', 'name': 'Water Bill', 'icon': Icons.water_drop_outlined, 'color': Colors.lightBlue},
    {'id': 'broadband', 'name': 'Broadband', 'icon': Icons.router_rounded, 'color': Colors.teal},
    {'id': 'gas', 'name': 'Piped Gas', 'icon': Icons.local_fire_department_rounded, 'color': Colors.deepOrange},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);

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
        title: Text('Recharge & Bills', style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.4)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Biller Categories', style: TextStyle(color: t.textSecondary, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            const SizedBox(height: 16),
            
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 0.75),
              itemCount: _billCategories.length,
              itemBuilder: (context, index) {
                final cat = _billCategories[index];
                
                return GestureDetector(
                  onTap: () {
                    // Navigate to Detail Screen and pass the category info
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RechargeDetailScreen(
                          categoryId: cat['id'],
                          title: cat['name'],
                          icon: cat['icon'],
                          themeColor: cat['color'],
                        ),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: t.cardGlass,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: t.borderGlass, width: 1),
                        ),
                        child: Icon(cat['icon'], color: cat['color'], size: 28),
                      ),
                      const SizedBox(height: 8),
                      Text(cat['name'], style: TextStyle(color: t.textPrimary, fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center, maxLines: 1),
                    ],
                  ),
                ).animate(delay: Duration(milliseconds: index * 40)).fade().slideY(begin: 0.2);
              },
            ),
          ],
        ),
      ),
    );
  }
}