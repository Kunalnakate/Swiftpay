import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/transaction_history_viewmodel.dart';
import '../../viewmodels/theme_provider.dart';
import '../../data/models/transaction_model.dart';
import 'receipt_screen.dart'; // <-- Importing our existing Receipt Screen!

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
  Color get chipBg        => isDark ? const Color(0xFF1E2635) : const Color(0xFFEEF2FF);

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

// ─── Transaction History Screen ───────────────────────────────────────────────
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  // Filter: null = all, true = success only, false = failed only
  bool? _filter;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);

    return Scaffold(
      backgroundColor: t.bg,
      appBar: _buildAppBar(t),
      body: Consumer<TransactionHistoryViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return Center(
              child: CircularProgressIndicator(color: t.accent),
            );
          }

          final all = vm.transactions;

          if (all.isEmpty) {
            return _buildEmptyState(t);
          }

          // Apply local filter
          final filtered = _filter == null
              ? all
              : all.where((tx) {
                  final isSuccess = tx.status == TransactionStatus.success;
                  return _filter! ? isSuccess : !isSuccess;
                }).toList();

          return RefreshIndicator(
            color: t.accent,
            backgroundColor: t.surface,
            onRefresh: vm.loadHistory,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                // ── Summary strip ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: _SummaryStrip(transactions: all, t: t)
                        .animate()
                        .fade(duration: 500.ms)
                        .slideY(begin: -0.1, end: 0, curve: Curves.easeOutCubic),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // ── Filter chips ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _FilterRow(
                      current: _filter,
                      t: t,
                      onChanged: (v) => setState(() => _filter = v),
                    ).animate(delay: 100.ms).fade().slideX(begin: -0.06),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // ── Transaction count label ────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '${filtered.length} transaction${filtered.length == 1 ? '' : 's'}',
                      style: TextStyle(
                          color: t.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ).animate(delay: 150.ms).fade(),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 12)),

                // ── List ───────────────────────────────────────────────────
                filtered.isEmpty
                    ? SliverToBoxAdapter(child: _buildFilterEmptyState(t))
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                        sliver: SliverList.builder(
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) =>
                              _TransactionCard(tx: filtered[i], t: t)
                                  .animate(
                                    delay: Duration(
                                        milliseconds: 180 + i * 55),
                                  )
                                  .fade(duration: 400.ms)
                                  .slideX(begin: 0.05, end: 0),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(_AppTheme t) {
    return AppBar(
      backgroundColor: t.bg,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.only(left: 16),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: t.cardGlass,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: t.borderGlass, width: 1),
          ),
          child: Icon(Icons.arrow_back_ios_new_rounded,
              color: t.textSecondary, size: 18),
        ),
      ),
      title: Text(
        'Transactions',
        style: TextStyle(
          color: t.textPrimary,
          fontWeight: FontWeight.w800,
          fontSize: 20,
          letterSpacing: -0.4,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildEmptyState(_AppTheme t) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: t.accent.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: t.accent.withOpacity(0.2), width: 1.5),
            ),
            child:
                Icon(Icons.receipt_long_rounded, color: t.accent, size: 36),
          )
              .animate()
              .scale(
                  begin: const Offset(0.7, 0.7),
                  curve: Curves.easeOutBack,
                  duration: 500.ms)
              .fade(),
          const SizedBox(height: 20),
          Text('No transactions yet',
              style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700))
              .animate(delay: 150.ms)
              .fade(),
          const SizedBox(height: 8),
          Text('Your payment history will appear here.',
              style: TextStyle(color: t.textSecondary, fontSize: 14))
              .animate(delay: 220.ms)
              .fade(),
        ],
      ),
    );
  }

  Widget _buildFilterEmptyState(_AppTheme t) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Center(
        child: Text(
          'No matching transactions',
          style: TextStyle(color: t.textSecondary, fontSize: 15),
        ),
      ),
    );
  }
}

// ─── Summary Strip ────────────────────────────────────────────────────────────
class _SummaryStrip extends StatelessWidget {
  final List<TransactionModel> transactions;
  final _AppTheme t;
  const _SummaryStrip({required this.transactions, required this.t});

  @override
  Widget build(BuildContext context) {
    final successCount =
        transactions.where((tx) => tx.status == TransactionStatus.success).length;
    final failedCount = transactions.length - successCount;
    final totalSent = transactions
        .where((tx) => tx.status == TransactionStatus.success)
        .fold(0.0, (sum, tx) => sum + tx.amount);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: t.balanceGrad,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: t.accentGlow,
              blurRadius: 28,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          _SummaryItem(
            label: 'Total Sent',
            value: '₹${totalSent.toStringAsFixed(0)}',
            icon: Icons.payments_rounded,
          ),
          _VerticalDivider(),
          _SummaryItem(
            label: 'Successful',
            value: '$successCount',
            icon: Icons.check_circle_outline_rounded,
          ),
          _VerticalDivider(),
          _SummaryItem(
            label: 'Failed',
            value: '$failedCount',
            icon: Icons.cancel_outlined,
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _SummaryItem(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
        width: 1, height: 44, color: Colors.white.withOpacity(0.2));
  }
}

// ─── Filter Row ───────────────────────────────────────────────────────────────
class _FilterRow extends StatelessWidget {
  final bool? current;
  final _AppTheme t;
  final ValueChanged<bool?> onChanged;
  const _FilterRow(
      {required this.current, required this.t, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(label: 'All',     value: null,  current: current, t: t, onTap: () => onChanged(null)),
        const SizedBox(width: 8),
        _Chip(label: 'Success', value: true,  current: current, t: t, onTap: () => onChanged(true)),
        const SizedBox(width: 8),
        _Chip(label: 'Failed',  value: false, current: current, t: t, onTap: () => onChanged(false)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool? value;
  final bool? current;
  final _AppTheme t;
  final VoidCallback onTap;
  const _Chip(
      {required this.label,
      required this.value,
      required this.current,
      required this.t,
      required this.onTap});

  bool get _selected => current == value;

  @override
  Widget build(BuildContext context) {
    // Colour depends on which chip it is
    final Color activeColor = value == null
        ? t.accent
        : value!
            ? t.income
            : t.expense;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _selected ? activeColor.withOpacity(0.15) : t.cardGlass,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _selected ? activeColor.withOpacity(0.5) : t.borderGlass,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: _selected ? activeColor : t.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ─── Transaction Card (NOW CLICKABLE!) ─────────────────────────────────────────
class _TransactionCard extends StatelessWidget {
  final TransactionModel tx;
  final _AppTheme t;
  const _TransactionCard({required this.tx, required this.t});

  @override
  Widget build(BuildContext context) {
    final isSuccess = tx.status == TransactionStatus.success;
    final color = isSuccess ? t.income : t.expense;
    final icon = isSuccess
        ? Icons.arrow_upward_rounded
        : Icons.close_rounded;

    final dateStr = tx.date.toString().substring(0, 10);
    final timeStr = tx.date.toString().substring(11, 16);

    return GestureDetector(
      onTap: () {
        // ONLY open the receipt if the transaction was successful!
        if (isSuccess) {
          Navigator.push(
            context,
            _fadeRoute(ReceiptScreen(
              recipientName: tx.recipientName,
              amount: tx.amount,
              transactionId: 'TXN${tx.date.millisecondsSinceEpoch.toString().substring(5)}', 
              date: tx.date.toString().substring(0, 16),
            )),
          );
        } else {
          // Show error for failed transactions
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Cannot generate receipt for failed transactions.'),
              backgroundColor: t.expense,
            )
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.cardGlass,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.borderGlass, width: 1),
          boxShadow: t.cardShadow,
        ),
        child: Row(
          children: [
            // Icon bubble
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.25), width: 1),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),

            // Name + date/time + note
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.recipientName,
                    style: TextStyle(
                        color: t.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 11, color: t.textSecondary),
                      const SizedBox(width: 4),
                      Text(dateStr,
                          style: TextStyle(
                              color: t.textSecondary, fontSize: 12)),
                      const SizedBox(width: 8),
                      Icon(Icons.access_time_rounded,
                          size: 11, color: t.textSecondary),
                      const SizedBox(width: 4),
                      Text(timeStr,
                          style: TextStyle(
                              color: t.textSecondary, fontSize: 12)),
                    ],
                  ),
                  if (tx.note != null && tx.note!.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: t.accent.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tx.note!,
                        style: TextStyle(
                            color: t.accentLight,
                            fontSize: 11,
                            fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Amount + status badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${tx.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                      color: t.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5),
                ),
                const SizedBox(height: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border:
                        Border.all(color: color.withOpacity(0.25), width: 1),
                  ),
                  child: Text(
                    isSuccess ? 'Success' : 'Failed',
                    style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Navigation Helper ────────────────────────────────────────────────────────
PageRoute<T> _fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) =>
        FadeTransition(opacity: animation, child: child),
    transitionDuration: const Duration(milliseconds: 300),
  );
}