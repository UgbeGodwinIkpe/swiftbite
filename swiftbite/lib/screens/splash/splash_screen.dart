
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../onboarding/onboarding_screen.dart';
import '../../core/constants/app_colors.dart';
import '../home/home_screen.dart';
import '../auth/login_screen.dart';
import '../../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();
    
    

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      navigateNext();
    });
  }
  
  Future<void> navigateNext() async {
    final prefs = await SharedPreferences.getInstance();

    final onboardingComplete =
        prefs.getBool('onboardingComplete') ?? false;

    final isLoggedIn = await AuthService().isLoggedIn();

    if (!mounted) return;

    Widget nextScreen;

    if (!onboardingComplete) {
      nextScreen = const OnboardingScreen();
    } else if (isLoggedIn) {
      // Verify the saved token before opening Home.
      try {
        await AuthService().getCurrentUser();
        nextScreen = const HomeScreen();
      } catch (_) {
        await AuthService().logout();
        nextScreen = const LoginScreen();
      }
    } else {
      nextScreen = const LoginScreen();
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => nextScreen,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget buildLogo() {
    return SizedBox(
      width: 150,
      height: 145,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'S',
            style: TextStyle(
              fontSize: 125,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              height: 1,
            ),
          ),

          Positioned(
            top: 15,
            right: 17,
            child: Container(
              width: 19,
              height: 19,
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            top: 34,
            right: 7,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
            ),
          ),

          const Positioned(
            top: 34,
            right: 31,
            child: CircleAvatar(
              radius: 4,
              backgroundColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildLogo(),

                const SizedBox(height: 12),

                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                    ),
                    children: [
                      TextSpan(
                        text: 'Swift',
                        style: TextStyle(
                          color: AppColors.primary,
                        ),
                      ),
                      TextSpan(
                        text: 'Bite',
                        style: TextStyle(
                          color: AppColors.dark,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Delicious food, delivered with speed.',
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 45),

                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
