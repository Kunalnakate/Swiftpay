import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../viewmodels/theme_provider.dart';
import 'home_screen.dart';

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
  Color get expense     => const Color(0xFFFF5B79); // Red for errors

  Color get textPrimary   => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  List<Color> get balanceGrad => const [Color(0xFF6C63FF), Color(0xFF8B5CF6), Color(0xFF06B6D4)];
}

class PinLoginScreen extends StatefulWidget {
  const PinLoginScreen({super.key});

  @override
  State<PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends State<PinLoginScreen> {
  String _enteredPin = '';
  String _correctPin = '1234'; // Default fallback
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  // Fetch the dynamically saved PIN from the hard drive!
  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _correctPin = prefs.getString('app_pin') ?? '1234';
    });
  }

  void _onKeyPressed(String value) {
    setState(() {
      _isError = false; // Reset error state on new key press
      
      if (value == '<') {
        if (_enteredPin.isNotEmpty) {
          _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        }
      } else if (_enteredPin.length < 4) {
        _enteredPin += value;
      }
    });

    // Check PIN when 4 digits are entered
    if (_enteredPin.length == 4) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (!mounted) return;
        
        if (_enteredPin == _correctPin) {
          // Success! Navigate to Home
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (_, _, _) => const HomeScreen(),
              transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
              transitionDuration: const Duration(milliseconds: 500),
            ),
          );
        } else {
          // Fail! Trigger the error state (which fires the shake animation)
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

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            
            // ─── Glowing Lock Icon ──────────────────────────────────────────
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: t.balanceGrad),
                boxShadow: [BoxShadow(color: t.accentGlow, blurRadius: 24, offset: const Offset(0, 8))],
              ),
              child: const Center(
                child: Icon(Icons.lock_outline_rounded, size: 40, color: Colors.white),
              ),
            ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
            
            const SizedBox(height: 32),
            
            // ─── Titles ─────────────────────────────────────────────────────
            Text('Enter SwiftPay PIN', 
                style: TextStyle(color: t.textPrimary, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)
            ).animate(delay: 100.ms).fade().slideY(begin: 0.1),
            
            const SizedBox(height: 8),
            
            Text('Use your 4-digit secure PIN to unlock', 
                style: TextStyle(color: t.textSecondary, fontSize: 14, fontWeight: FontWeight.w500)
            ).animate(delay: 200.ms).fade().slideY(begin: 0.1),
            
            const SizedBox(height: 48),
            
            // ─── The 4 PIN Dots (With Shake Animation on Error!) ──────────
            Row(
              key: ValueKey(_isError), // This forces a rebuild/re-animation when error state changes
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                final isFilled = index < _enteredPin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled 
                        ? (_isError ? t.expense : t.accent) 
                        : t.cardGlass,
                    border: Border.all(
                      color: _isError 
                          ? t.expense 
                          : (isFilled ? t.accent : t.borderGlass),
                      width: 2,
                    ),
                    boxShadow: isFilled && !_isError 
                        ? [BoxShadow(color: t.accent.withOpacity(0.4), blurRadius: 8, spreadRadius: 1)]
                        : null,
                  ),
                );
              }),
            )
            .animate(target: _isError ? 1 : 0) // Triggers the shake when error is true
            .shakeX(hz: 8, amount: 5, duration: 400.ms),
            
            const Spacer(),

            // ─── Custom Number Pad ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  String keyText;
                  if (index < 9) {
                    keyText = '${index + 1}';
                  } else if (index == 9) {
                    return const SizedBox.shrink(); // Empty space bottom left
                  } else if (index == 10) {
                    keyText = '0';
                  } else {
                    keyText = '<';
                  }

                  return InkWell(
                    onTap: () => _onKeyPressed(keyText),
                    borderRadius: BorderRadius.circular(40),
                    splashColor: t.accent.withOpacity(0.2),
                    highlightColor: t.accent.withOpacity(0.1),
                    child: Center(
                      child: keyText == '<'
                          ? Icon(Icons.backspace_outlined, size: 28, color: t.textPrimary)
                          : Text(
                              keyText,
                              style: TextStyle(color: t.textPrimary, fontSize: 32, fontWeight: FontWeight.w500),
                            ),
                    ),
                  );
                },
              ).animate(delay: 300.ms).fade().slideY(begin: 0.1),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}