class Beam {
  final int? id;
  final String beamName;
  final String beamNumber;
  final int pageCount;
  final String fiscalYear;
  final double rate;
  final String beamType;
  final int textileCompanyId;

  const Beam({
    this.id,
    required this.beamName,
    required this.beamNumber,
    required this.pageCount,
    required this.fiscalYear,
    required this.rate,
    required this.beamType,
    required this.textileCompanyId,
  });

  Map<String, dynamic> toMap() => {
        'beam_name': beamName,
        'beam_number': beamNumber,
        'page_count': pageCount,
        'fiscal_year': fiscalYear,
        'rate': rate,
        'beam_type': beamType,
        'textile_company_id': textileCompanyId,
      };

  factory Beam.fromMap(Map<String, dynamic> map) => Beam(
        id: map['id'] as int?,
        beamName: map['beam_name'] as String,
        beamNumber: map['beam_number'] as String,
        pageCount: map['page_count'] as int,
        fiscalYear: map['fiscal_year'] as String,
        rate: (map['rate'] as num).toDouble(),
        beamType: map['beam_type'] as String,
        textileCompanyId: map['textile_company_id'] as int,
      );
}
