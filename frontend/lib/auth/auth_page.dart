import 'package:flutter/material.dart';
import 'package:frontend/auth/signin.dart';
import 'package:frontend/auth/signup.dart';

class AuthPage extends StatefulWidget {
   final VoidCallback onAuthenticated;
  const AuthPage({super.key, required this.onAuthenticated});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  // Initially, show the sign-in page
  bool showSignInPage = true;

  // Method to toggle between the two pages
  void toggleScreens() {
    setState(() {
      showSignInPage = !showSignInPage;
    });
  }
  void authoriseUser(){
    widget.onAuthenticated();
  }

  @override
  Widget build(BuildContext context) {
    if (showSignInPage) {
      return SignInPage(onTap: toggleScreens, authoriseUser: authoriseUser,);
    } else {
      return SignUpPage(onTap: toggleScreens, authenticateUser: authoriseUser,);
    }
  }
}