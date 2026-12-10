import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

class TripsProvider extends ChangeNotifier {
  static const _key = 'trips';
  List<Trip> _trips = [];

  List<Trip> get all => _trips;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      _trips = (jsonDecode(raw) as List)
          .map((e) => Trip.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    notifyListeners();
  }

  Future<void> add(Trip trip) async {
    _trips.add(trip);
    notifyListeners();
    await _save();
  }

  Future<void> remove(Trip trip) async {
    _trips.remove(trip);
    notifyListeners();
    await _save();
  }

  // List<Trip> -> List<Map> -> one JSON text -> notebook
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_trips.map((t) => t.toJson()).toList()),
    );
  }
}