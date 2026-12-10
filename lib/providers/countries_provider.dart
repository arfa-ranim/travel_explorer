import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';

enum Status { loading, error, done }

enum SortBy { name, population }

class CountriesProvider extends ChangeNotifier {
  final _service = CountryService();

  // --- API state ---
  Status status = Status.loading;
  List<Country> countries = [];
  String? error;
  bool canRetry = true;

  // --- search / filter / sort state ---
  String query = '';
  String region = 'All';
  SortBy sortBy = SortBy.name;

  Future<void> load() async {
    status = Status.loading;
    notifyListeners(); // 1st notify: show the spinner
    try {
      countries = await _service.fetchAll();
      status = Status.done;
    } on ApiException catch (e) {
      error = e.message;
      canRetry = e.canRetry;
      status = Status.error;
    } catch (e) {
      debugPrint('Unexpected error: $e');
      error = 'Something went wrong';
      canRetry = true;
      status = Status.error;
    }
    notifyListeners(); // 2nd notify: show data or error
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setRegion(String value) {
    region = value;
    notifyListeners();
  }

  void setSort(SortBy value) {
    sortBy = value;
    notifyListeners();
  }

  // The list the grid shows: search + region + sort.
  List<Country> get visible {
    var list = countries
        .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    if (region != 'All') {
      list = list.where((c) => c.region == region).toList();
    }

    if (sortBy == SortBy.name) {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else {
      list.sort((a, b) => b.population.compareTo(a.population)); // biggest first
    }
    return list;
  }

  // "All" + every region found in the data, without duplicates.
  List<String> get regions {
    final set = countries.map((c) => c.region).toSet().toList()..sort();
    return ['All', ...set];
  }

  // Find one country from its code (used later by My Trips).
  Country? byCode(String code) {
    for (final c in countries) {
      if (c.code == code) return c;
    }
    return null;
  }
}