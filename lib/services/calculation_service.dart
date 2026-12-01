import '../database/database_helper.dart';

class CalculationService {
  // TODO:
  // Confirm exact business calculation formula with business owner.
  // This implementation uses matching rate-master rows; user-entered
  // textile_amount and employee_amount remain valid manual overrides.

  Future<({double textileAmount, double employeeAmount})> calculate({
    required String beamType,
    required int pageCount,
  }) async {
    final rows = await DatabaseHelper.instance.query(
      'rate_master',
      where: 'beam_type = ? AND page_count_from <= ? AND page_count_to >= ?',
      whereArgs: [beamType, pageCount, pageCount],
    );
    if (rows.isEmpty) {
      return (textileAmount: 0.0, employeeAmount: 0.0);
    }
    final row = rows.first;
    return (
      textileAmount: (row['textile_rate'] as num).toDouble(),
      employeeAmount: (row['employee_rate'] as num).toDouble(),
    );
  }
}
