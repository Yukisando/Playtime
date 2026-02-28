import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/timer_playlist.dart';

class StorageService {
  static const _key = 'playlists';

  Future<List<TimerPlaylist>> loadPlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) return [];
    final List<dynamic> decoded = jsonDecode(jsonStr);
    return decoded
        .map((e) => TimerPlaylist.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePlaylists(List<TimerPlaylist> playlists) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(playlists.map((p) => p.toJson()).toList());
    await prefs.setString(_key, jsonStr);
  }
}
