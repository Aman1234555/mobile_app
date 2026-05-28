class Medicine {
  String id;
  String name;
  String dosage;
  String time;
  String notes;
  String category;
  String status;

  Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.time,
    required this.notes,
    required this.category,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dosage': dosage,
      'time': time,
      'notes': notes,
      'category': category,
      'status': status,
    };
  }

  factory Medicine.fromMap(String id, Map<String, dynamic> map) {
    return Medicine(
      id: id,
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      time: map['time'] ?? '',
      notes: map['notes'] ?? '',
      category: map['category'] ?? 'Tablet',
      status: map['status'] ?? 'Upcoming',
    );
  }
}
