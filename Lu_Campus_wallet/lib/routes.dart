// lib/routes.dart
import 'package:flutter/material.dart';

// 🔐 Auth
import 'package:lu_campus_wallet/ui/auth/login_page.dart' as auth;
import 'package:lu_campus_wallet/ui/auth/register_page.dart';
import 'package:lu_campus_wallet/ui/auth/verify_email_page.dart';

// 🏁 Splash
import 'package:lu_campus_wallet/ui/splash_page.dart';

// 🏠 Home & Card
import 'package:lu_campus_wallet/ui/home/home_page.dart' as home;
import 'package:lu_campus_wallet/ui/card/card_page.dart';
import 'package:lu_campus_wallet/ui/card/add_card_page.dart'; // ✅ added new AddCardPage

// 🎓 Education & 💰 Payments
import 'package:lu_campus_wallet/ui/education/education_fees_page.dart';
import 'package:lu_campus_wallet/ui/payment/qr_payment_page.dart';
import 'package:lu_campus_wallet/ui/payment/balance_transfer_page.dart';
import 'package:lu_campus_wallet/ui/payment/card_recharge_page.dart';

// 👥 Contacts & 🛍️ Shops & ⋯ More
import 'package:lu_campus_wallet/ui/contact/share_contact_page.dart';
import 'package:lu_campus_wallet/ui/shop/shop_location_page.dart';
import 'package:lu_campus_wallet/ui/more/more_services_page.dart';

/// All app routes live here
class AppRoutes {

  static const String initial = SplashPage.route;

  static Map<String, WidgetBuilder> get map => {
    // 🏁 Splash
    SplashPage.route: (_) => const SplashPage(),


    auth.LoginPage.route: (_) => const auth.LoginPage(),
    RegisterPage.route: (_) => const RegisterPage(),
    VerifyEmailPage.route: (_) => const VerifyEmailPage(),


    home.HomePage.route: (_) => const home.HomePage(),


    CardPage.route: (_) => const CardPage(),
    AddCardPage.route: (_) => const AddCardPage(),


    EducationFeesPage.route: (_) => const EducationFeesPage(),


    QRPaymentPage.route: (_) => const QRPaymentPage(),
    BalanceTransferPage.route: (_) => const BalanceTransferPage(),
    CardRechargePage.route: (_) => const CardRechargePage(),


    ShareContactPage.route: (_) => const ShareContactPage(),
    ShopLocationPage.route: (_) => const ShopLocationPage(),
    MoreServicesPage.route: (_) => const MoreServicesPage(),
  };
}
