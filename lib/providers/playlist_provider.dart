import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/timer_item.dart';
import '../models/timer_playlist.dart';
import '../services/storage_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final Uuid _uuid = const Uuid();
  List<TimerPlaylist> _playlists = [];
  bool _isLoaded = false;

  List<TimerPlaylist> get playlists => _playlists;
  bool get isLoaded => _isLoaded;

  Future<void> loadPlaylists() async {
    _playlists = await _storage.loadPlaylists();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    await _storage.savePlaylists(_playlists);
    notifyListeners();
  }

  // -- Playlist CRUD --

  Future<TimerPlaylist> addPlaylist({
    required String name,
    String description = '',
    String iconName = 'timer',
  }) async {
    final playlist = TimerPlaylist(
      id: _uuid.v4(),
      name: name,
      description: description,
      iconName: iconName,
    );
    _playlists.add(playlist);
    await _save();
    return playlist;
  }

  Future<void> updatePlaylist(TimerPlaylist updated) async {
    final idx = _playlists.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _playlists[idx] = updated;
      await _save();
    }
  }

  Future<void> deletePlaylist(String id) async {
    _playlists.removeWhere((p) => p.id == id);
    await _save();
  }

  Future<void> duplicatePlaylist(String id) async {
    final original = _playlists.firstWhere((p) => p.id == id);
    final copy = original.copyWith(
      id: _uuid.v4(),
      name: '${original.name} (Copy)',
      timers: original.timers
          .map((t) => t.copyWith(id: _uuid.v4()))
          .toList(),
    );
    _playlists.add(copy);
    await _save();
  }

  // -- Timer CRUD within a playlist --

  TimerPlaylist? getPlaylist(String id) {
    try {
      return _playlists.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addTimer(String playlistId, TimerItem timer) async {
    final playlist = getPlaylist(playlistId);
    if (playlist != null) {
      playlist.timers.add(timer);
      await _save();
    }
  }

  Future<void> updateTimer(String playlistId, TimerItem updated) async {
    final playlist = getPlaylist(playlistId);
    if (playlist != null) {
      final idx = playlist.timers.indexWhere((t) => t.id == updated.id);
      if (idx != -1) {
        playlist.timers[idx] = updated;
        await _save();
      }
    }
  }

  Future<void> removeTimer(String playlistId, String timerId) async {
    final playlist = getPlaylist(playlistId);
    if (playlist != null) {
      playlist.timers.removeWhere((t) => t.id == timerId);
      await _save();
    }
  }

  Future<void> reorderTimers(
      String playlistId, int oldIndex, int newIndex) async {
    final playlist = getPlaylist(playlistId);
    if (playlist != null) {
      if (newIndex > oldIndex) newIndex--;
      final item = playlist.timers.removeAt(oldIndex);
      playlist.timers.insert(newIndex, item);
      await _save();
    }
  }

  String generateId() => _uuid.v4();
}
