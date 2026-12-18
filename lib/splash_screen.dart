import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'YepAdmin/dashboard/dashboard_screen.dart';
import 'YepAdmin/login/login_screen.dart';
import 'YepAdmin/providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _isAnimationComplete = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _subtitleFadeAnimation;
  late Animation<int> _typewriterAnimation;

  final String _subtitleText = "your earning partner";

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    // 1. Logo Fade In (0.0 to 0.35)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
      ),
    );

    // 2. Logo Scale Up (0.0 to 0.35)
    _scaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic),
      ),
    );

    // 3. Logo Minor Swipe Up (0.35 to 0.55)
    _slideAnimation = Tween<double>(begin: 0.0, end: -28.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.55, curve: Curves.easeInOutCubic),
      ),
    );

    // 4. Subtitle Fade In (0.45 to 0.65)
    _subtitleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.65, curve: Curves.easeIn),
      ),
    );

    // 5. Typewriter Animation (0.50 to 0.90)
    _typewriterAnimation = IntTween(begin: 0, end: _subtitleText.length)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.50, 0.90, curve: Curves.linear),
          ),
        );

    // Delay animation start slightly to avoid dropped frames during initial app load
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _controller.forward();
      }
    });

    // Mark animation as complete after 4.7s and trigger navigation check
    Future.delayed(const Duration(milliseconds: 4700), () {
      if (!mounted) return;
      _isAnimationComplete = true;
      _checkAndNavigate();
    });
  }

  void _checkAndNavigate() {
    if (!mounted || !_isAnimationComplete) return;

    final authState = ref.read(authProvider);
    
    // If still fetching token from backend, wait. The listener in build() will call this again.
    if (authState.isInitializing) return;

    Widget destination = const LoginScreen();
    if (authState.user != null) {
      destination = const DashboardScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth state changes to navigate as soon as initialization finishes
    // (if the animation is already complete)
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (!next.isInitializing && _isAnimationComplete) {
        _checkAndNavigate();
      }
    });

    return Scaffold(
      backgroundColor: Colors.white, // Ultra modern clean white canvas
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            String typedText = _subtitleText.substring(
              0,
              _typewriterAnimation.value,
            );
            // Add a blinking cursor effect at the end of the typed text
            bool showCursor = (_controller.value * 20) % 2 < 1;
            String displayCursor =
                (typedText.length < _subtitleText.length || showCursor)
                ? '|'
                : '';

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Centered Text Logo with scale, fade, and minor swipe up translation
                Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: const Text(
                        '¥€₱',
                        style: TextStyle(
                          fontSize: 96,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                          letterSpacing: 2.0,
                          fontFamily: 'Arial',
                        ),
                      ),
                    ),
                  ),
                ),

                // Subtitle appearing in place beneath the shifted logo with typewriter animation
                Transform.translate(
                  offset: Offset(0, _slideAnimation.value * 0.5),
                  child: FadeTransition(
                    opacity: _subtitleFadeAnimation,
                    child: SizedBox(
                      height: 28,
                      child: Text(
                        '$typedText$displayCursor',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
