import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lu_campus_wallet/ui/home/home_page.dart';

class EducationFeesPage extends StatefulWidget {
  static const route = '/education-fees';
  const EducationFeesPage({super.key});

  @override
  State<EducationFeesPage> createState() => _EducationFeesPageState();
}

class _EducationFeesPageState extends State<EducationFeesPage> {
  final idCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  bool processing = false;

  User get _user => FirebaseAuth.instance.currentUser!;
  CollectionReference<Map<String, dynamic>> get _payments =>
      FirebaseFirestore.instance.collection('payments');

  @override
  void dispose() {
    idCtrl.dispose();
    amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final id = idCtrl.text.trim();
    final amountText = amountCtrl.text.trim();
    final amount = double.tryParse(amountText);

    if (id.isEmpty || amountText.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid ID and Amount')),
      );
      return;
    }

    setState(() => processing = true);

    try {
      // write: createdAt + createdAtMs (instant client sort)
      await _payments.add({
        'uid': _user.uid,
        'studentId': id,
        'amount': amount,
        'status': 'Success',
        'method': 'Wallet',
        'createdAt': FieldValue.serverTimestamp(),
        'createdAtMs': DateTime.now().millisecondsSinceEpoch,
      });

      if (!mounted) return;
      setState(() => processing = false);

      // success bottom sheet
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Color(0xFF19C37D), size: 60),
              const SizedBox(height: 8),
              const Text('Payment Successful',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('ID: $id • Amount: ৳${amount.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0C58B5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Close',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      );

      // clear
      idCtrl.clear();
      amountCtrl.clear();
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      setState(() => processing = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final btnDisabled =
        processing || idCtrl.text.isEmpty || amountCtrl.text.isEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C58B5),
        title: const Text('Education Fees'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () async {
            final popped = await Navigator.maybePop(context);
            if (!popped && context.mounted) {
              Navigator.pushReplacementNamed(context, HomePage.route);
            }
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 10),
          _headerCard(
            title: 'Pay Your Tuition & Exam Fees',
            subtitle: 'Use your LU Campus Wallet to pay fees quickly.',
          ),
          const SizedBox(height: 20),
          _input(
            controller: idCtrl,
            label: 'Student ID / Registration No',
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 14),
          _input(
            controller: amountCtrl,
            label: 'Enter Amount (৳)',
            icon: Icons.currency_exchange,
            keyboard: TextInputType.number,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: btnDisabled ? null : _pay,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C58B5),
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: processing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Pay Now',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 28),


          const Text(
            'Recent Payments',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0C58B5)),
          ),
          const SizedBox(height: 12),
          _historyStream(uid: _user.uid),
        ],
      ),
    );
  }

  // ---------- Widgets ----------

  Widget _historyStream({required String uid}) {

    final query = _payments
        .where('uid', isEqualTo: uid)
        .limit(50);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snap.hasError) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Text(
              'Error loading payments:\n${snap.error}',
              style: const TextStyle(color: Colors.redAccent),
            ),
          );
        }

        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3))
              ],
            ),
            child: const Center(
              child: Text(
                'No payments yet.',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          );
        }


        final docs = snap.data!.docs.toList();
        docs.sort((a, b) {
          final ams = (a.data()['createdAtMs'] ?? 0) as int;
          final bms = (b.data()['createdAtMs'] ?? 0) as int;
          if (ams != 0 || bms != 0) return bms.compareTo(ams);
          final ats = a.data()['createdAt'];
          final bts = b.data()['createdAt'];
          final ad = ats is Timestamp ? ats.toDate() : DateTime.fromMillisecondsSinceEpoch(0);
          final bd = bts is Timestamp ? bts.toDate() : DateTime.fromMillisecondsSinceEpoch(0);
          return bd.compareTo(ad);
        });

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final d = docs[i].data();
            final amount = (d['amount'] as num?)?.toDouble() ?? 0.0;
            final id = d['studentId']?.toString() ?? '';
            final method = d['method']?.toString() ?? 'Wallet';
            final status = d['status']?.toString() ?? 'Success';


            DateTime? time;
            final ts = d['createdAt'];
            if (ts is Timestamp) {
              time = ts.toDate();
            } else if (d['createdAtMs'] is int) {
              time = DateTime.fromMillisecondsSinceEpoch(d['createdAtMs'] as int);
            }
            final dateStr = time == null
                ? '--'
                : DateFormat('dd MMM, yyyy • hh:mm a').format(time);

            final success = status.toLowerCase() == 'success';

            return TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 350),
              tween: Tween(begin: 0.97, end: 1),
              builder: (_, v, child) =>
                  Transform.scale(scale: v, child: child),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(.04),
                        blurRadius: 8,
                        offset: const Offset(0, 3))
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF4FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.receipt_long,
                          color: Color(0xFF0C58B5)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('৳${amount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 2),
                          Text('ID: $id • $method',
                              style: const TextStyle(
                                  color: Colors.black54, fontSize: 12)),
                          const SizedBox(height: 2),
                          Text(dateStr,
                              style: const TextStyle(
                                  color: Colors.black45, fontSize: 12)),
                        ],
                      ),
                    ),
                    _statusPill(
                        success ? 'Success' : 'Failed',
                        success
                            ? const Color(0xFF19C37D)
                            : const Color(0xFFE94F37)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _statusPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration:
      BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }

  Widget _headerCard({required String title, required String subtitle}) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 500),
      tween: Tween(begin: 0.95, end: 1),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF0C58B5), Color(0xFF3776E3)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(.1),
                blurRadius: 10,
                offset: const Offset(0, 6))
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.school, color: Colors.white, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: const TextStyle(color: Colors.white70)),
                  ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboard,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey.shade100,
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: Color(0xFF0C58B5), width: 1.5)),
      ),
      onChanged: (_) => setState(() {}),
    );
  }
}
