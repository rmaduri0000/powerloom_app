import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime from = DateTime.now().subtract(const Duration(days: 30));
  DateTime to = DateTime.now();
  String report = 'Daily';
  List<Map<String, dynamic>> rows = [];

  @override
  void initState() { super.initState(); _load(); }

  String get fromDate => DateFormat('yyyy-MM-dd').format(from);
  String get toDate => DateFormat('yyyy-MM-dd').format(to);

  Future<void> _load() async {
    final db = DatabaseHelper.instance;
    late List<Map<String, dynamic>> result;
    if (report == 'Employee') {
      result = await db.rawQuery('''
        SELECT e.name employee, SUM(d.total_daily_count) total_count,
          SUM(d.total_wage) total_wage, SUM(d.given_wage) given_wage,
          SUM(d.total_wage-d.given_wage) balance
        FROM daily_entries d JOIN employees e ON e.id=d.employee_id
        WHERE d.date BETWEEN ? AND ?
        GROUP BY e.id, e.name ORDER BY e.name
      ''', [fromDate, toDate]);
    } else if (report == 'Textile') {
      result = await db.rawQuery('''
        SELECT t.name textile, SUM(d.page_count) total_pages,
          SUM(d.textile_amount) total_amount
        FROM daily_entries d JOIN textile_companies t ON t.id=d.textile_company_id
        WHERE d.date BETWEEN ? AND ?
        GROUP BY t.id, t.name ORDER BY t.name
      ''', [fromDate, toDate]);
    } else if (report == 'Beam') {
      result = await db.rawQuery('''
        SELECT b.beam_name beam, d.beam_type beam_type,
          SUM(d.page_count) total_pages, SUM(d.textile_amount+d.employee_amount) total_amount
        FROM daily_entries d JOIN beams b ON b.id=d.beam_id
        WHERE d.date BETWEEN ? AND ?
        GROUP BY b.id, b.beam_name, d.beam_type ORDER BY b.beam_name
      ''', [fromDate, toDate]);
    } else {
      result = await db.rawQuery('''
        SELECT d.*, e.name employee_name, b.beam_name, t.name textile_name
        FROM daily_entries d
        JOIN employees e ON e.id=d.employee_id
        JOIN beams b ON b.id=d.beam_id
        JOIN textile_companies t ON t.id=d.textile_company_id
        WHERE d.date BETWEEN ? AND ? ORDER BY d.date DESC
      ''', [fromDate, toDate]);
    }
    if (!mounted) return;
    setState(() => rows = result);
  }

  Future<void> _pick(bool isFrom) async {
    final picked = await showDatePicker(context: context, initialDate: isFrom ? from : to, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (picked != null) setState(() { if (isFrom) from = picked; else to = picked; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('REPORTS')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      DropdownButtonFormField<String>(value: report, decoration: const InputDecoration(labelText: 'Report'), items: const ['Daily','Employee','Textile','Beam'].map((x) => DropdownMenuItem(value: x, child: Text('$x Report'))).toList(), onChanged: (x) { setState(() => report = x!); _load(); }),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () async { await _pick(true); await _load(); }, child: Text('From ${DateFormat('dd/MM/yyyy').format(from)}'))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton(onPressed: () async { await _pick(false); await _load(); }, child: Text('To ${DateFormat('dd/MM/yyyy').format(to)}'))),
      ]),
      const SizedBox(height: 12),
      ...rows.map((row) => Card(child: ListTile(
        title: Text(_title(row)),
        subtitle: Text(_subtitle(row)),
        isThreeLine: report == 'Daily',
      ))),
    ]),
  );

  String _title(Map<String, dynamic> row) {
    if (report == 'Employee') return row['employee'] as String;
    if (report == 'Textile') return row['textile'] as String;
    if (report == 'Beam') return row['beam'] as String;
    return '${row['employee_name']} • ${row['beam_name']}';
  }

  String _subtitle(Map<String, dynamic> row) {
    if (report == 'Employee') return 'Count ${row['total_count']} • Total ₹${(row['total_wage'] as num).toStringAsFixed(2)} • Given ₹${(row['given_wage'] as num).toStringAsFixed(2)} • Balance ₹${(row['balance'] as num).toStringAsFixed(2)}';
    if (report == 'Textile') return 'Pages ${row['total_pages']} • Amount ₹${(row['total_amount'] as num).toStringAsFixed(2)}';
    if (report == 'Beam') return '${row['beam_type']} • Pages ${row['total_pages']} • Amount ₹${(row['total_amount'] as num).toStringAsFixed(2)}';
    return '${row['date']} • ${row['beam_type']} • ${row['textile_name']}\nTextile ₹${(row['textile_amount'] as num).toStringAsFixed(2)} • Employee ₹${(row['employee_amount'] as num).toStringAsFixed(2)} • Wage ₹${(row['total_wage'] as num).toStringAsFixed(2)} • Given ₹${(row['given_wage'] as num).toStringAsFixed(2)}';
  }
}
