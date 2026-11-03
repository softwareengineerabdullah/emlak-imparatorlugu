import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/game_state.dart';

class SaveService {
  static const String _key = 'emlak_game_state_v1';

  Future<void> save(GameState state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(state.toJson());
      await prefs.setString(_key, json);
    } catch (e) {
      debugPrint('[SaveService] Save error: $e');
    }
  }

  Future<GameState> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_key);
      if (json == null) return GameState();
      return GameState.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('[SaveService] Load error: $e — starting fresh');
      return GameState();
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
