import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lu_campus_wallet/services/auth_service.dart';
import 'package:lu_campus_wallet/ui/auth/verify_email_page.dart';
import 'package:lu_campus_wallet/ui/auth/login_page.dart';

class RegisterPage extends StatefulWidget {
  static const route = '/register';
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final auth = AuthService();

  bool loading = false;
  int tab = 0; // 0=student, 1=guardian
  bool obscure = true;

  @override
  void initState() {
    super.initState();
    name.addListener(_update);
    email.addListener(_update);
    password.addListener(_update);
  }

  @override
  void dispose() {
    name.removeListener(_update);
    email.removeListener(_update);
    password.removeListener(_update);
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void _update() => setState(() {});

  Future<void> _register() async {
    if (loading) return;

    final fullName = name.text.trim();
    final mail = email.text.trim();
    final pass = password.text.trim();

    if (fullName.isEmpty || mail.isEmpty || pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter name, valid email and 6+ char password.')),
      );
      return;
    }

    setState(() => loading = true);
    FocusScope.of(context).unfocus();

    try {
      final user = await auth
          .register(mail, pass)
          .timeout(const Duration(seconds: 20), onTimeout: () {
        throw TimeoutException('Request timed out. Check internet and try again.');
      });

      if (user == null) {
        throw FirebaseAuthException(
          code: 'null-user',
          message: 'Registration failed. Please try again.',
        );
      }

      final role = tab == 0 ? 'student' : 'guardian';




      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'name': fullName,
        'email': user.email,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));


      await FirebaseFirestore.instance
          .collection('cards')
          .doc(user.uid)
          .set({
        'userName': fullName,
        'status': 'Deactivated',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));


      try {
        await user.sendEmailVerification();
      } catch (_) {}

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, VerifyEmailPage.route);

    } on TimeoutException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Request timed out')),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? e.code)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Something went wrong: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = name.text.isEmpty ||
        email.text.isEmpty ||
        password.text.length < 6 ||
        loading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'LU Campus Wallet',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0C58B5),
                  ),
                ),
                const SizedBox(height: 10),
                Image.asset('assets/logo.jpg', height: 90),
                const SizedBox(height: 20),



                const SizedBox(height: 20),


                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [

                      TextField(
                        controller: name,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          hintText: 'Enter Your Name',
                          prefixIcon: const Icon(Icons.person_outline),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(color: Color(0xFF0C58B5), width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Email
                      TextField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'Enter Your Email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(color: Color(0xFF0C58B5), width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password
                      TextField(
                        controller: password,
                        obscureText: obscure,
                        decoration: InputDecoration(
                          hintText: 'Enter Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => obscure = !obscure),
                            icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(color: Color(0xFF0C58B5), width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),


                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: disabled ? null : _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0C58B5),
                            disabledBackgroundColor: Colors.grey.shade300,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: loading
                              ? const SizedBox(
                            height: 22, width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                              : const Text('Register',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account? "),
                          TextButton(
                            onPressed: loading
                                ? null
                                : () => Navigator.pushReplacementNamed(context, LoginPage.route),
                            child: const Text('Login now'),
                          ),
                        ],
                      ),
                    ],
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
