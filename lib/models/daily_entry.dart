class DailyEntry {
  final int? id;
  final String date;
  final int employeeId;
  final int beamId;
  final int pageCount;
  final String beamType;
  final int textileCompanyId;
  final String subdivision;
  final double textileAmount;
  final double employeeAmount;
  final int totalDailyCount;
  final double totalWage;
  final double givenWage;

  const DailyEntry({
    this.id,
    required this.date,
    required this.employeeId,
    required this.beamId,
    required this.pageCount,
    required this.beamType,
    required this.textileCompanyId,
    required this.subdivision,
    required this.textileAmount,
    required this.employeeAmount,
    required this.totalDailyCount,
    required this.totalWage,
    required this.givenWage,
  });

  Map<String, dynamic> toMap() => {
        'date': date,
        'employee_id': employeeId,
        'beam_id': beamId,
        'page_count': pageCount,
        'beam_type': beamType,
        'textile_company_id': textileCompanyId,
        'subdivision': subdivision,
        'textile_amount': textileAmount,
        'employee_amount': employeeAmount,
        'total_daily_count': totalDailyCount,
        'total_wage': totalWage,
        'given_wage': givenWage,
      };

  factory DailyEntry.fromMap(Map<String, dynamic> map) => DailyEntry(
        id: map['id'] as int?,
        date: map['date'] as String,
        employeeId: map['employee_id'] as int,
        beamId: map['beam_id'] as int,
        pageCount: map['page_count'] as int,
        beamType: map['beam_type'] as String,
        textileCompanyId: map['textile_company_id'] as int,
        subdivision: map['subdivision'] as String,
        textileAmount: (map['textile_amount'] as num).toDouble(),
        employeeAmount: (map['employee_amount'] as num).toDouble(),
        totalDailyCount: map['total_daily_count'] as int,
        totalWage: (map['total_wage'] as num).toDouble(),
        givenWage: (map['given_wage'] as num).toDouble(),
      );
}
