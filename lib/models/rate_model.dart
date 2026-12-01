class RateModel {
  final int? id;
  final String beamType;
  final int pageCountFrom;
  final int pageCountTo;
  final double textileRate;
  final double employeeRate;

  const RateModel({
    this.id,
    required this.beamType,
    required this.pageCountFrom,
    required this.pageCountTo,
    required this.textileRate,
    required this.employeeRate,
  });

  Map<String, dynamic> toMap() => {
        'beam_type': beamType,
        'page_count_from': pageCountFrom,
        'page_count_to': pageCountTo,
        'textile_rate': textileRate,
        'employee_rate': employeeRate,
      };

  factory RateModel.fromMap(Map<String, dynamic> map) => RateModel(
        id: map['id'] as int?,
        beamType: map['beam_type'] as String,
        pageCountFrom: map['page_count_from'] as int,
        pageCountTo: map['page_count_to'] as int,
        textileRate: (map['textile_rate'] as num).toDouble(),
        employeeRate: (map['employee_rate'] as num).toDouble(),
      );
}
