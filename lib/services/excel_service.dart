import 'dart:typed_data';

import 'package:excel/excel.dart';

import '../database/database_helper.dart';

class ExcelService {
  final db = DatabaseHelper.instance;

  Future<Uint8List> exportWorkbook() async {
    final excel = Excel.createExcel();
    await _addSheet(excel, 'Textile Companies', 'textile_companies', [
      'id','name','textile_number','location','subdivision','owner','created_at','updated_at'
    ]);
    await _addSheet(excel, 'Beams', 'beams', [
      'id','beam_name','beam_number','page_count','fiscal_year','rate','beam_type','textile_company_id','created_at','updated_at'
    ]);
    await _addSheet(excel, 'Employees', 'employees', [
      'id','employee_number','name','mobile','aadhaar','created_at','updated_at'
    ]);
    await _addSheet(excel, 'Daily Entries', 'daily_entries', [
      'id','date','employee_id','beam_id','page_count','beam_type','textile_company_id','subdivision','textile_amount','employee_amount','total_daily_count','total_wage','given_wage','created_at','updated_at'
    ]);
    await _addSheet(excel, 'Rate Master', 'rate_master', [
      'id','beam_type','page_count_from','page_count_to','textile_rate','employee_rate','created_at','updated_at'
    ]);
    final defaultSheet = excel.sheets.keys.first;
    excel.setDefaultSheet(defaultSheet);
    return Uint8List.fromList(excel.save()!);
  }

  Future<void> _addSheet(Excel excel, String sheetName, String table, List<String> headers) async {
    final sheet = excel[sheetName];
    sheet.appendRow(headers.map((x) => TextCellValue(x)).toList());
    final rows = await db.query(table);
    for (final row in rows) {
      sheet.appendRow(headers.map((header) {
        final value = row[header];
        if (value == null) return TextCellValue('');
        if (value is num) return DoubleCellValue(value.toDouble());
        return TextCellValue(value.toString());
      }).toList());
    }
  }

  Future<void> validateAndRestore(Uint8List bytes) async {
    final excel = Excel.decodeBytes(bytes);
    final required = ['Textile Companies','Beams','Employees','Daily Entries','Rate Master'];
    for (final name in required) {
      if (!excel.tables.containsKey(name)) throw Exception('Missing required sheet: $name');
      final table = excel.tables[name]!;
      if (table.rows.isEmpty) throw Exception('Sheet is empty: $name');
    }

    final textHeaders = excel.tables['Textile Companies']!.rows.first
        .map((cell) => _cellText(cell))
        .toList();
    if (!textHeaders.contains('textile_number') || !textHeaders.contains('name')) {
      throw Exception('Invalid Textile Companies sheet structure');
    }

    await db.clearAndInsert('daily_entries', []);
    await db.clearAndInsert('beams', []);
    await db.clearAndInsert('textile_companies', []);
    await db.clearAndInsert('employees', []);
    await db.clearAndInsert('rate_master', []);

    await _restoreSheet(excel, 'Textile Companies', 'textile_companies');
    await _restoreSheet(excel, 'Employees', 'employees');
    await _restoreSheet(excel, 'Beams', 'beams');
    await _restoreSheet(excel, 'Daily Entries', 'daily_entries');
    await _restoreSheet(excel, 'Rate Master', 'rate_master');
  }

  Future<void> _restoreSheet(
    Excel excel,
    String sheetName,
    String tableName,
  ) async {
    final table = excel.tables[sheetName]!;
    if (table.rows.isEmpty) return;
    final headers = table.rows.first
        .map((cell) => _cellText(cell))
        .toList();
    final rows = <Map<String, dynamic>>[];
    for (final row in table.rows.skip(1)) {
      if (row.isEmpty || row.every((cell) => _cellText(cell).isEmpty)) continue;
      final values = <String, dynamic>{};
      for (var index = 0; index < headers.length; index++) {
        final header = headers[index];
        if (header.isEmpty) continue;
        values[header] = _cellValue(row[index], header);
      }
      rows.add(values);
    }
    await db.clearAndInsert(tableName, rows);
  }

  String _cellText(dynamic cell) {
    if (cell == null) return '';
    final value = cell is Data ? cell.value : cell;
    return value?.toString() ?? '';
  }

  dynamic _cellValue(dynamic cell, String header) {
    final text = _cellText(cell);
    if (text.isEmpty) return null;
    if (header.endsWith('_id') ||
        header == 'page_count' ||
        header == 'total_daily_count' ||
        header == 'page_count_from' ||
        header == 'page_count_to') {
      return int.tryParse(text);
    }
    if (header == 'rate' ||
        header == 'textile_rate' ||
        header == 'employee_rate' ||
        header == 'textile_amount' ||
        header == 'employee_amount' ||
        header == 'total_wage' ||
        header == 'given_wage') {
      return double.tryParse(text);
    }
    return text;
  }
}
