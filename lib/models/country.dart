class Country {
  const Country({
    required this.name,
    required this.code,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.population,
    required this.currency,
    required this.lat,
    required this.lng,
    required this.area,
  });

  final String name; // "Tunisia"
  final String code; // "TN"
  final String flagUrl; // link to the PNG flag
  final String capital; // "Tunis" or "N/A"
  final String region; // "Africa"
  final int population;
  final String currency; // "TND" or "" if none
  final double lat;
  final double lng;
  final double area; // km²

  factory Country.fromJson(Map<String, dynamic> json) {
    // Some countries miss some fields: "?? {}" and "?? []" stop a crash.
    final names = json['names'] as Map<String, dynamic>? ?? {};
    final codes = json['codes'] as Map<String, dynamic>? ?? {};
    final flag = json['flag'] as Map<String, dynamic>? ?? {};
    final coords = json['coordinates'] as Map<String, dynamic>? ?? {};
    final area = json['area'] as Map<String, dynamic>? ?? {};
    final capitals = json['capitals'] as List? ?? [];
    final currencies = json['currencies'] as List? ?? [];

    // capitals is a LIST of objects: [ { "name": "Tunis" } ]
    String capital = 'N/A';
    if (capitals.isNotEmpty) {
      capital = capitals.first['name'] as String? ?? 'N/A';
    }

    // currencies is a LIST of objects: [ { "code": "TND" } ]
    String currency = '';
    if (currencies.isNotEmpty) {
      currency = currencies.first['code'] as String? ?? '';
    }

    return Country(
      name: names['common'] as String? ?? 'Unknown',
      code: codes['alpha_2'] as String? ?? '',
      flagUrl: flag['url_png'] as String? ?? '',
      capital: capital,
      region: json['region'] as String? ?? 'Other',
      population: (json['population'] as num? ?? 0).toInt(),
      currency: currency,
      lat: (coords['lat'] as num? ?? 0).toDouble(),
      lng: (coords['lng'] as num? ?? 0).toDouble(),
      area: (area['kilometers'] as num? ?? 0).toDouble(),
    );
  }
}