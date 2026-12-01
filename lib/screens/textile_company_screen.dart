import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/textile_company.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_button.dart';

class TextileCompanyScreen extends StatefulWidget {
  const TextileCompanyScreen({super.key});
  @override
  State<TextileCompanyScreen> createState() => _TextileCompanyScreenState();
}

class _TextileCompanyScreenState extends State<TextileCompanyScreen> {
  final db = DatabaseHelper.instance;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final number = TextEditingController();
  final location = TextEditingController();
  final subdivision = TextEditingController();
  final owner = TextEditingController();
  final search = TextEditingController();
  List<TextileCompany> items = [];
  TextileCompany? editing;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final rows = await db.query('textile_companies', orderBy: 'name');
    if (!mounted) return;
    setState(() => items = rows.map(TextileCompany.fromMap).where((x) {
      final q = search.text.toLowerCase();
      return q.isEmpty || x.name.toLowerCase().contains(q) || x.textileNumber.toLowerCase().contains(q);
    }).toList());
  }

  void _edit([TextileCompany? item]) {
    editing = item;
    name.text = item?.name ?? '';
    number.text = item?.textileNumber ?? '';
    location.text = item?.location ?? '';
    subdivision.text = item?.subdivision ?? '';
    owner.text = item?.owner ?? '';
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    final existing = await db.query('textile_companies', where: 'textile_number = ?', whereArgs: [number.text.trim()]);
    if (existing.isNotEmpty && (editing == null || existing.first['id'] != editing!.id)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Textile Number already exists')));
      return;
    }
    final model = TextileCompany(name: name.text.trim(), textileNumber: number.text.trim(), location: location.text.trim(), subdivision: subdivision.text.trim(), owner: owner.text.trim());
    editing == null ? await db.insert('textile_companies', model.toMap()) : await db.update('textile_companies', editing!.id!, model.toMap());
    _edit(null);
    await _load();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Future<void> _delete(TextileCompany item) async {
    final result = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Delete record?'), content: const Text('Historical records may be affected if this record is referenced.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('DELETE'))]));
    if (result != true) return;
    try {
      await db.delete('textile_companies', item.id!);
      await _load();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot delete: record is used in existing entries')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('TEXTILE COMPANY')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Form(key: formKey, child: Column(children: [
        AppTextField(controller: name, label: 'Name', validator: Validators.required),
        AppTextField(controller: number, label: 'Textile Number', validator: Validators.required),
        AppTextField(controller: location, label: 'Location', validator: Validators.required),
        AppTextField(controller: subdivision, label: 'Subdivision', validator: Validators.required),
        AppTextField(controller: owner, label: 'Owner', validator: Validators.required),
        AppButton(label: editing == null ? 'SAVE' : 'UPDATE', onPressed: _save),
        if (editing != null) TextButton(onPressed: () => setState(() => _edit(null)), child: const Text('CANCEL EDIT')),
      ])),
      const SizedBox(height: 16),
      TextField(controller: search, decoration: const InputDecoration(labelText: 'Search', prefixIcon: Icon(Icons.search)), onChanged: (_) => _load()),
      ...items.map((x) => Card(child: ListTile(title: Text(x.name), subtitle: Text('${x.textileNumber} • ${x.location} • ${x.subdivision}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(onPressed: () => setState(() => _edit(x)), icon: const Icon(Icons.edit)), IconButton(onPressed: () => _delete(x), icon: const Icon(Icons.delete))])))),
    ]),
  );
}
