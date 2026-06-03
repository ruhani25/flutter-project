import 'package:flutter/material.dart';

class QRPaymentPage extends StatefulWidget {
  static const route = '/qr-payment';
  const QRPaymentPage({super.key});

  @override
  State<QRPaymentPage> createState() => _QRPaymentPageState();
}

class _QRPaymentPageState extends State<QRPaymentPage> {
  bool scanning = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Payment'),
        backgroundColor: const Color(0xFF0C58B5),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 500),
                tween: Tween(begin: 0.9, end: 1),
                curve: Curves.easeOutBack,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(.08), blurRadius: 10)],
                  ),
                  child: const Icon(Icons.qr_code_2, size: 140, color: Color(0xFF0C58B5)),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Scan a QR Code to Make Payment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: scanning
                      ? null
                      : () async {
                    setState(() => scanning = true);
                    await Future.delayed(const Duration(seconds: 2));
                    if (!mounted) return;
                    setState(() => scanning = false);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment completed via QR ✅')));
                  },
                  icon: const Icon(Icons.camera_alt),
                  label: Text(scanning ? 'Scanning...' : 'Open Scanner'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0C58B5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
