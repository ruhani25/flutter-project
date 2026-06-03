import 'package:flutter/material.dart';
import 'package:lu_campus_wallet/services/auth_service.dart';
import 'package:lu_campus_wallet/services/firestore_service.dart';
import 'package:lu_campus_wallet/ui/auth/register_page.dart';
import 'package:lu_campus_wallet/ui/auth/verify_email_page.dart';
import 'package:lu_campus_wallet/ui/home/home_page.dart';

class LoginPage extends StatefulWidget {
  static const String route = '/login';
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final auth = AuthService();
  final fs = FirestoreService();

  bool loading = false;
  bool obscure = true;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    email.addListener(_refresh);
    password.addListener(_refresh);
  }

  void _refresh() => setState(() {});
  @override
  void dispose() {
    email.removeListener(_refresh);
    password.removeListener(_refresh);
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (email.text.isEmpty || password.text.isEmpty || loading) return;
    setState(() => loading = true);
    try {
      final user = await auth.login(email.text.trim(), password.text.trim());
      if (user == null) {
        setState(() => loading = false);
        return;
      }
      await user.reload();
      final u = auth.currentUser;
      if (!mounted) return;
      setState(() => loading = false);

      if (u != null && u.emailVerified) {
        Navigator.pushNamedAndRemoveUntil(context, HomePage.route, (_) => false);
        Future.microtask(() async {
          try {
            await fs.seedIfEmpty(u.uid);
          } catch (_) {}
        });
      } else {
        Navigator.pushReplacementNamed(context, VerifyEmailPage.route);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _forgotPassword() async {
    if (email.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter your email first")));
      return;
    }
    try {
      await auth.sendReset(email.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Password reset email sent")));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = email.text.isEmpty || password.text.isEmpty || loading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Title
                const Text(
                  'LU Campus Wallet',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0C58B5),
                  ),
                ),
                const SizedBox(height: 10),
                // Logo
                Image.asset(
                  'assets/logo.jpg',
                  height: 90,
                ),
                const SizedBox(height: 20),


                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => tab = 0),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: tab == 0
                                ? const Color(0xFF0C58B5)
                                : Colors.white,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(22),
                              bottomLeft: Radius.circular(22),
                            ),
                            border: Border.all(
                                color: const Color(0xFF0C58B5), width: 1.2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'User',
                            style: TextStyle(
                              color: tab == 0
                                  ? Colors.white
                                  : const Color(0xFF0C58B5),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => tab = 1),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: tab == 1
                                ? const Color(0xFFEFF4FF)
                                : Colors.white,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(22),
                              bottomRight: Radius.circular(22),
                            ),
                            border: Border.all(
                                color: const Color(0xFF0C58B5), width: 1.2),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Pay as Guardian',
                            style: TextStyle(
                                color: Color(0xFF0C58B5),
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Card container
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    children: [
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
                            borderSide:
                            BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: Color(0xFF0C58B5), width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: password,
                        obscureText: obscure,
                        decoration: InputDecoration(
                          hintText: 'Enter Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => obscure = !obscure),
                            icon: Icon(obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                            BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: Color(0xFF0C58B5), width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),


                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: loading ? null : _forgotPassword,
                          child: const Text('Forgot Password?'),
                        ),
                      ),
                      const SizedBox(height: 4),

                      //
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: disabled ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0C58B5),
                            disabledBackgroundColor: Colors.grey.shade300,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: loading
                              ? const CircularProgressIndicator(
                              color: Colors.white)
                              : const Text(
                            'Log in',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),


                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("New user? "),
                          TextButton(
                            onPressed: loading
                                ? null
                                : () => Navigator.pushNamed(
                                context, RegisterPage.route),
                            child: const Text('Register now'),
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
