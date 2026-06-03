class Shop {
  final String id;
  final String name;
  final String phone;
  final String ext;
  final String address;
  Shop({this.id = '', required this.name, required this.phone, required this.ext, required this.address});
  Map<String, dynamic> toMap() => {'name': name, 'phone': phone, 'ext': ext, 'address': address};
  factory Shop.fromMap(Map<String, dynamic> m, String id) => Shop(id: id, name: m['name'] ?? '', phone: m['phone'] ?? '', ext: m['ext'] ?? '', address: m['address'] ?? '');
}
