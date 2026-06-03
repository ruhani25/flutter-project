import 'package:flutter/material.dart';
import 'package:lu_campus_wallet/ui/contact/share_contact_page.dart';
class MoreServicesPage extends StatelessWidget {
  static const route = '/more';
  const MoreServicesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.handshake, 'title': 'Somporno LU', 'route': null},
      {'icon': Icons.apartment, 'title': 'Hall Portal', 'route': null},
      {'icon': Icons.share, 'title': 'Share contact', 'route': ShareContactPage.route},
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('More Services')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemBuilder: (_, i) {
          final it = items[i];
          return InkWell(
            onTap: () {
              final r = it['route'];
              if (r != null) Navigator.pushNamed(_, r as String);
            },
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 8)]),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(it['icon'] as IconData, size: 32, color: const Color(0xFF0C58B5)),
                const SizedBox(height: 8),
                Text(it['title'] as String, textAlign: TextAlign.center)
              ]),
            ),
          );
        },
      ),
    );
  }
}
