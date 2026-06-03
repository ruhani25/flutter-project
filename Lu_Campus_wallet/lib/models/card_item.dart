class CardItem {
  final String id;
  final String userName;
  final String reg;
  final String issue;
  final String expire;
  final String phone;
  final String blood;
  final String status;
  CardItem({this.id = '', required this.userName, required this.reg, required this.issue, required this.expire, required this.phone, required this.blood, required this.status});
  Map<String, dynamic> toMap() => {'userName': userName, 'reg': reg, 'issue': issue, 'expire': expire, 'phone': phone, 'blood': blood, 'status': status};
  factory CardItem.fromMap(Map<String, dynamic> m, String id) => CardItem(id: id, userName: m['userName'] ?? '', reg: m['reg'] ?? '', issue: m['issue'] ?? '', expire: m['expire'] ?? '', phone: m['phone'] ?? '', blood: m['blood'] ?? '', status: m['status'] ?? 'Deactivated');
}
