class Medicine {
  final String name;
  final int dosagePerDay;
  final int durationDays;
  final String timing;
  final DateTime startDate;

  Medicine({
    required this.name,
    required this.dosagePerDay,
    required this.durationDays,
    required this.timing,
    DateTime? startDate,
}) : startDate = startDate ?? DateTime.now();

  bool get isExpired {
    final endDate = startDate.add(Duration(days: durationDays));
    return DateTime.now().isAfter(endDate);
  }

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
      name: json['name'],
      dosagePerDay: json['dosagePerDay'],
      durationDays: json['durationDays'],
      timing: json['timing'],
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : DateTime.now()
  );
  Map<String, dynamic> toJson() => {
    'name': name,
    'dosagePerDay': dosagePerDay,
    'durationDays': durationDays,
    'timing': timing,
    'startDate': startDate.toIso8601String(),
  };
}