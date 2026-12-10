import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorites';
  final Set<String> _codes = {}; // country codes, no duplicates

  List<String> get all => _codes.toList();
  int get count => _codes.length;

  bool isFavorite(String code) => _codes.contains(code);

  // Called once at startup (from main.dart).
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _codes.addAll(prefs.getStringList(_key) ?? []);
    notifyListeners();
  }

  Future<void> toggle(String code) async {
    if (_codes.contains(code)) {
      _codes.remove(code);
    } else {
      _codes.add(code);
    }
    notifyListeners(); // UI first: the heart reacts instantly
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _codes.toList()); // then save to disk
  }
}