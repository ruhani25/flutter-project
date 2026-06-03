import 'package:flutter/material.dart';
import 'package:lu_campus_wallet/services/firestore_service.dart';
import 'package:lu_campus_wallet/models/shop.dart';
import 'package:url_launcher/url_launcher.dart';
class ShopLocationPage extends StatelessWidget {
  static const route = '/shops';
  const ShopLocationPage({super.key});
  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('Shop Location')),
      body: StreamBuilder<List<Shop>>(
        stream: fs.shopsStream(),
        builder: (c, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final shops = s.data!;
          return ListView.separated(
            itemBuilder: (_, i) {
              final e = shops[i];
              return ListTile(
                leading: const Icon(Icons.place),
                title: Text(e.name),
                subtitle: Text('${e.address}\n${e.ext}'),
                isThreeLine: true,
                trailing: IconButton(icon: const Icon(Icons.phone), onPressed: () => launchUrl(Uri.parse('tel:${e.phone}'))),
              );
            },
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemCount: shops.length,
          );
        },
      ),
    );
  }
}
