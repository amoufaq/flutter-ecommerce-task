import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/cart_line.dart';

const _cartStorageKey = 'e_commerce_cart_lines_v1';

class CartLocalDataSource {
  CartLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  List<CartLine> loadLines() {
    final raw = _prefs.getString(_cartStorageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CartLine.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  void saveLines(List<CartLine> lines) {
    final encoded =
        jsonEncode(lines.map((e) => e.toJson()).toList(growable: false));
    _prefs.setString(_cartStorageKey, encoded);
  }

  void clearStorage() {
    _prefs.remove(_cartStorageKey);
  }
}
