import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';
import 'api_exception.dart';

// The key arrives at run time from env.json (never written in the code).
const apiKey = String.fromEnvironment('RC_API_KEY');

const _fields = 'names.common,codes.alpha_2,flag.url_png,capitals,region,'
    'population,currencies,coordinates,area.kilometers';

class CountryService {
  Future<List<Country>> fetchAll() async {
    // No key? Don't even call the API (a 401 counts as a failed request).
    if (apiKey.isEmpty) {
      throw ApiException(
        'Missing API key. Run with --dart-define-from-file=env.json',
        canRetry: false,
      );
    }

    final countries = <Country>[];
    var offset = 0;
    var more = true;

    while (more && offset < 300) { // safety cap: max 3 requests
      final url = Uri.https('api.restcountries.com', '/countries/v5', {
        'limit': '100',
        'offset': '$offset',
        'response_fields': _fields,
      });

      final res = await _get(url);
      _check(res);

      final data = (jsonDecode(res.body) as Map<String, dynamic>)['data'];
      final objects = data['objects'] as List;
      countries.addAll(
        objects.map((j) => Country.fromJson(j as Map<String, dynamic>)),
      );

      more = data['meta']['more'] as bool? ?? false;
      offset += 100;
    }

    if (countries.isEmpty) {
      throw ApiException('No countries found');
    }
    return countries;
  }

  // Sends the request and turns network problems into ApiException.
  Future<http.Response> _get(Uri url) async {
    try {
      return await http
          .get(url, headers: {'Authorization': 'Bearer $apiKey'})
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw ApiException('The server is too slow, try again');
    } on http.ClientException {
      throw ApiException('No internet connection');
    }
  }

  // Status code -> error message
  void _check(http.Response res) {
    switch (res.statusCode) {
      case 200:
        return;
      case 401:
        throw ApiException('API key problem: check your setup',
            canRetry: false);
      case 429:
        throw ApiException('Monthly limit reached, try later',
            canRetry: false);
      case >= 500:
        throw ApiException('Server error, try again later');
      default:
        throw ApiException('Request error ${res.statusCode}',
            canRetry: false);
    }
  }
}