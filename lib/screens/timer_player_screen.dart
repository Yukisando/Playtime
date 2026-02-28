import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timer_item.dart';
import '../providers/playlist_provider.dart';
import '../services/native_sound_service.dart';
import '../theme/app_theme.dart';

class TimerPlayerScreen extends StatefulWidget {
  final String playlistId;

  const TimerPlayerScreen({super.key, required this.playlistId});

  @override
  State<TimerPlayerScreen> createState() => _TimerPlayerScreenState();
}

class _TimerPlayerScreenState extends State<TimerPlayerScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  bool _isFinished = false;
  Timer? _timer;
  late AnimationController _pulseController;
  final NativeSoundService _soundService = NativeSoundService();

  List<TimerItem> _timers = [];
  String _playlistName = '';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _loadPlaylist();
  }

  void _loadPlaylist() {
    final provider = context.read<PlaylistProvider>();
    final playlist = provider.getPlaylist(widget.playlistId);
    if (playlist != null) {
      _timers = playlist.timers;
      _playlistName = playlist.name;
      if (_timers.isNotEmpty) {
        _remainingSeconds = _timers[0].duration.inSeconds;
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _soundService.stopAlarm();
    super.dispose();
  }

  void _startTimer() {
    setState(() => _isRunning = true);
    _pulseController.repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          // Flash warning in last 5 seconds
        } else {
          _onTimerComplete();
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    _pulseController.stop();
    setState(() => _isRunning = false);
  }

  void _onTimerComplete() {
    _timer?.cancel();
    _playBeep();

    if (_currentIndex < _timers.length - 1) {
      setState(() {
        _currentIndex++;
        _remainingSeconds = _timers[_currentIndex].duration.inSeconds;
        _isRunning = false;
      });
      _pulseController.stop();
      _pulseController.reset();
      // Auto-continue after a brief pause
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted && !_isRunning && !_isFinished) {
          _startTimer();
        }
      });
    } else {
      // All timers complete
      _pulseController.stop();
      setState(() {
        _isRunning = false;
        _isFinished = true;
      });
    }
  }

  Future<void> _playBeep() async {
    await _soundService.playAlarm();
  }

  void _resetAll() {
    _timer?.cancel();
    _pulseController.stop();
    _pulseController.reset();
    setState(() {
      _currentIndex = 0;
      _remainingSeconds =
          _timers.isNotEmpty ? _timers[0].duration.inSeconds : 0;
      _isRunning = false;
      _isFinished = false;
    });
  }

  void _skipToTimer(int index) {
    if (index < 0 || index >= _timers.length) return;
    _timer?.cancel();
    _pulseController.stop();
    _pulseController.reset();
    setState(() {
      _currentIndex = index;
      _remainingSeconds = _timers[index].duration.inSeconds;
      _isRunning = false;
      _isFinished = false;
    });
  }

  String _formatTime(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_timers.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Player')),
        body: const Center(child: Text('No timers to play')),
      );
    }

    final currentTimer = _timers[_currentIndex];
    final timerColor = Color(int.parse(currentTimer.colorHex, radix: 16));
    final totalSeconds = currentTimer.duration.inSeconds;
    final progress =
        totalSeconds > 0 ? (totalSeconds - _remainingSeconds) / totalSeconds : 0.0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(_playlistName),
        actions: [
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Reset All',
            onPressed: _resetAll,
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar showing which timer we're on
          _buildPlaylistProgress(timerColor),
          Expanded(
            child: _isFinished ? _buildFinished() : _buildPlayer(currentTimer, timerColor, progress),
          ),
          // Timer list at the bottom
          _buildTimerList(timerColor),
        ],
      ),
    );
  }

  Widget _buildPlaylistProgress(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: List.generate(_timers.length, (i) {
          final isActive = i == _currentIndex;
          final isDone = i < _currentIndex;
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isDone
                    ? color
                    : isActive
                        ? color.withValues(alpha: 0.7)
                        : AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPlayer(TimerItem timer, Color timerColor, double progress) {
    final isWarning = _remainingSeconds <= 5 && _isRunning;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${_currentIndex + 1} of ${_timers.length}',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            timer.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: timerColor,
            ),
          ),
          const SizedBox(height: 32),
          // Circular progress with time
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 240,
                  height: 240,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    backgroundColor: AppTheme.surfaceLight,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isWarning ? AppTheme.warning : timerColor,
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = _isRunning
                        ? 1.0 + (_pulseController.value * 0.03)
                        : 1.0;
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Text(
                    _formatTime(_remainingSeconds),
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      color: isWarning ? AppTheme.warning : AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Previous
              IconButton(
                icon: const Icon(Icons.skip_previous, size: 36),
                color: _currentIndex > 0
                    ? AppTheme.textPrimary
                    : AppTheme.textSecondary.withValues(alpha: 0.3),
                onPressed: _currentIndex > 0
                    ? () => _skipToTimer(_currentIndex - 1)
                    : null,
              ),
              const SizedBox(width: 16),
              // Play/Pause
              GestureDetector(
                onTap: _isRunning ? _pauseTimer : _startTimer,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: timerColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: timerColor.withValues(alpha: 0.4),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRunning ? Icons.pause : Icons.play_arrow,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Next
              IconButton(
                icon: const Icon(Icons.skip_next, size: 36),
                color: _currentIndex < _timers.length - 1
                    ? AppTheme.textPrimary
                    : AppTheme.textSecondary.withValues(alpha: 0.3),
                onPressed: _currentIndex < _timers.length - 1
                    ? () => _skipToTimer(_currentIndex + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinished() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, size: 80, color: AppTheme.success),
          const SizedBox(height: 16),
          const Text(
            'All Done!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.success,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'All timers have completed',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _resetAll,
            icon: const Icon(Icons.replay),
            label: const Text('Start Over'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to Playlist'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerList(Color activeColor) {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        border:
            Border(top: BorderSide(color: AppTheme.surfaceLight, width: 1)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        itemCount: _timers.length,
        itemBuilder: (context, index) {
          final t = _timers[index];
          final isActive = index == _currentIndex;
          final isDone = index < _currentIndex || _isFinished;
          final color = Color(int.parse(t.colorHex, radix: 16));
          return GestureDetector(
            onTap: () => _skipToTimer(index),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isActive
                    ? color.withValues(alpha: 0.2)
                    : AppTheme.surfaceLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: isActive
                    ? Border.all(color: color, width: 2)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isDone)
                        const Icon(Icons.check_circle,
                            size: 14, color: AppTheme.success)
                      else
                        Icon(Icons.circle,
                            size: 10,
                            color: isActive ? color : AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        t.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isActive ? FontWeight.bold : FontWeight.normal,
                          color: isActive ? color : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.formattedDuration,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


