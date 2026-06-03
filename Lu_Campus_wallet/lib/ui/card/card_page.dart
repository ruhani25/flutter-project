import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lu_campus_wallet/widgets/app_bottom_nav.dart';
import 'package:lu_campus_wallet/models/card_item.dart';
import 'package:lu_campus_wallet/ui/card/card_details_page.dart';
import 'package:lu_campus_wallet/ui/card/add_card_page.dart'; // ✅ add this import

class CardPage extends StatelessWidget {
  static const route = '/card';
  const CardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final stream = FirebaseFirestore.instance
        .collection('cards')
        .doc(uid)
        .snapshots()
        .map((d) {
      final raw = d.data();
      return raw == null ? null : CardItem.fromMap(raw, d.id);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Campus Card'),
        backgroundColor: const Color(0xFF0C58B5),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_card_outlined),
            tooltip: 'Add / Update Card',
            onPressed: () => Navigator.pushNamed(context, AddCardPage.route),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(index: 1),
      body: StreamBuilder<CardItem?>(
        stream: stream,
        builder: (context, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!s.hasData) {
            return const Center(
              child: Text(
                'No card found.\nTap the "+" button to add your card.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            );
          }

          final card = s.data!;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CardDetailsPage(card: card),
                  ),
                ),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 500),
                  tween: Tween(begin: .95, end: 1),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: _LuIdCard(card: card),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}



class _LuIdCard extends StatelessWidget {
  final CardItem card;
  const _LuIdCard({required this.card});

  String _formatBdPhone(String raw) {
    var p = raw.trim();
    if (p.isEmpty) return '';
    p = p.replaceAll(RegExp(r'\D'), '');
    if (p.startsWith('880')) p = p;
    else if (p.startsWith('01')) p = '880$p';
    else if (p.startsWith('1')) p = '880$p';
    return '+$p';
  }

  String _blood(String b) {
    final t = (b.isEmpty ? '' : b.toUpperCase());
    const valid = {'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'};
    if (valid.contains(t)) return t;
    return t.isEmpty ? 'N/A' : t;
  }

  @override
  Widget build(BuildContext context) {
    final authUser = FirebaseAuth.instance.currentUser;
    final displayName =
    (card.userName.isNotEmpty ? card.userName : (authUser?.displayName ?? ''))
        .trim();
    final fallbackName = authUser?.email ?? 'User';
    final name = displayName.isNotEmpty ? displayName : fallbackName;

    final active = true;
    final phone = _formatBdPhone(card.phone);
    final blood = _blood(card.blood);

    return AspectRatio(
      aspectRatio: 86 / 54,
      child: Hero(
        tag: card.id,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0C58B5), Color(0xFF3776E3)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.18),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              const Positioned(
                right: -30,
                top: -30,
                child: _DecorBubble(size: 150, opacity: .10),
              ),
              const Positioned(
                left: -20,
                bottom: -20,
                child: _DecorBubble(size: 130, opacity: .08),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 34,
                          width: 34,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                            image: const DecorationImage(
                              image: AssetImage('assets/logo.jpg'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Leading University',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .3,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        _StatusChip(active: active, text: 'Activated'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ProfileBox(
                            name: name,
                            image: const AssetImage('assets/default_user.jpg'),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Line(title: 'ID', value: card.reg),
                                const SizedBox(height: 6),
                                _Line(title: 'Issue On', value: card.issue),
                                _Line(title: 'Expire On', value: card.expire),
                                const SizedBox(height: 6),
                                _Line(title: 'Phone', value: phone),
                                _Line(title: 'Blood', value: blood),
                                const Spacer(),
                                _Barcode(code: card.reg),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.95),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.08),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.qr_code_2,
                      size: 34, color: Color(0xFF0C58B5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _DecorBubble extends StatelessWidget {
  final double size;
  final double opacity;
  const _DecorBubble({required this.size, required this.opacity});
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity,
    child: Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
      ),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  final bool active;
  final String text;
  const _StatusChip({required this.active, required this.text});
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 250),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: active ? const Color(0xFF19C37D) : const Color(0xFFE94F37),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    ),
  );
}

class _ProfileBox extends StatelessWidget {
  final String name;
  final ImageProvider image;
  const _ProfileBox({required this.name, required this.image});
  @override
  Widget build(BuildContext context) => Container(
    width: 88,
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(.12),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withOpacity(.25)),
    ),
    padding: const EdgeInsets.all(8),
    child: Column(
      children: [
        Container(
          height: 64,
          width: 64,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(image: image, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
        ),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  final String title;
  final String value;
  const _Line({required this.title, required this.value});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 78,
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(.85),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      Expanded(
        child: Text(
          value.isEmpty ? '—' : value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _Barcode extends StatelessWidget {
  final String code;
  const _Barcode({required this.code});
  @override
  Widget build(BuildContext context) {
    final bars = List.generate(28, (i) => i);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 36,
          width: double.infinity,
          child: Row(
            children: bars
                .map(
                  (i) => Expanded(
                flex: i.isEven ? 2 : 1,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  color: i.isEven
                      ? Colors.white
                      : Colors.white.withOpacity(.12),
                ),
              ),
            )
                .toList(),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          code,
          style: TextStyle(
            letterSpacing: 1.2,
            color: Colors.white.withOpacity(.9),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
