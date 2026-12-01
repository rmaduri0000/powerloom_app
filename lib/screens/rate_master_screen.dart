import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/rate_model.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_button.dart';

class RateMasterScreen extends StatefulWidget {
  const RateMasterScreen({super.key});
  @override
  State<RateMasterScreen> createState() => _RateMasterScreenState();
}

class _RateMasterScreenState extends State<RateMasterScreen> {
  final db = DatabaseHelper.instance;
  final formKey = GlobalKey<FormState>();
  String beamType = 'Main';
  final beamTypeController = TextEditingController(text: 'Main');
  final from = TextEditingController();
  final to = TextEditingController();
  final textileRate = TextEditingController();
  final employeeRate = TextEditingController();
  List<RateModel> items = [];
  RateModel? editing;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final rows = await db.query('rate_master', orderBy: 'beam_type, page_count_from');
    if (!mounted) return;
    setState(() => items = rows.map(RateModel.fromMap).toList());
  }

  void _edit([RateModel? item]) {
    editing = item;
    beamType = item?.beamType ?? 'Main';
    beamTypeController.text = beamType;
    from.text = item?.pageCountFrom.toString() ?? '';
    to.text = item?.pageCountTo.toString() ?? '';
    textileRate.text = item?.textileRate.toStringAsFixed(2) ?? '';
    employeeRate.text = item?.employeeRate.toStringAsFixed(2) ?? '';
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    final start = int.parse(from.text);
    final end = int.parse(to.text);
    if (end < start) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Page Count To must be equal or greater')));
      return;
    }
    beamType = beamTypeController.text.trim();
    if (beamType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Beam Type is required')),
      );
      return;
    }
    final model = RateModel(beamType: beamType, pageCountFrom: start, pageCountTo: end, textileRate: double.parse(textileRate.text), employeeRate: double.parse(employeeRate.text));
    editing == null ? await db.insert('rate_master', model.toMap()) : await db.update('rate_master', editing!.id!, model.toMap());
    _edit(null);
    await _load();
  }

  Future<void> _delete(RateModel item) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Delete record?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('DELETE'))]));
    if (ok == true) { await db.delete('rate_master', item.id!); await _load(); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('RATE MASTER')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Form(key: formKey, child: Column(children: [
        AppTextField(
          controller: beamTypeController,
          label: 'Beam Type',
          validator: Validators.required,
        ),
        const SizedBox(height: 12),
        AppTextField(controller: from, label: 'Page Count From', keyboardType: TextInputType.number, validator: Validators.integer),
        AppTextField(controller: to, label: 'Page Count To', keyboardType: TextInputType.number, validator: Validators.integer),
        AppTextField(controller: textileRate, label: 'Textile Rate', keyboardType: TextInputType.number, validator: Validators.amount),
        AppTextField(controller: employeeRate, label: 'Employee Rate', keyboardType: TextInputType.number, validator: Validators.amount),
        AppButton(label: editing == null ? 'SAVE' : 'UPDATE', onPressed: _save),
      ])),
      const SizedBox(height: 16),
      ...items.map((x) => Card(child: ListTile(title: Text('${x.beamType}: ${x.pageCountFrom}-${x.pageCountTo}'), subtitle: Text('Textile ₹${x.textileRate} • Employee ₹${x.employeeRate}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(onPressed: () => setState(() => _edit(x)), icon: const Icon(Icons.edit)), IconButton(onPressed: () => _delete(x), icon: const Icon(Icons.delete))])))),
    ]),
  );
}
