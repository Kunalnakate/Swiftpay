import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'analytics_screen.dart';

import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/theme_provider.dart';
import '../../data/models/transaction_model.dart';
import 'send_money_screen.dart';
import 'transaction_history_screen.dart';
import 'scan_pay_screen.dart';
import 'recharge_screen.dart';
import 'profile_screen.dart';
import '../widgets/pin_bottom_sheet.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../data/models/bank_account_model.dart';

// ─── Dynamic Theme Tokens ─────────────────────────────────────────────────────
// All colors are instance getters derived from isDark.
// A fresh _AppTheme is created on every rebuild triggered by ThemeProvider,
// so every widget that receives `t` automatically gets the correct palette.
class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);

  // Backgrounds
  Color get bg      => isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF);
  Color get surface => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);

  // Glass cards
  // Dark  → translucent white tint on deep bg
  // Light → solid white card with soft border
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);

  // Brand accent — same in both modes
  Color get accent      => const Color(0xFF6C63FF);
  Color get accentGlow  => const Color(0x556C63FF);
  Color get accentLight => const Color(0xFF9D97FF);

  // Semantic
  Color get income  => const Color(0xFF00D4A3);
  Color get expense => const Color(0xFFFF5B79);

  // Text
  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  // Balance card gradient — vivid in both modes
  List<Color> get balanceGrad => const [
        Color(0xFF6C63FF),
        Color(0xFF8B5CF6),
        Color(0xFF06B6D4),
      ];

  // AppBar
  Color get appBarBg   => isDark ? Colors.transparent : const Color(0xFFFFFFFF);
  Color get appBarIcon => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  // Card shadow: only visible on light (dark uses glass effect instead)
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

// ─── Home Screen ──────────────────────────────────────────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // context.watch → rebuilds this widget whenever toggleTheme() fires
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark); // fresh tokens on every rebuild

    return Scaffold(
      backgroundColor: t.bg,
      extendBodyBehindAppBar: isDark, // transparent bar only in dark mode
      appBar: _buildAppBar(context, t, isDark, themeProvider), // Passed context here!
      body: Consumer<HomeViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return Center(child: CircularProgressIndicator(color: t.accent));
          }
          if (vm.errorMessage != null) {
            return Center(
              child: Text(vm.errorMessage!,
                  style: TextStyle(color: t.expense, fontSize: 16)),
            );
          }

          return RefreshIndicator(
            color: t.accent,
            backgroundColor: t.surface,
            onRefresh: vm.fetchDashboardData,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                // Extra spacing behind transparent AppBar (dark only)
                SliverToBoxAdapter(child: SizedBox(height: isDark ? 110 : 16)),

                // ── Balance Card ─────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _BalanceCard(balance: vm.user?.balance ?? 0.0, t: t)
                        .animate()
                        .fade(duration: 600.ms)
                        .slideY(
                            begin: -0.15, end: 0, curve: Curves.easeOutQuint),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 28)),

                // ── Quick Actions ─────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _QuickActionsRow(t: t, navContext: context)
                        .animate(delay: 150.ms)
                        .fade(duration: 500.ms)
                        .slideY(
                            begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 36)),

                // ── Section Header ────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _SectionHeader(
                      t: t,
                      title: 'Recent Transactions',
                      onViewAll: () => Navigator.push(context,
                          _fadeRoute(const TransactionHistoryScreen())),
                    ).animate(delay: 300.ms).fade().slideX(begin: -0.08),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // ── Transaction Tiles ─────────────────────────────────────────
                if (vm.transactions.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text('No recent transactions',
                            style: TextStyle(color: t.textSecondary)),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                    sliver: SliverList.builder(
                      itemCount: vm.transactions.length,
                      itemBuilder: (ctx, i) =>
                          _TransactionTile(tx: vm.transactions[i], t: t)
                              .animate(
                                  delay:
                                      Duration(milliseconds: 350 + i * 70))
                              .fade(duration: 400.ms)
                              .slideX(begin: 0.06, end: 0),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, _AppTheme t, bool isDark, ThemeProvider themeProvider) {
    return AppBar(
      backgroundColor: t.appBarBg,
      elevation: isDark ? 0 : 1,
      shadowColor: isDark ? Colors.transparent : const Color(0xFFDDE3F5),
      surfaceTintColor: Colors.transparent,
      titleSpacing: 20,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: t.balanceGrad),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                    color: t.accentGlow, blurRadius: 12, spreadRadius: 1)
              ],
            ),
            child:
                const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Text(
            'SwiftPay',
            style: TextStyle(
              color: t.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 22,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      actions: [
        _GlassIconButton(
          t: t,
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onTap: themeProvider.toggleTheme,
        ),
        const SizedBox(width: 8),
        _GlassIconButton(
            t: t, icon: Icons.notifications_outlined, onTap: () {}),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () {
              // <-- Added navigation to Profile Screen right here!
              Navigator.push(context, _fadeRoute(const ProfileScreen()));
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: t.balanceGrad),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: t.accentGlow, blurRadius: 8)],
              ),
              child: const Icon(Icons.person_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Balance Card (UPGRADED WITH BANK SELECTOR) ────────────────────────────────
class _BalanceCard extends StatefulWidget {
  final double balance; // Global fallback balance
  final _AppTheme t;
  const _BalanceCard({required this.balance, required this.t});

  @override
  State<_BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<_BalanceCard> {
  bool _isVisible = false;
  BankAccountModel? _selectedBankToView; // Remembers which bank you selected

  void _showBankSelector() {
    if (_isVisible) {
      setState(() => _isVisible = false);
      return;
    }

    // 1. Get banks from the ViewModel
    final banks = context.read<ProfileViewModel>().linkedBanks;
    
    // 2. Show the Bank Selection Sheet
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Bank to Check Balance', style: TextStyle(color: widget.t.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...banks.map((bank) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: bank.color.withOpacity(0.15), child: Icon(Icons.account_balance_rounded, color: bank.color)),
              title: Text(bank.name, style: TextStyle(color: widget.t.textPrimary, fontWeight: FontWeight.bold)),
              subtitle: Text('A/c No. ${bank.account}', style: TextStyle(color: widget.t.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                _showPinSheet(bank); // 3. Open PIN sheet for this specific bank!
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showPinSheet(BankAccountModel bank) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PinBottomSheet(
        title: 'Enter PIN for ${bank.name}', // Dynamic Title!
        onSuccess: () {
          setState(() {
            _isVisible = true;
            _selectedBankToView = bank; // Set the bank to view!
          });
          
          Future.delayed(const Duration(seconds: 5), () {
            if (mounted && _isVisible) {
              setState(() {
                _isVisible = false;
                _selectedBankToView = null; // Clear it on lock
              });
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: widget.t.balanceGrad, stops: const [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: widget.t.accent.withOpacity(0.4), blurRadius: 32, offset: const Offset(0, 12))],
      ),
      child: Stack(
        children: [
          Positioned(top: -30, right: -20, child: Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08)))),
          Positioned(bottom: -40, right: 40, child: Container(width: 90, height: 90, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.06)))),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // DYNAMIC TITLE: Says "HDFC Bank Balance" when unlocked!
                  Text(
                    _isVisible && _selectedBankToView != null ? '${_selectedBankToView!.name} Balance' : 'Total Balance',
                    style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.5)
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.25))),
                    child: const Row(children: [
                      Icon(Icons.circle, color: Color(0xFF00D4A3), size: 8),
                      SizedBox(width: 5),
                      Text('Active', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  // DYNAMIC BALANCE: Shows the selected bank's balance!
                  _isVisible ? '₹${_selectedBankToView?.balance.toStringAsFixed(2) ?? widget.balance.toStringAsFixed(2)}' : '₹ ****',
                  key: ValueKey<bool>(_isVisible),
                  style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w800, letterSpacing: _isVisible ? -1.5 : 4, height: 1),
                ),
              ),
              
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _MiniStat(label: 'Income', value: '₹12,400', icon: Icons.arrow_downward_rounded, color: const Color(0xFF00D4A3)),
                  const SizedBox(width: 14),
                  _MiniStat(label: 'Spent', value: '₹4,230', icon: Icons.arrow_upward_rounded, color: const Color(0xFFFF5B79)),
                  const Spacer(),
                  GestureDetector(
                    onTap: _showBankSelector, // <-- Triggers the new flow!
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: _isVisible ? Colors.black.withOpacity(0.2) : Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Text(
                        _isVisible ? 'Hide' : 'Check Balance',
                        style: TextStyle(color: _isVisible ? Colors.white : widget.t.accent, fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _MiniStat(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
            color: color.withOpacity(0.25),
            borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 14),
      ),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white60,
                fontSize: 11,
                fontWeight: FontWeight.w500)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700)),
      ]),
    ]);
  }
}

// ─── Quick Actions ────────────────────────────────────────────────────────────
class _QuickActionsRow extends StatelessWidget {
  final _AppTheme t;
  final BuildContext navContext;
  const _QuickActionsRow({required this.t, required this.navContext});

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionData(Icons.send_rounded,            'Send',     const Color(0xFF6C63FF)),
      _ActionData(Icons.qr_code_scanner_rounded, 'Scan',     const Color(0xFF06B6D4)),
      _ActionData(Icons.bolt_rounded,            'Recharge', const Color(0xFF8B5CF6)),
      _ActionData(Icons.more_horiz_rounded,      'More',     const Color(0xFF10B981)),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        actions.length,
        (i) => _ActionChip(
          t: t,
          data: actions[i],
          onTap: () {
            switch (i) {
              case 0:
                Navigator.push(navContext, _fadeRoute(const SendMoneyScreen()));
                break;
              case 1:
                Navigator.push(navContext, _fadeRoute(const ScanPayScreen()));
                break;
              case 2:
                Navigator.push(navContext, _fadeRoute(const RechargeScreen()));
                break;
              case 3:
                Navigator.push(navContext, _fadeRoute(const AnalyticsScreen()));
                break;
            }
          },
        )
            .animate(delay: Duration(milliseconds: 150 + i * 60))
            .fade(duration: 400.ms)
            .scale(
                begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack),
      ),
    );
  }
}

class _ActionData {
  final IconData icon;
  final String label;
  final Color color;
  const _ActionData(this.icon, this.label, this.color);
}

class _ActionChip extends StatelessWidget {
  final _AppTheme t;
  final _ActionData data;
  final VoidCallback onTap;
  const _ActionChip(
      {required this.t, required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: data.color.withOpacity(t.isDark ? 0.12 : 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: data.color.withOpacity(t.isDark ? 0.30 : 0.20),
                width: 1),
            boxShadow: [
              BoxShadow(
                  color: data.color.withOpacity(t.isDark ? 0.18 : 0.10),
                  blurRadius: 16,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Icon(data.icon, color: data.color, size: 28),
        ),
        const SizedBox(height: 10),
        Text(data.label,
            style: TextStyle(
                color: t.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final _AppTheme t;
  final String title;
  final VoidCallback onViewAll;
  const _SectionHeader(
      {required this.t, required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(
                color: t.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3)),
        GestureDetector(
          onTap: onViewAll,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: t.cardGlass, 
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.borderGlass, width: 1), 
            ),
            child: Text('View All',
                style: TextStyle(
                    color: t.accentLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

// ─── Transaction Tile ─────────────────────────────────────────────────────────
class _TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  final _AppTheme t;
  const _TransactionTile({required this.tx, required this.t});

  @override
  Widget build(BuildContext context) {
    final isSuccess = tx.status == TransactionStatus.success;
    
    // BUG FIX: 'isSuccess' just means the payment went through. 
    // Since we are sending money, it is a Debit (Expense).
    // Note: If you ever update TransactionModel to have an 'isCredit' field, 
    // you would change this to: final isCredit = tx.isCredit;
    final isCredit = false; 

    // If failed -> Grey. If Success -> Check if Income(Green) or Expense(Red)
    final color = isSuccess ? (isCredit ? t.income : t.expense) : Colors.grey;
    
    // Down arrow for Income, Up arrow for Expense, Close icon for Failed
    final icon = isSuccess
        ? (isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded)
        : Icons.close_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: t.cardGlass,            // ← switches
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.borderGlass, width: 1), // ← switches
        boxShadow: t.cardShadow,       // ← empty on dark, soft on light
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.25), width: 1),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.recipientName,
                  style: TextStyle(
                      color: t.textPrimary, // ← switches
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
              const SizedBox(height: 3),
              Text(tx.date.toString().substring(0, 10),
                  style:
                      TextStyle(color: t.textSecondary, fontSize: 12)), // ← switches
            ],
          ),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(
            '${isSuccess ? (isCredit ? '+' : '-') : ''}₹${tx.amount.toStringAsFixed(2)}',
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: -0.5),
          ),
          const SizedBox(height: 3),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(isSuccess ? (isCredit ? 'Credit' : 'Debit') : 'Failed',
                style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3)),
          ),
        ]),
      ]),
    );
  }
}

// ─── Glass Icon Button ────────────────────────────────────────────────────────
class _GlassIconButton extends StatelessWidget {
  final _AppTheme t;
  final IconData icon;
  final VoidCallback onTap;
  const _GlassIconButton(
      {required this.t, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: t.cardGlass,           // ← switches
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: t.borderGlass, width: 1), // ← switches
        ),
        child: Icon(icon, color: t.appBarIcon, size: 20), // ← switches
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