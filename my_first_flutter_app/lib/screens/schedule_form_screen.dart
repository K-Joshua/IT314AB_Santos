import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule.dart';
import '../models/subject.dart';
import '../viewmodels/schedule_viewmodel.dart';

class ScheduleFormScreen extends StatefulWidget {
  final Subject subject;
  final Schedule? schedule; // null = add mode

  const ScheduleFormScreen({
    super.key,
    required this.subject,
    this.schedule,
  });

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();

  static const _days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  late String _day;
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 9, minute: 0);

  late final TextEditingController _roomCtrl;
  late final TextEditingController _capCtrl;

  bool _isSaving = false;

  bool get _isEdit => widget.schedule != null;

  @override
  void initState() {
    super.initState();
    final s = widget.schedule;

    _day = s?.dayOfWeek ?? 'Monday';
    _start = s != null ? _parseTime(s.startTime) : const TimeOfDay(hour: 8, minute: 0);
    _end = s != null ? _parseTime(s.endTime) : const TimeOfDay(hour: 9, minute: 0);
    _roomCtrl = TextEditingController(text: s?.room ?? '');
    _capCtrl = TextEditingController(text: s?.slotCapacity.toString() ?? '30');
  }

  @override
  void dispose() {
    _roomCtrl.dispose();
    _capCtrl.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String raw) {
    // raw is "HH:mm:ss" or "HH:mm"
    final parts = raw.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Business rule: end must be after start
    final startMinutes = _start.hour * 60 + _start.minute;
    final endMinutes = _end.hour * 60 + _end.minute;
    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time.')),
      );
      return;
    }

    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final schedule = Schedule(
        scheduleId: widget.schedule?.scheduleId,
        subjectId: widget.subject.subjectId!,
        dayOfWeek: _day,
        startTime: _formatTime(_start),
        endTime: _formatTime(_end),
        room: _roomCtrl.text.trim(),
        slotCapacity: int.parse(_capCtrl.text.trim()),
      );

      final vm = context.read<ScheduleViewModel>();
      final ok = _isEdit ? await vm.update(schedule) : await vm.create(schedule);

      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Save failed.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Schedule' : 'Add Schedule')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Subject: ${widget.subject.subjectCode} — ${widget.subject.subjectName}'),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _day,
                decoration: const InputDecoration(
                  labelText: 'Day of Week',
                  border: OutlineInputBorder(),
                ),
                items: _days.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (v) => setState(() => _day = v!),
              ),
              const SizedBox(height: 12),

              ListTile(
                title: const Text('Start Time'),
                trailing: Text(_formatTime(_start)),
                onTap: () => _pickTime(isStart: true),
              ),
              ListTile(
                title: const Text('End Time'),
                trailing: Text(_formatTime(_end)),
                onTap: () => _pickTime(isStart: false),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _roomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Room',
                  hintText: 'e.g. IT-301',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _capCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Slot Capacity',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required.';
                  final n = int.tryParse(v.trim());
                  if (n == null || n <= 0) return 'Must be greater than 0.';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_isEdit ? 'Save Changes' : 'Add Schedule'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}