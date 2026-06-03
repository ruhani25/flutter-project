import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lu_campus_wallet/services/auth_service.dart';
import 'package:lu_campus_wallet/ui/auth/login_page.dart' as auth;
import 'package:lu_campus_wallet/ui/education/education_fees_page.dart';
import 'package:lu_campus_wallet/ui/payment/qr_payment_page.dart';
import 'package:lu_campus_wallet/ui/payment/balance_transfer_page.dart';
import 'package:lu_campus_wallet/ui/payment/card_recharge_page.dart';
import 'package:lu_campus_wallet/ui/shop/shop_location_page.dart';
import 'package:lu_campus_wallet/ui/more/more_services_page.dart';
import 'package:lu_campus_wallet/ui/card/card_page.dart';
import 'package:lu_campus_wallet/widgets/app_bottom_nav.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatelessWidget {
  static const String route = '/home';
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser!;
    final uid = user.uid;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C58B5),
        title: const Text('LU Campus Wallet'),
        actions: [
          IconButton(
            onPressed: () async {
              await AuthService().logout();
              // ignore: use_build_context_synchronously
              Navigator.of(context).pushNamedAndRemoveUntil(
                auth.LoginPage.route,
                    (r) => false,
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(index: 0),

      // ----- cards/{uid} stream -----
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('cards').doc(uid).snapshots(),
        builder: (context, cardSnap) {
          final cardData = cardSnap.data?.data() as Map<String, dynamic>?;


          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
            builder: (context, userSnap) {
              final userData = userSnap.data?.data() as Map<String, dynamic>?;

              final name =
                  (cardData?['userName'] as String?) ??
                      (userData?['name'] as String?) ??
                      'Student Name';


              const status = 'Activated';

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, CardPage.route), // card click
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0C58B5), Color(0xFF3776E3)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.15),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.email ?? '',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.greenAccent.shade400,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Activated',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Icon(Icons.qr_code_2, size: 46, color: Colors.white),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Services',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0C58B5),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Animated Grid of Services
                  GridView.count(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _serviceTile(context, Icons.school, 'Education Fees', () {
                        Navigator.pushNamed(context, EducationFeesPage.route);
                      }),
                      _serviceTile(context, Icons.qr_code_2, 'QR Payment', () {
                        Navigator.pushNamed(context, QRPaymentPage.route);
                      }),
                      _serviceTile(context, Icons.swap_horiz, 'Balance Transfer', () {
                        Navigator.pushNamed(context, BalanceTransferPage.route);
                      }),
                      _serviceTile(context, Icons.account_balance_wallet_outlined, 'Card Recharge', () {
                        Navigator.pushNamed(context, CardRechargePage.route);
                      }),
                      _serviceTile(context, Icons.person_pin_circle, 'Agent Location', () {
                        Navigator.pushNamed(context, ShopLocationPage.route);
                      }),
                      _serviceTile(context, Icons.store_mall_directory, 'Shop Location', () {
                        Navigator.pushNamed(context, ShopLocationPage.route);
                      }),
                      _serviceTile(context, Icons.school_outlined, 'Student Portal', () async {
                        final Uri url = Uri.parse('https://lus.ac.bd/');
                        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                          throw 'Could not launch $url';
                        }
                      }),
                      _serviceTile(context, Icons.menu_book, 'Academic Result', () async {
                        final Uri url = Uri.parse('https://lus.ac.bd/result/');
                        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                          throw 'Could not launch $url';
                        }
                      }),
                      _serviceTile(context, Icons.apps, 'More Services', () {
                        Navigator.pushNamed(context, MoreServicesPage.route);
                      }),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _serviceTile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 350),
      tween: Tween(begin: 0.85, end: 1),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.scale(scale: value, child: child),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE8F0FF), Color(0xFFFFFFFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: const Color(0xFF0C58B5)),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
