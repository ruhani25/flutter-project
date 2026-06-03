import 'package:flutter/material.dart';
import 'package:lu_campus_wallet/ui/home/home_page.dart';
import 'package:lu_campus_wallet/ui/card/card_page.dart';
import 'package:lu_campus_wallet/ui/education/education_fees_page.dart';
import 'package:lu_campus_wallet/ui/more/more_services_page.dart';
class AppBottomNav extends StatefulWidget {
  final int index;
  const AppBottomNav({super.key, required this.index});
  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}
class _AppBottomNavState extends State<AppBottomNav> {
  late int _i;
  @override
  void initState() {
    _i = widget.index;
    super.initState();
  }
  void _go(int i) {
    if (i == _i) return;
    setState(() => _i = i);
    final routes = [HomePage.route, CardPage.route, EducationFeesPage.route, MoreServicesPage.route];
    Navigator.of(context).pushReplacementNamed(routes[i]);
  }
  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: _i,
      onDestinationSelected: _go,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.credit_card_outlined), selectedIcon: Icon(Icons.credit_card), label: 'Cards'),
        NavigationDestination(icon: Icon(Icons.qr_code_2), selectedIcon: Icon(Icons.qr_code), label: 'Fast Pay'),
        NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'More'),
      ],
    );
  }
}
