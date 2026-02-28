import 'package:flutter/material.dart';
import '../models/timer_item.dart';
import '../theme/app_theme.dart';

class TimerEditDialog extends StatefulWidget {
  final TimerItem? existingTimer;
  final Function(TimerItem) onSave;
  final String Function() generateId;

  const TimerEditDialog({
    super.key,
    this.existingTimer,
    required this.onSave,
    required this.generateId,
  });

  /// Show as a bottom sheet instead of a dialog to avoid truncation.
  static void show(
    BuildContext context, {
    TimerItem? existingTimer,
    required Function(TimerItem) onSave,
    required String Function() generateId,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TimerEditDialog(
        existingTimer: existingTimer,
        onSave: onSave,
        generateId: generateId,
      ),
    );
  }

  @override
  State<TimerEditDialog> createState() => _TimerEditDialogState();
}

class _TimerEditDialogState extends State<TimerEditDialog> {
  final _nameController = TextEditingController();
  int _hours = 0;
  int _minutes = 5;
  int _seconds = 0;
  int _selectedColorIndex = 0;

  final List<_PresetDuration> _presets = [
    _PresetDuration('30s', Duration(seconds: 30)),
    _PresetDuration('1m', Duration(minutes: 1)),
    _PresetDuration('2m', Duration(minutes: 2)),
    _PresetDuration('5m', Duration(minutes: 5)),
    _PresetDuration('10m', Duration(minutes: 10)),
    _PresetDuration('15m', Duration(minutes: 15)),
    _PresetDuration('30m', Duration(minutes: 30)),
    _PresetDuration('1h', Duration(hours: 1)),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingTimer != null) {
      final t = widget.existingTimer!;
      _nameController.text = t.name;
      _hours = t.duration.inHours;
      _minutes = t.duration.inMinutes.remainder(60);
      _seconds = t.duration.inSeconds.remainder(60);
      final colorIdx = AppTheme.timerColors.indexWhere(
        (c) => c.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0') ==
            t.colorHex.toUpperCase().padLeft(8, '0'),
      );
      if (colorIdx >= 0) _selectedColorIndex = colorIdx;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTimer != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Title
              Text(
                isEditing ? 'Edit Timer' : 'Add Timer',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Timer Name',
                  hintText: 'e.g., Setup Phase',
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 24),
              const Text(
                'Duration',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 10),
              // Quick presets
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _presets.map((p) {
                  return ActionChip(
                    label: Text(p.label),
                    labelStyle: const TextStyle(fontSize: 12),
                    backgroundColor: AppTheme.surfaceLight,
                    onPressed: () {
                      setState(() {
                        _hours = p.duration.inHours;
                        _minutes = p.duration.inMinutes.remainder(60);
                        _seconds = p.duration.inSeconds.remainder(60);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              // Manual duration picker — centered
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _DurationSpinner(
                      label: 'H',
                      value: _hours,
                      max: 23,
                      onChanged: (v) => setState(() => _hours = v),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ),
                    _DurationSpinner(
                      label: 'M',
                      value: _minutes,
                      max: 59,
                      onChanged: (v) => setState(() => _minutes = v),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ),
                    _DurationSpinner(
                      label: 'S',
                      value: _seconds,
                      max: 59,
                      onChanged: (v) => setState(() => _seconds = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Color',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(AppTheme.timerColors.length, (i) {
                  final sel = i == _selectedColorIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorIndex = i),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppTheme.timerColors[i],
                        shape: BoxShape.circle,
                        border: sel
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                      ),
                      child: sel
                          ? const Icon(Icons.check, size: 18, color: Colors.white)
                          : null,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textSecondary,
                        side: const BorderSide(color: AppTheme.textSecondary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(isEditing ? 'Update' : 'Add'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a timer name')),
      );
      return;
    }
    final duration =
        Duration(hours: _hours, minutes: _minutes, seconds: _seconds);
    if (duration.inSeconds == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Duration must be at least 1 second')),
      );
      return;
    }

    final colorHex = AppTheme.timerColors[_selectedColorIndex]
        .toARGB32()
        .toRadixString(16)
        .toUpperCase()
        .padLeft(8, '0');

    final timer = TimerItem(
      id: widget.existingTimer?.id ?? widget.generateId(),
      name: name,
      duration: duration,
      colorHex: colorHex,
    );
    widget.onSave(timer);
    Navigator.pop(context);
  }
}

class _DurationSpinner extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  const _DurationSpinner({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        const SizedBox(height: 2),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => onChanged(value < max ? value + 1 : 0),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.keyboard_arrow_up, size: 20),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  value.toString().padLeft(2, '0'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              InkWell(
                onTap: () => onChanged(value > 0 ? value - 1 : max),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.keyboard_arrow_down, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PresetDuration {
  final String label;
  final Duration duration;
  _PresetDuration(this.label, this.duration);
}
