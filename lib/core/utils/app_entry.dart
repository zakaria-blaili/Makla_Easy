import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:makla_easy/core/utils/app_launch_service.dart';

import '../../presentation/pages/auth/auth_page.dart';
import '../../presentation/pages/main_screen.dart';

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool? _hasSeenAuth;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final seen = await AppLaunchService.hasSeenAuth();

    final auth = FirebaseAuth.instance;

    // If user already skipped auth before → ensure anonymous login
    if (auth.currentUser == null && seen == true) {
      await auth.signInAnonymously();
    }

    setState(() => _hasSeenAuth = seen);
  }

  @override
  Widget build(BuildContext context) {
    // Loading state
    if (_hasSeenAuth == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 🔥 FIRST LAUNCH → AUTH PAGE
    if (_hasSeenAuth == false) {
      return const AuthPage(isFirstLaunch: true);
    }

    // 🔥 NORMAL FLOW
    return MainScreen();
  }
}
