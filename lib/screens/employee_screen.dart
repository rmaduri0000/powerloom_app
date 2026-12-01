import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/employee.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_button.dart';

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});
  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  final db = DatabaseHelper.instance;
  final formKey = GlobalKey<FormState>();
  final number = TextEditingController();
  final name = TextEditingController();
  final mobile = TextEditingController();
  final aadhaar = TextEditingController();
  final search = TextEditingController();
  List<Employee> items = [];
  Employee? editing;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final rows = await db.query('employees', orderBy: 'name');
    if (!mounted) return;
    setState(() => items = rows.map(Employee.fromMap).where((x) {
      final q = search.text.toLowerCase();
      return q.isEmpty || x.name.toLowerCase().contains(q) || x.employeeNumber.toLowerCase().contains(q);
    }).toList());
  }

  void _edit([Employee? item]) {
    editing = item;
    number.text = item?.employeeNumber ?? '';
    name.text = item?.name ?? '';
    mobile.text = item?.mobile ?? '';
    aadhaar.text = item?.aadhaar ?? '';
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    final existing = await db.query('employees', where: 'employee_number = ?', whereArgs: [number.text.trim()]);
    if (existing.isNotEmpty && (editing == null || existing.first['id'] != editing!.id)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Employee Number already exists')));
      return;
    }
    final model = Employee(employeeNumber: number.text.trim(), name: name.text.trim(), mobile: mobile.text.trim(), aadhaar: aadhaar.text.trim());
    editing == null ? await db.insert('employees', model.toMap()) : await db.update('employees', editing!.id!, model.toMap());
    _edit(null);
    await _load();
  }

  Future<void> _delete(Employee item) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Delete record?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('DELETE'))]));
    if (ok == true) {
      try { await db.delete('employees', item.id!); await _load(); } catch (_) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot delete: employee is used in existing entries')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('EMPLOYEE')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Form(key: formKey, child: Column(children: [
        AppTextField(controller: number, label: 'Employee Number', validator: Validators.required),
        AppTextField(controller: name, label: 'Employee Name', validator: Validators.required),
        AppTextField(controller: mobile, label: 'Employee Mobile', keyboardType: TextInputType.phone, validator: Validators.mobile),
        AppTextField(controller: aadhaar, label: 'Employee Aadhaar (optional)', keyboardType: TextInputType.number, validator: Validators.aadhaar),
        AppButton(label: editing == null ? 'SAVE' : 'UPDATE', onPressed: _save),
      ])),
      const SizedBox(height: 16),
      TextField(controller: search, decoration: const InputDecoration(labelText: 'Search', prefixIcon: Icon(Icons.search)), onChanged: (_) => _load()),
      ...items.map((x) => Card(child: ListTile(title: Text('${x.employeeNumber} - ${x.name}'), subtitle: Text(x.mobile), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(onPressed: () => setState(() => _edit(x)), icon: const Icon(Icons.edit)), IconButton(onPressed: () => _delete(x), icon: const Icon(Icons.delete))])))),
    ]),
  );
}
