import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../viewmodels/theme_provider.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/analytics_viewmodel.dart';

// ─── Dynamic Theme Tokens ─────────────────────────────────────────────────────
class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);

  Color get bg      => isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF);
  Color get surface => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);

  Color get income  => const Color(0xFF00D4A3);
  Color get expense => const Color(0xFFFF5B79);

  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  
  @override
  void initState() {
    super.initState();
    // Fetch live transactions as soon as the screen opens to calculate stats
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final realTransactions = context.read<HomeViewModel>().transactions;
      context.read<AnalyticsViewModel>().loadLiveStats(realTransactions);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);
    
    // Watch the analytics view model for dynamic updates
    final vm = context.watch<AnalyticsViewModel>();

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: t.textPrimary),
        title: Text('Spending Analytics', style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Income vs Expenses', style: TextStyle(color: t.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)).animate().fade().slideX(),
            const SizedBox(height: 8),
            Text('Track your cash flow over the last 4 months', style: TextStyle(color: t.textSecondary, fontSize: 14)).animate().fade().slideX(),
            const SizedBox(height: 32),

            // ─── The DYNAMIC Bar Chart ───────────────────────────────────────
            Container(
              height: 300,
              padding: const EdgeInsets.only(top: 24, right: 24, left: 12, bottom: 12),
              decoration: BoxDecoration(
                color: t.cardGlass,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: t.borderGlass, width: 1),
                boxShadow: isDark ? [] : [BoxShadow(color: t.textSecondary.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 25000, // Slightly increased to fit new dynamic expenses
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const months = ['Jan', 'Feb', 'Mar', 'Apr'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(months[value.toInt()], style: TextStyle(color: t.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(color: t.borderGlass, strokeWidth: 1, dashArray: [5, 5]),
                  ),
                  borderData: FlBorderData(show: false),
                  
                  // LIVE DATA LOOP!
                  barGroups: List.generate(4, (index) {
                    final data = vm.chartData[index];
                    return _buildBarGroup(index, data['income']!, data['expense']!, t);
                  }),
                ),
              ),
            ).animate(delay: 200.ms).fade().scale(curve: Curves.easeOutBack),
            
            const SizedBox(height: 40),
            
            // ─── DYNAMIC Summary Stats ────────────────────────────────────────
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Income', '₹${vm.dynamicTotalIncome.toStringAsFixed(0)}', t.income, t).animate(delay: 400.ms).fade().slideY()),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Total Spent', '₹${vm.dynamicTotalExpense.toStringAsFixed(0)}', t.expense, t).animate(delay: 500.ms).fade().slideY()),
              ],
            )
          ],
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double income, double expense, _AppTheme t) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(toY: income, color: t.income, width: 14, borderRadius: BorderRadius.circular(4)),
        BarChartRodData(toY: expense, color: t.expense, width: 14, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }

  Widget _buildStatCard(String title, String amount, Color color, _AppTheme t) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: t.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(amount, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
        ],
      ),
    );
  }
}