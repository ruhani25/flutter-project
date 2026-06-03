import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddCardPage extends StatefulWidget {
  static const route = '/card/add';
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final _formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final regCtrl = TextEditingController();
  final issueCtrl = TextEditingController();
  final expireCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  String blood = 'O+';
  String status = 'Activated';

  bool saving = false;

  User get _user => FirebaseAuth.instance.currentUser!;
  DocumentReference<Map<String, dynamic>> get _doc =>
      FirebaseFirestore.instance.collection('cards').doc(_user.uid);

  @override
  void dispose() {
    nameCtrl.dispose();
    regCtrl.dispose();
    issueCtrl.dispose();
    expireCtrl.dispose();
    phoneCtrl.dispose();
    super.dispose();
  }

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

  Future<void> _pickDate(TextEditingController ctrl) async {
    final now = DateTime.now();
    final initial = now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 6),
      lastDate: DateTime(now.year + 6),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF0C58B5)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      ctrl.text = DateFormat('dd MMM, yyyy').format(picked);
      setState(() {});
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => saving = true);

    try {
      final payload = {
        'userName': nameCtrl.text.trim(),
        'reg': regCtrl.text.trim(),
        'issue': issueCtrl.text.trim(),
        'expire': expireCtrl.text.trim(),
        'phone': _formatBdPhone(phoneCtrl.text),
        'blood': blood,
        'status': status, // 'Activated' | 'Deactivated'
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
      };


      await _doc.set(payload, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Card saved successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSave = !saving;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add / Update Card'),
        backgroundColor: const Color(0xFF0C58B5),
        actions: [
          TextButton(
            onPressed: canSave ? _save : null,
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: AbsorbPointer(
        absorbing: saving,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _input(
                      controller: nameCtrl,
                      label: 'Name',
                      icon: Icons.person_outline,
                      validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter name' : null,
                    ),
                    const SizedBox(height: 12),
                    _input(
                      controller: regCtrl,
                      label: 'ID (Registration No)',
                      icon: Icons.confirmation_number_outlined,
                      validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter ID' : null,
                    ),
                    const SizedBox(height: 12),
                    _dateInput(
                      controller: issueCtrl,
                      label: 'Issue On',
                      icon: Icons.event_available,
                      onPick: () => _pickDate(issueCtrl),
                    ),
                    const SizedBox(height: 12),
                    _dateInput(
                      controller: expireCtrl,
                      label: 'Expire On',
                      icon: Icons.event_busy,
                      onPick: () => _pickDate(expireCtrl),
                    ),
                    const SizedBox(height: 12),
                    _input(
                      controller: phoneCtrl,
                      label: 'Phone (+8801XXXXXXXXX)',
                      icon: Icons.call_outlined,
                      keyboard: TextInputType.phone,
                      validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter phone' : null,
                    ),
                    const SizedBox(height: 12),

                    // Blood Group
                    _dropdown<String>(
                      label: 'Blood Group',
                      value: blood,
                      icon: Icons.bloodtype_outlined,
                      items: const ['O+','O-','A+','A-','B+','B-','AB+','AB-'],
                      onChanged: (v) => setState(() => blood = v!),
                    ),
                    const SizedBox(height: 12),

                    // Status
                    _dropdown<String>(
                      label: 'Status',
                      value: status,
                      icon: Icons.verified_user_outlined,
                      items: const ['Activated', 'Deactivated'],
                      onChanged: (v) => setState(() => status = v!),
                    ),

                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: canSave ? _save : null,
                        icon: saving
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          saving ? 'Saving...' : 'Save Card',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0C58B5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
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
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey.shade100,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFF0C58B5), width: 1.5),
        ),
      ),
    );
  }

  Widget _dateInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required VoidCallback onPick,
  }) {
    return GestureDetector(
      onTap: onPick,
      child: AbsorbPointer(
        child: _input(
          controller: controller,
          label: label,
          icon: icon,
          validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Pick a date' : null,
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required IconData icon,
    required ValueChanged<T?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey.shade100,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFF0C58B5), width: 1.5),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          onChanged: onChanged,
          items: items
              .map((e) => DropdownMenuItem<T>(
            value: e,
            child: Text(e.toString()),
          ))
              .toList(),
        ),
      ),
    );
  }
}
