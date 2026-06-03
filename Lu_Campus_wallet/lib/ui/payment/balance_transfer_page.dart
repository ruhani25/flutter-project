import 'package:flutter/material.dart';

class BalanceTransferPage extends StatefulWidget {
  static const route = '/balance-transfer';
  const BalanceTransferPage({super.key});

  @override
  State<BalanceTransferPage> createState() => _BalanceTransferPageState();
}

class _BalanceTransferPageState extends State<BalanceTransferPage> {
  final toCtrl = TextEditingController();
  final amtCtrl = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    toCtrl.dispose();
    amtCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (toCtrl.text.trim().isEmpty || amtCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill all fields')));
      return;
    }
    setState(() => sending = true);
    await Future.delayed(const Duration(milliseconds: 900));
    setState(() => sending = false);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Transfer Successful'),
        content: Text('To: ${toCtrl.text}\nAmount: ৳${amtCtrl.text}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final disabled = sending || toCtrl.text.isEmpty || amtCtrl.text.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Balance Transfer'),
        backgroundColor: const Color(0xFF0C58B5),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _tile(icon: Icons.person_outline, label: 'Receiver Email / ID', controller: toCtrl),
          const SizedBox(height: 14),
          _tile(icon: Icons.currency_exchange, label: 'Amount (৳)', controller: amtCtrl, keyboard: TextInputType.number),
          const SizedBox(height: 22),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: disabled ? null : _send,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C58B5),
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: sending
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Send', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          )
        ],
      ),
    );
  }

  Widget _tile({required IconData icon, required String label, required TextEditingController controller, TextInputType? keyboard}) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 350),
      tween: Tween(begin: 0.97, end: 1),
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.grey.shade100,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: Color(0xFF0C58B5), width: 1.5)),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }
}
