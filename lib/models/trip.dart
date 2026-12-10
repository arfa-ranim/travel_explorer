class Trip {
  Trip({
    required this.countryCode,
    required this.countryName,
    required this.start,
    required this.end,
    this.notes = '',
  });

  final String countryCode;
  final String countryName;
  final DateTime start;
  final DateTime end;
  final String notes;

  // Object -> Map (to save it)
  Map<String, dynamic> toJson() => {
    'countryCode': countryCode,
    'countryName': countryName,
    'start': start.toIso8601String(),
    'end': end.toIso8601String(),
    'notes': notes,
  };

  // Map -> Object (to load it back)
  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
    countryCode: j['countryCode'] as String,
    countryName: j['countryName'] as String,
    start: DateTime.parse(j['start'] as String),
    end: DateTime.parse(j['end'] as String),
    notes: j['notes'] as String? ?? '',
  );
}

// Small helper: 2026-12-10 -> "10/12/2026"
String formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';