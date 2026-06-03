import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lu_campus_wallet/services/firestore_service.dart';
import 'package:lu_campus_wallet/models/contact.dart';
class ShareContactPage extends StatefulWidget {
  static const route = '/share-contact';
  const ShareContactPage({super.key});
  @override
  State<ShareContactPage> createState() => _ShareContactPageState();
}
class _ShareContactPageState extends State<ShareContactPage> {
  final fs = FirestoreService();
  final uid = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Share Contact')),
      body: StreamBuilder<Contact?>(
        stream: fs.contactStream(uid),
        builder: (c, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final ct = s.data!;
          final name = TextEditingController(text: ct.name);
          final id = TextEditingController(text: ct.regId);
          final pr = TextEditingController(text: ct.primaryEmail);
          final sc = TextEditingController(text: ct.secondaryEmail);
          final ph = TextEditingController(text: ct.phone);
          final mb = TextEditingController(text: ct.mobile);
          final org = TextEditingController(text: ct.organization);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _tile('Name', name),
                _tile('ID', id),
                _tile('Primary Email', pr),
                _tile('Secondary Email', sc),
                _tile('Phone', ph),
                _tile('Mobile', mb),
                _tile('Organization', org),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    final upd = Contact(name: name.text, primaryEmail: pr.text, secondaryEmail: sc.text, phone: ph.text, mobile: mb.text, organization: org.text, regId: id.text);
                    await fs.upsertContact(uid, upd);
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  Widget _tile(String title, TextEditingController c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        decoration: InputDecoration(labelText: title, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }
}
