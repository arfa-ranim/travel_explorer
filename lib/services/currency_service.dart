import 'dart:convert';

import 'package:http/http.dart' as http;

class CurrencyService {
  // GET /v1/currencies -> { "EUR": "Euro", "USD": "US Dollar", ... }
  Future<Map<String, dynamic>> fetchSupported() async {
    final url = Uri.https('api.frankfurter.dev', '/v1/currencies');
    final res = await http.get(url).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // GET /v1/latest?from=EUR&to=JPY -> { "rates": { "JPY": 162.5 } }
  Future<double> fetchRate(String from, String to) async {
    if (from == to) return 1.0; // EUR -> EUR, no need to ask
    final url = Uri.https('api.frankfurter.dev', '/v1/latest', {
      'from': from,
      'to': to,
    });
    final res = await http.get(url).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}');
    }
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return (json['rates'][to] as num).toDouble();
  }
}