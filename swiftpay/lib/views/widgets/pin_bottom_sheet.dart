import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../viewmodels/theme_provider.dart';

class _AppTheme {
  final bool isDark;
  const _AppTheme(this.isDark);

  Color get surface => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  Color get cardGlass   => isDark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);
  Color get borderGlass => isDark ? const Color(0x33FFFFFF) : const Color(0xFFDDE3F5);
  Color get accent      => const Color(0xFF6C63FF);
  Color get expense     => const Color(0xFFFF5B79); 
  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
}

class PinBottomSheet extends StatefulWidget {
  final double? amount; // <-- Made optional!
  final String title;   // <-- Added custom title!
  final VoidCallback onSuccess;

  const PinBottomSheet({
    super.key, 
    this.amount, 
    this.title = 'Enter App PIN', 
    required this.onSuccess
  });

  @override
  State<PinBottomSheet> createState() => _PinBottomSheetState();
}

class _PinBottomSheetState extends State<PinBottomSheet> {
  String _enteredPin = '';
  String _correctPin = '1234'; 
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _correctPin = prefs.getString('app_pin') ?? '1234';
    });
  }

  void _onKeyPressed(String value) {
    setState(() {
      _isError = false; 
      
      if (value == '<') {
        if (_enteredPin.isNotEmpty) {
          _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        }
      } else if (_enteredPin.length < 4) {
        _enteredPin += value;
      }
    });

    if (_enteredPin.length == 4) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (!mounted) return;

        if (_enteredPin == _correctPin) {
          Navigator.pop(context); 
          widget.onSuccess();     
        } else {
          setState(() {
            _isError = true;
            _enteredPin = '';
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.themeMode == ThemeMode.dark;
    final t = _AppTheme(isDark);

    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 32),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, -5))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: t.textSecondary.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Text(widget.title, style: TextStyle(color: t.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
          
          // Only show the amount if it was actually provided!
          if (widget.amount != null) ...[
            const SizedBox(height: 8),
            Text(
              '₹${widget.amount!.toStringAsFixed(2)}', 
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: t.accent, letterSpacing: -0.5),
            ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
          ],
          
          const SizedBox(height: 32),
          
          Row(
            key: ValueKey(_isError), 
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final isFilled = index < _enteredPin.length;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                width: 18, height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isFilled ? (_isError ? t.expense : t.accent) : t.cardGlass,
                  border: Border.all(
                    color: _isError ? t.expense : (isFilled ? t.accent : t.borderGlass),
                    width: 2,
                  ),
                  boxShadow: isFilled && !_isError ? [BoxShadow(color: t.accent.withOpacity(0.4), blurRadius: 8)] : null,
                ),
              );
            }),
          ).animate(target: _isError ? 1 : 0).shakeX(hz: 8, amount: 5, duration: 400.ms),
          
          const SizedBox(height: 40),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.0, 
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                String keyText;
                if (index < 9) keyText = '${index + 1}';
                else if (index == 9) return const SizedBox.shrink(); 
                else if (index == 10) keyText = '0';
                else keyText = '<';

                return InkWell(
                  onTap: () => _onKeyPressed(keyText),
                  borderRadius: BorderRadius.circular(40),
                  splashColor: t.accent.withOpacity(0.2),
                  highlightColor: t.accent.withOpacity(0.1),
                  child: Center(
                    child: keyText == '<'
                        ? Icon(Icons.backspace_outlined, size: 26, color: t.textPrimary)
                        : Text(keyText, style: TextStyle(color: t.textPrimary, fontSize: 26, fontWeight: FontWeight.w600)),
                  ),
                );
              },
            ).animate(delay: 100.ms).fade().slideY(begin: 0.1),
          ),
        ],
      ),
    );
  }
}