import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timer_item.dart';
import '../models/timer_playlist.dart';
import '../providers/playlist_provider.dart';
import '../theme/app_theme.dart';
import 'timer_edit_dialog.dart';
import 'timer_player_screen.dart';

class PlaylistDetailScreen extends StatelessWidget {
  final String playlistId;

  const PlaylistDetailScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaylistProvider>(
      builder: (context, provider, _) {
        final playlist = provider.getPlaylist(playlistId);
        if (playlist == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Not Found')),
            body: const Center(child: Text('Playlist not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(playlist.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Edit Playlist Info',
                onPressed: () => _editPlaylistInfo(context, playlist, provider),
              ),
            ],
          ),
          body: playlist.timers.isEmpty
              ? _buildEmpty(context)
              : _buildTimerList(context, playlist, provider),
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (playlist.timers.isNotEmpty)
                FloatingActionButton.extended(
                  heroTag: 'play',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            TimerPlayerScreen(playlistId: playlistId),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start'),
                  backgroundColor: AppTheme.success,
                ),
              if (playlist.timers.isNotEmpty) const SizedBox(height: 12),
              FloatingActionButton(
                heroTag: 'add',
                onPressed: () => _showAddTimer(context, provider),
                child: const Icon(Icons.add),
              ),
            ],
          ),
          bottomNavigationBar: playlist.timers.isNotEmpty
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceDark,
                    border: Border(
                        top: BorderSide(
                            color: AppTheme.surfaceLight, width: 1)),
                  ),
                  child: SafeArea(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${playlist.timers.length} timer${playlist.timers.length == 1 ? '' : 's'}',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                        Text(
                          'Total: ${playlist.formattedTotalDuration}',
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.playlist_add,
              size: 64, color: AppTheme.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          const Text(
            'No timers yet',
            style: TextStyle(fontSize: 18, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap + to add your first timer',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerList(
    BuildContext context,
    TimerPlaylist playlist,
    PlaylistProvider provider,
  ) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      itemCount: playlist.timers.length,
      onReorder: (oldIdx, newIdx) {
        provider.reorderTimers(playlistId, oldIdx, newIdx);
      },
      itemBuilder: (context, index) {
        final timer = playlist.timers[index];
        final color = Color(int.parse(timer.colorHex, radix: 16));
        return Card(
          key: ValueKey(timer.id),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            title: Text(
              timer.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              timer.formattedDuration,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () =>
                      _showEditTimer(context, provider, timer),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: AppTheme.danger),
                  onPressed: () =>
                      provider.removeTimer(playlistId, timer.id),
                ),
                const Icon(Icons.drag_handle, color: AppTheme.textSecondary),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddTimer(BuildContext context, PlaylistProvider provider) {
    TimerEditDialog.show(
      context,
      onSave: (timer) {
        provider.addTimer(playlistId, timer);
      },
      generateId: provider.generateId,
    );
  }

  void _showEditTimer(
      BuildContext context, PlaylistProvider provider, TimerItem timer) {
    TimerEditDialog.show(
      context,
      existingTimer: timer,
      onSave: (updated) {
          provider.updateTimer(playlistId, updated);
        },
        generateId: provider.generateId,
      );
  }

  void _editPlaylistInfo(
    BuildContext context,
    TimerPlaylist playlist,
    PlaylistProvider provider,
  ) {
    final nameCtrl = TextEditingController(text: playlist.name);
    final descCtrl = TextEditingController(text: playlist.description);
    String selectedIcon = playlist.iconName;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Playlist'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Playlist Name'),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Description'),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 16),
                const Text('Icon',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppTheme.playlistIcons.entries.map((entry) {
                    final sel = selectedIcon == entry.key;
                    return GestureDetector(
                      onTap: () =>
                          setDialogState(() => selectedIcon = entry.key),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppTheme.primaryColor.withValues(alpha: 0.3)
                              : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(10),
                          border: sel
                              ? Border.all(
                                  color: AppTheme.primaryColor, width: 2)
                              : null,
                        ),
                        child: Icon(entry.value,
                            color: sel
                                ? AppTheme.primaryColor
                                : AppTheme.textSecondary,
                            size: 24),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isNotEmpty) {
                  provider.updatePlaylist(playlist.copyWith(
                    name: name,
                    description: descCtrl.text.trim(),
                    iconName: selectedIcon,
                  ));
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
