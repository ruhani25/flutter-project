import 'package:flutter/material.dart';

class CardRechargePage extends StatefulWidget {
  static const route = '/card-recharge';
  const CardRechargePage({super.key});

  @override
  State<CardRechargePage> createState() => _CardRechargePageState();
}

class _CardRechargePageState extends State<CardRechargePage> {
  final amtCtrl = TextEditingController();
  bool recharging = false;

  @override
  void dispose() {
    amtCtrl.dispose();
    super.dispose();
  }

  Future<void> _recharge() async {
    if (amtCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter amount')));
      return;
    }
    setState(() => recharging = true);
    await Future.delayed(const Duration(milliseconds: 900));
    setState(() => recharging = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recharge Successful ✅')));
  }

  @override
  Widget build(BuildContext context) {
    final disabled = recharging || amtCtrl.text.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('1Card Recharge'),
        backgroundColor: const Color(0xFF0C58B5),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 400),
            tween: Tween(begin: 0.95, end: 1),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF0C58B5), Color(0xFF3776E3)]),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(.12), blurRadius: 12, offset: const Offset(0, 6))],
              ),
              child: Row(
                children: const [
                  Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 36),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text('Recharge your smart campus card instantly',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: amtCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Amount (৳)',
              prefixIcon: const Icon(Icons.attach_money),
              filled: true,
              fillColor: Colors.grey.shade100,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
              focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: Color(0xFF0C58B5), width: 1.5)),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: disabled ? null : _recharge,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C58B5),
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: recharging
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Recharge Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
