import 'package:flutter/material.dart';
import 'package:frontend/auth/auth_page.dart';
import 'package:frontend/pages/campaign/campaigns.dart';
import 'package:frontend/pages/onboarding.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  bool onboarding = false;
  bool isAuthenticated = false;
  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      onboarding = prefs.getBool("onboarded") ?? false;
    });
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarded", true);
    setState(() {
      onboarding = true;
    });
  }
  void _onAuthenticated() {
    setState(() {
      isAuthenticated = true;
    });
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
    home: !isAuthenticated
    ? onboarding
        ? AuthPage(onAuthenticated: _onAuthenticated)
        : OnboardingScreen(onComplete: _completeOnboarding)
    : Campaigns(),

    );
  }
}
