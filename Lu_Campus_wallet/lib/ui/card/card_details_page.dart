import 'package:flutter/material.dart';
import 'package:lu_campus_wallet/models/card_item.dart';

class CardDetailsPage extends StatelessWidget {
  static const route = '/card/details';
  final CardItem card;
  const CardDetailsPage({super.key, required this.card});


  String _formatBdPhone(String raw) {
    var p = raw.trim();
    if (p.isEmpty) return '';
    p = p.replaceAll(RegExp(r'\D'), '');
    if (p.startsWith('880')) {
      // ok
    } else if (p.startsWith('01')) {
      p = '880$p';
    } else if (p.startsWith('1')) {
      p = '880$p';
    }
    return '+$p';
  }

  String _blood(String b) {
    final t = (b.isEmpty ? '' : b.toUpperCase());
    const valid = {'A+','A-','B+','B-','AB+','AB-','O+','O-'};
    if (valid.contains(t)) return t;
    return t.isEmpty ? 'N/A' : t;
  }

  @override
  Widget build(BuildContext context) {

    final active = true;
    final phone = _formatBdPhone(card.phone);
    final blood = _blood(card.blood);

    final heroTag = (card.id.isNotEmpty ? card.id : 'card-details-hero');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Details'),
        backgroundColor: const Color(0xFF0C58B5),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            Hero(
              tag: heroTag,
              child: Container(
                height: 190,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0C58B5), Color(0xFF3776E3)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.15),
                      blurRadius: 16,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(right: -32, top: -32, child: _bubble(150, .10)),
                    Positioned(left: -24, bottom: -24, child: _bubble(130, .08)),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [

                              Container(
                                height: 36,
                                width: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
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
                              _statusChip(active),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _photoBox(name: card.userName),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _kv('Name',   card.userName),
                                    const SizedBox(height: 6),
                                    _kv('ID',     card.reg),
                                    const SizedBox(height: 6),
                                    _kv('Issue',  card.issue),
                                    _kv('Expire', card.expire),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 14,
                      bottom: 14,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.95),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.qr_code_2,
                            size: 32, color: Color(0xFF0C58B5)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Details list (original card style)
            _infoTile(context, Icons.person, 'Name', card.userName),
            _infoTile(context, Icons.confirmation_number_outlined, 'ID', card.reg),
            _infoTile(context, Icons.event_available, 'Issue On', card.issue),
            _infoTile(context, Icons.event_busy, 'Expire On', card.expire),
            _infoTile(context, Icons.call, 'Phone', phone),
            _infoTile(context, Icons.bloodtype_outlined, 'Blood', blood),
            _infoTile(
              context,
              Icons.verified,
              'Status',
              'Activated',
              valueColor: const Color(0xFF19C37D),
            ),

            const SizedBox(height: 22),

            // Barcode + code
            _barcode(card.reg),
            const SizedBox(height: 8),
            Center(
              child: Text(
                card.reg,
                style: const TextStyle(
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0C58B5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _infoTile(BuildContext context, IconData icon, String title, String value, {Color? valueColor}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0C58B5)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
          ),
          Flexible(
            child: Text(
              value.isEmpty ? '—' : value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barcode(String code) {
    final bars = List.generate(28, (i) => i);
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: Row(
            children: bars
                .map((i) => Expanded(
              flex: i.isEven ? 2 : 1,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 1),
                color: i.isEven ? Colors.black : Colors.black12,
              ),
            ))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _bubble(double size, double opacity) {
    return Opacity(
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

  Widget _statusChip(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF19C37D) : const Color(0xFFE94F37),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Activated' : 'Deactivated',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }

  Widget _photoBox({required String name}) {
    return Container(
      width: 88,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(.25)),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          // default human photo here
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              image: const DecorationImage(
                image: AssetImage('assets/default_user.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            k,
            style: TextStyle(
              color: Colors.white.withOpacity(.85),
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: Text(
            v.isEmpty ? '—' : v,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
