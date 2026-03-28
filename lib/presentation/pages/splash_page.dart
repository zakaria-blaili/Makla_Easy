import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:makla_easy/core/utils/app_entry.dart';

import '../../core/utils/app_launch_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fade = Tween(begin: 0.0, end: 1.0).animate(_controller);
    _scale = Tween(begin: 0.85, end: 1.0).animate(_controller);

    _controller.forward();

    _initializeApp(); // 🔥 real loading
  }

  Future<void> _initializeApp() async {
    final auth = FirebaseAuth.instance;

    // 🔥 Load app state
    final seen = await AppLaunchService.hasSeenAuth();

    // 🔥 Ensure anonymous login if needed
    if (auth.currentUser == null && seen == true) {
      await auth.signInAnonymously();
    }

    // 🔥 Ensure splash shows at least 1.2s
    await Future.delayed(const Duration(milliseconds: 1700));

    // 👉 (OPTIONAL) preload anything here later
    // await ref.read(offersProvider.future);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AppEntry()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  isDark
                      ? 'assets/images/logo_dark.svg'
                      : 'assets/images/logo_light.svg',
                  width: 200,
                ),
                const SizedBox(height: 20),

                // 🔥 Loading text
                Text(
                  "Loading...",
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.6),
                  ),
                ),

                const SizedBox(height: 16),

                // 🔥 Small loader (optional but nice)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.primary,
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
