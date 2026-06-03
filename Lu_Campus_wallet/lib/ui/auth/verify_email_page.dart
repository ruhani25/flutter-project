import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lu_campus_wallet/ui/home/home_page.dart';
import 'package:lu_campus_wallet/services/firestore_service.dart';

class VerifyEmailPage extends StatefulWidget {
  static const route = '/verify';
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _auth = FirebaseAuth.instance;
  final _fs = FirestoreService();
  bool checking = false;

  Future<void> _check() async {
    if (checking) return;
    setState(() => checking = true);
    try {
      await _auth.currentUser?.reload();
      final u = _auth.currentUser;
      if (u != null && u.emailVerified) {
        await _fs.seedIfEmpty(u.uid);
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, HomePage.route, (_) => false);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email not verified yet')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  Future<void> _resend() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification email sent again')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Verify Email',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F8FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFBFC5D0)),
            ),
            child: const Text(
              'A verification link was sent to your email.\n'
                  'Open the link to verify your account, then tap the button below.',
              style: TextStyle(fontSize: 15),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: checking ? null : _check,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C58B5),
                disabledBackgroundColor: const Color(0xFFDCDDE1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: checking
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                'I verified, continue',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: _resend, child: const Text('Resend email')),
          const SizedBox(height: 8),
          TextButton(onPressed: _logout, child: const Text('Log out')),
        ],
      ),
    );
  }
}
