class Contact {
  final String id;
  final String name;
  final String primaryEmail;
  final String secondaryEmail;
  final String phone;
  final String mobile;
  final String organization;
  final String regId;
  Contact({this.id = '', required this.name, required this.primaryEmail, required this.secondaryEmail, required this.phone, required this.mobile, required this.organization, required this.regId});
  Map<String, dynamic> toMap() => {'name': name, 'primaryEmail': primaryEmail, 'secondaryEmail': secondaryEmail, 'phone': phone, 'mobile': mobile, 'organization': organization, 'id': regId};
  factory Contact.fromMap(Map<String, dynamic> m, String id) => Contact(id: id, name: m['name'] ?? '', primaryEmail: m['primaryEmail'] ?? '', secondaryEmail: m['secondaryEmail'] ?? '', phone: m['phone'] ?? '', mobile: m['mobile'] ?? '', organization: m['organization'] ?? '', regId: m['id'] ?? '');
}
