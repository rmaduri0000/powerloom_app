class Employee {
  final int? id;
  final String employeeNumber;
  final String name;
  final String mobile;
  final String aadhaar;

  const Employee({
    this.id,
    required this.employeeNumber,
    required this.name,
    required this.mobile,
    required this.aadhaar,
  });

  Map<String, dynamic> toMap() => {
        'employee_number': employeeNumber,
        'name': name,
        'mobile': mobile,
        'aadhaar': aadhaar,
      };

  factory Employee.fromMap(Map<String, dynamic> map) => Employee(
        id: map['id'] as int?,
        employeeNumber: map['employee_number'] as String,
        name: map['name'] as String,
        mobile: map['mobile'] as String,
        aadhaar: (map['aadhaar'] as String?) ?? '',
      );
}
