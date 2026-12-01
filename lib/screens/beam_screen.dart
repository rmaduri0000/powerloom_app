import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/beam.dart';
import '../models/textile_company.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_button.dart';

class BeamScreen extends StatefulWidget {
  const BeamScreen({super.key});
  @override
  State<BeamScreen> createState() => _BeamScreenState();
}

class _BeamScreenState extends State<BeamScreen> {
  final db = DatabaseHelper.instance;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final number = TextEditingController();
  final pageCount = TextEditingController();
  final fiscalYear = TextEditingController(text: '2026-27');
  final rate = TextEditingController(text: '0');
  final beamTypeController = TextEditingController(text: 'Main');
  final search = TextEditingController();
  String beamType = 'Main';
  List<TextileCompany> companies = [];
  List<Beam> items = [];
  TextileCompany? company;
  Beam? editing;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final companyRows = await db.query('textile_companies', orderBy: 'name');
    final rows = await db.query('beams', orderBy: 'beam_name');
    if (!mounted) return;
    setState(() {
      companies = companyRows.map(TextileCompany.fromMap).toList();
      items = rows.map(Beam.fromMap).where((x) {
        final q = search.text.toLowerCase();
        return q.isEmpty || x.beamName.toLowerCase().contains(q) || x.beamNumber.toLowerCase().contains(q);
      }).toList();
    });
  }

  void _edit([Beam? item]) {
    editing = item;
    name.text = item?.beamName ?? '';
    number.text = item?.beamNumber ?? '';
    pageCount.text = item?.pageCount.toString() ?? '';
    fiscalYear.text = item?.fiscalYear ?? '2026-27';
    rate.text = item?.rate.toStringAsFixed(2) ?? '0';
    beamType = item?.beamType ?? 'Main';
    beamTypeController.text = beamType;
    company = companies.where((x) => x.id == item?.textileCompanyId).firstOrNull;
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate() || company == null) return;
    final existing = await db.query('beams', where: 'beam_number = ?', whereArgs: [number.text.trim()]);
    if (existing.isNotEmpty && (editing == null || existing.first['id'] != editing!.id)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Beam Number already exists')));
      return;
    }
    beamType = beamTypeController.text.trim();
    if (beamType.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Beam Type is required')),
        );
      }
      return;
    }
    final model = Beam(beamName: name.text.trim(), beamNumber: number.text.trim(), pageCount: int.parse(pageCount.text), fiscalYear: fiscalYear.text.trim(), rate: double.parse(rate.text), beamType: beamType, textileCompanyId: company!.id!);
    editing == null ? await db.insert('beams', model.toMap()) : await db.update('beams', editing!.id!, model.toMap());
    _edit(null);
    await _load();
  }

  Future<void> _delete(Beam item) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Delete record?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('DELETE'))]));
    if (ok == true) {
      try { await db.delete('beams', item.id!); await _load(); } catch (_) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot delete: beam is used in existing entries')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('BEAM')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Form(key: formKey, child: Column(children: [
        AppTextField(controller: name, label: 'Beam Name', validator: Validators.required),
        AppTextField(controller: number, label: 'Beam Number', validator: Validators.required),
        AppTextField(controller: pageCount, label: 'Page Count', keyboardType: TextInputType.number, validator: Validators.integer),
        AppTextField(controller: fiscalYear, label: 'Fiscal Year', validator: Validators.required),
        AppTextField(controller: rate, label: 'Rate', keyboardType: TextInputType.number, validator: Validators.amount),
        AppTextField(
          controller: beamTypeController,
          label: 'Beam Type',
          validator: Validators.required,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<TextileCompany>(value: company, decoration: const InputDecoration(labelText: 'Textile Number'), items: companies.map((x) => DropdownMenuItem(value: x, child: Text('${x.textileNumber} - ${x.name}'))).toList(), onChanged: (x) => setState(() => company = x)),
        const SizedBox(height: 12),
        AppButton(label: editing == null ? 'SAVE' : 'UPDATE', onPressed: _save),
      ])),
      const SizedBox(height: 16),
      TextField(controller: search, decoration: const InputDecoration(labelText: 'Search', prefixIcon: Icon(Icons.search)), onChanged: (_) => _load()),
      ...items.map((x) => Card(child: ListTile(title: Text('${x.beamName} - ${x.beamNumber}'), subtitle: Text('${x.beamType} • ${x.pageCount} pages • ${x.fiscalYear}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(onPressed: () => setState(() => _edit(x)), icon: const Icon(Icons.edit)), IconButton(onPressed: () => _delete(x), icon: const Icon(Icons.delete))])))),
    ]),
  );
}
