class TextileCompany {
  final int? id;
  final String name;
  final String textileNumber;
  final String location;
  final String subdivision;
  final String owner;
  final String? createdAt;
  final String? updatedAt;

  const TextileCompany({
    this.id,
    required this.name,
    required this.textileNumber,
    required this.location,
    required this.subdivision,
    required this.owner,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'textile_number': textileNumber,
        'location': location,
        'subdivision': subdivision,
        'owner': owner,
      };

  factory TextileCompany.fromMap(Map<String, dynamic> map) => TextileCompany(
        id: map['id'] as int?,
        name: map['name'] as String,
        textileNumber: map['textile_number'] as String,
        location: map['location'] as String,
        subdivision: map['subdivision'] as String,
        owner: map['owner'] as String,
        createdAt: map['created_at'] as String?,
        updatedAt: map['updated_at'] as String?,
      );
}
