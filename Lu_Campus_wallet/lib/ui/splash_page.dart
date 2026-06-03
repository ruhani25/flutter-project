import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth/login_page.dart';
import 'home/home_page.dart';

class SplashPage extends StatefulWidget {
  static const route = '/splash';
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _t;

  @override
  void initState() {
    super.initState();

    _t = Timer(const Duration(milliseconds: 1200), _goNext);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _goNext() {
    final signedIn = FirebaseAuth.instance.currentUser != null;
    if (!mounted) return;


    Navigator.pushReplacementNamed(
      context,
      signedIn ? HomePage.route : LoginPage.route,
    );




  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/logo.jpg', height: 120),
            const SizedBox(height: 16),
            const Text(
              'LU Campus Wallet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const SizedBox(
              height: 22, width: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}
