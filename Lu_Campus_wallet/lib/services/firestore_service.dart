import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lu_campus_wallet/models/shop.dart';
import 'package:lu_campus_wallet/models/card_item.dart';
import 'package:lu_campus_wallet/models/contact.dart';
class FirestoreService {
  final _db = FirebaseFirestore.instance;
  Stream<List<Shop>> shopsStream() {
    return _db.collection('shops').orderBy('name').snapshots().map((s) => s.docs.map((d) => Shop.fromMap(d.data(), d.id)).toList());
  }
  Stream<CardItem?> cardStream(String uid) {
    return _db.collection('cards').doc(uid).snapshots().map((d) => d.data() == null ? null : CardItem.fromMap(d.data()!, d.id));
  }
  Stream<Contact?> contactStream(String uid) {
    return _db.collection('contacts').doc(uid).snapshots().map((d) => d.data() == null ? null : Contact.fromMap(d.data()!, d.id));
  }
  Future<void> upsertContact(String uid, Contact c) {
    return _db.collection('contacts').doc(uid).set(c.toMap(), SetOptions(merge: true));
  }
  Future<void> seedIfEmpty(String uid) async {
    final shops = await _db.collection('shops').limit(1).get();
    if (shops.docs.isEmpty) {
      final batch = _db.batch();
      final data = [
        Shop(name: 'Mojo', phone: '01638205861', ext: '3-6100004', address: 'south shurma, 1st gate, Lu'),
        Shop(name: 'LU Campus Store', phone: '01811458825', ext: '3-6100015', address: 'South surma, ABC, LU'),
        Shop(name: 'SARAH', phone: '01790632008', ext: '3-6100016', address: 'Mubin tower, Cd, LU'),
        Shop(name: '7vai', phone: '01521256363', ext: '3-6100017', address: 'South Shurma, AB, LU'),
        Shop(name: 'jamil CANTEEN', phone: '01521256363', ext: '3-6100018', address: 'China Market, NG, LU'),
        Shop(name: 'MAMAR-cha-', phone: '01992763320', ext: '3-6100019', address: 'Karim Housing, SC, LU'),
        Shop(name: 'LU-library', phone: '01847140193', ext: '3-6100012', address: 'OMUK  Tower, LU'),
      ];
      for (final s in data) {
        batch.set(_db.collection('shops').doc(), s.toMap());
      }
      batch.set(_db.collection('cards').doc(uid), CardItem(userName: 'User', reg: '183-16-348', issue: '2018-08-11', expire: '2026-08-31', phone: '+8801XXXXXXXXX', blood: 'N/A', status: 'Deactivated').toMap());
      batch.set(_db.collection('contacts').doc(uid), Contact(name: 'User', primaryEmail: 'user@mail.com', secondaryEmail: '', phone: '01XXXXXXXXX', mobile: '01XXXXXXXXX', organization: 'Daffodil Software Limited', regId: '183-16-348').toMap());
      await batch.commit();
    }
  }
}
