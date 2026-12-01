import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/beam.dart';
import '../models/daily_entry.dart';
import '../models/employee.dart';
import '../models/textile_company.dart';
import '../services/calculation_service.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_button.dart';

class DailyEntryScreen extends StatefulWidget {
  const DailyEntryScreen({super.key});
  @override
  State<DailyEntryScreen> createState() => _DailyEntryScreenState();
}

class _DailyEntryScreenState extends State<DailyEntryScreen> {
  final db = DatabaseHelper.instance;
  final formKey = GlobalKey<FormState>();
  DateTime date = DateTime.now();
  Employee? employee;
  Beam? beam;
  TextileCompany? textile;
  String beamType = 'Main';
  final beamTypeController = TextEditingController(text: 'Main');
  final pageCount = TextEditingController();
  final subdivision = TextEditingController();
  final textileAmount = TextEditingController();
  final employeeAmount = TextEditingController();
  final totalDailyCount = TextEditingController();
  final totalWage = TextEditingController();
  final givenWage = TextEditingController();
  final search = TextEditingController();
  List<Employee> employees = [];
  List<Beam> beams = [];
  List<TextileCompany> textiles = [];
  List<Map<String, dynamic>> entries = [];
  DailyEntry? editing;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final employeeRows = await db.query('employees', orderBy: 'name');
    final beamRows = await db.query('beams', orderBy: 'beam_name');
    final textileRows = await db.query('textile_companies', orderBy: 'name');
    final entryRows = await db.rawQuery('''
      SELECT d.*, e.name employee_name, e.employee_number, b.beam_name, b.beam_number,
             t.name textile_name, t.textile_number
      FROM daily_entries d
      JOIN employees e ON e.id=d.employee_id
      JOIN beams b ON b.id=d.beam_id
      JOIN textile_companies t ON t.id=d.textile_company_id
      WHERE e.name LIKE ? OR b.beam_name LIKE ? OR t.name LIKE ?
      ORDER BY d.date DESC
    ''', ['%${search.text}%','%${search.text}%','%${search.text}%']);
    if (!mounted) return;
    setState(() {
      employees = employeeRows.map(Employee.fromMap).toList();
      beams = beamRows.map(Beam.fromMap).toList();
      textiles = textileRows.map(TextileCompany.fromMap).toList();
      entries = entryRows;
    });
  }

  void _applyBeam(Beam? value) {
    setState(() {
      beam = value;
      if (value != null) {
        pageCount.text = value.pageCount.toString();
        beamType = value.beamType;
        textile = textiles.where((x) => x.id == value.textileCompanyId).firstOrNull;
      }
    });
  }

  Future<void> _calculate() async {
    if (beam == null) return;
    final result = await CalculationService().calculate(beamType: beamType, pageCount: int.tryParse(pageCount.text) ?? beam!.pageCount);
    final count = int.tryParse(totalDailyCount.text) ?? 1;
    setState(() {
      textileAmount.text = result.textileAmount.toStringAsFixed(2);
      employeeAmount.text = result.employeeAmount.toStringAsFixed(2);
      totalWage.text = (result.employeeAmount * count).toStringAsFixed(2);
    });
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate() || employee == null || beam == null || textile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select employee, beam and textile')));
      return;
    }
    beamType = beamTypeController.text.trim();
    final model = DailyEntry(date: DateFormat('yyyy-MM-dd').format(date), employeeId: employee!.id!, beamId: beam!.id!, pageCount: int.parse(pageCount.text), beamType: beamType, textileCompanyId: textile!.id!, subdivision: subdivision.text.trim(), textileAmount: double.parse(textileAmount.text), employeeAmount: double.parse(employeeAmount.text), totalDailyCount: int.parse(totalDailyCount.text), totalWage: double.parse(totalWage.text), givenWage: double.parse(givenWage.text));
    editing == null ? await db.insert('daily_entries', model.toMap()) : await db.update('daily_entries', editing!.id!, model.toMap());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entry saved')));
    setState(() => editing = null);
    await _load();
  }

  void _edit(Map<String, dynamic> row) {
    setState(() {
      editing = DailyEntry.fromMap(row);
      date = DateFormat('yyyy-MM-dd').parse(row['date'] as String);
      employee = employees.where((x) => x.id == row['employee_id']).firstOrNull;
      beam = beams.where((x) => x.id == row['beam_id']).firstOrNull;
      textile = textiles.where((x) => x.id == row['textile_company_id']).firstOrNull;
      beamType = row['beam_type'] as String;
      beamTypeController.text = beamType;
      pageCount.text = row['page_count'].toString();
      subdivision.text = row['subdivision'] as String;
      textileAmount.text = (row['textile_amount'] as num).toStringAsFixed(2);
      employeeAmount.text = (row['employee_amount'] as num).toStringAsFixed(2);
      totalDailyCount.text = row['total_daily_count'].toString();
      totalWage.text = (row['total_wage'] as num).toStringAsFixed(2);
      givenWage.text = (row['given_wage'] as num).toStringAsFixed(2);
    });
  }

  Future<void> _delete(int id) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Are you sure you want to delete this record?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('DELETE'))]));
    if (ok == true) { await db.delete('daily_entries', id); await _load(); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('DAILY BEAM COUNT')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Form(key: formKey, child: Column(children: [
        OutlinedButton.icon(onPressed: () async {
          final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime(2100));
          if (picked != null) setState(() => date = picked);
        }, icon: const Icon(Icons.calendar_today), label: Text(DateFormat('dd/MM/yyyy').format(date))),
        const SizedBox(height: 12),
        DropdownButtonFormField<Employee>(value: employee, decoration: const InputDecoration(labelText: 'Employee'), items: employees.map((x) => DropdownMenuItem(value: x, child: Text('${x.employeeNumber} - ${x.name}'))).toList(), onChanged: (x) => setState(() => employee = x)),
        const SizedBox(height: 12),
        AppTextField(
          controller: beamTypeController,
          label: 'Beam Type',
          validator: Validators.required,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<Beam>(value: beam, decoration: const InputDecoration(labelText: 'Beam'), items: beams.map((x) => DropdownMenuItem(value: x, child: Text('${x.beamNumber} - ${x.beamName}'))).toList(), onChanged: _applyBeam),
        const SizedBox(height: 12),
        AppTextField(controller: pageCount, label: 'Page Count', keyboardType: TextInputType.number, validator: Validators.integer),
        DropdownButtonFormField<TextileCompany>(value: textile, decoration: const InputDecoration(labelText: 'Textile Number'), items: textiles.map((x) => DropdownMenuItem(value: x, child: Text('${x.textileNumber} - ${x.name}'))).toList(), onChanged: (x) => setState(() => textile = x)),
        const SizedBox(height: 12),
        AppTextField(controller: subdivision, label: 'Subdivision', validator: Validators.required),
        AppTextField(controller: textileAmount, label: 'Textile Amount', keyboardType: TextInputType.number, validator: Validators.amount),
        AppTextField(controller: employeeAmount, label: 'Employee Amount', keyboardType: TextInputType.number, validator: Validators.amount),
        AppTextField(controller: totalDailyCount, label: 'Total Daily Count', keyboardType: TextInputType.number, validator: Validators.integer),
        AppTextField(controller: totalWage, label: 'Total Wage', keyboardType: TextInputType.number, validator: Validators.amount),
        AppTextField(controller: givenWage, label: 'Given Wage', keyboardType: TextInputType.number, validator: Validators.amount),
        TextButton.icon(onPressed: _calculate, icon: const Icon(Icons.calculate), label: const Text('CALCULATE FROM RATE MASTER')),
        AppButton(label: editing == null ? 'SAVE ENTRY' : 'UPDATE ENTRY', onPressed: _save),
      ])),
      const SizedBox(height: 16),
      TextField(controller: search, decoration: const InputDecoration(labelText: 'Search', prefixIcon: Icon(Icons.search)), onChanged: (_) => _load()),
      ...entries.map((row) => Card(child: ListTile(
        title: Text('${row['employee_name']} • ${row['beam_name']}'),
        subtitle: Text('${row['date']} • ${row['beam_type']} • ${row['textile_name']}\nWage ₹${row['total_wage']} • Given ₹${row['given_wage']}'),
        isThreeLine: true,
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(onPressed: () => _edit(row), icon: const Icon(Icons.edit)), IconButton(onPressed: () => _delete(row['id'] as int), icon: const Icon(Icons.delete))]),
      ))),
    ]),
  );
}
