import 'package:flutter/material.dart';
import 'package:frontend/auth/signin.dart';
import 'package:frontend/auth/signup.dart';
import 'package:frontend/pages/campaigns.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  // Initially, show the sign-in page
  bool showSignInPage = true;
  bool isAuthenticated = false;

  // Method to toggle between the two pages
  void toggleScreens() {
    setState(() {
      showSignInPage = !showSignInPage;
    });
  }
  void authoriseUser(){
    setState(() {
      isAuthenticated = true;
    });
    print(isAuthenticated);
  }

  @override
  Widget build(BuildContext context) {
    if(isAuthenticated){
      return Campaigns();
    }
    else{
      if (showSignInPage) {
        return SignInPage(onTap: toggleScreens, authoriseUser: authoriseUser,);
      } else {
        return SignUpPage(onTap: toggleScreens,authentcateUser: authoriseUser,);
      }
    }
  }
}