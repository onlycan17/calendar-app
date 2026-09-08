import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:living_calendar/src/features/calendar_sync/application/calendar_sync_controller.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import '../widgets/interactive_spring_tap.dart';

class AmbientCreateEventSheet extends ConsumerStatefulWidget {
  const AmbientCreateEventSheet({
    super.key,
    this.initialDate,
    this.initialEvent,
  });

  final DateTime? initialDate;

  /// When set, the sheet edits this existing event instead of creating one.
  final CalendarEventSnapshot? initialEvent;

  @override
  ConsumerState<AmbientCreateEventSheet> createState() =>
      _AmbientCreateEventSheetState();
}

class _AmbientCreateEventSheetState
    extends ConsumerState<AmbientCreateEventSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  late DateTime _start;
  late DateTime _end;

  @override
  void initState() {
    super.initState();
    final CalendarEventSnapshot? event = widget.initialEvent;
    if (event != null) {
      _titleController.text = event.title;
      _start = event.startsAt;
      _end = event.endsAt;
      return;
    }
    final DateTime base = widget.initialDate ?? DateTime.now();
    _start = DateTime(base.year, base.month, base.day, base.hour + 1);
    _end = _start.add(const Duration(hours: 1));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CalendarSyncState syncState = ref.watch(
      calendarSyncControllerProvider,
    );
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 10, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildGrabHandle(),
                const SizedBox(height: 14),
                Text(
                  widget.initialEvent == null ? '새 일정 등록' : '일정 수정',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    labelText: '일정 제목',
                    prefixIcon: const Icon(
                      Icons.title,
                      color: Color(0xFF8FE3CF),
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.07),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (String? value) =>
                      value == null || value.trim().isEmpty
                      ? '일정 제목을 입력해 주세요.'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _noteController,
                  minLines: 2,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: '메모 (선택사항)',
                    prefixIcon: const Icon(Icons.notes_outlined),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.07),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _buildDateTimeButton(
                        icon: Icons.play_arrow_outlined,
                        label: '시작',
                        value: _start,
                        onTap: () => _pickDateTime(isStart: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildDateTimeButton(
                        icon: Icons.stop_outlined,
                        label: '종료',
                        value: _end,
                        onTap: () => _pickDateTime(isStart: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (!syncState.isSignedIn ||
                    !syncState.hasCalendarAuthorization)
                  Text(
                    'Google 계정과 연동되어 있지 않으면 기기 로컬 캘린더에 안전하게 보관됩니다.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF8FE3CF),
                      foregroundColor: const Color(0xFF0C1414),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _submitForm,
                    icon: const Icon(Icons.check_circle_outline, size: 20),
                    label: const Text(
                      '일정 저장하기',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrabHandle() {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildDateTimeButton({
    required IconData icon,
    required String label,
    required DateTime value,
    required VoidCallback onTap,
  }) {
    return InteractiveSpringTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.6),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: <Widget>[
                Icon(icon, size: 16, color: const Color(0xFF8FE3CF)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    DateFormat('M/d HH:mm').format(value),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final DateTime current = isStart ? _start : _end;
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (pickedDate == null || !mounted) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (pickedTime == null || !mounted) return;

    final DateTime result = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      if (isStart) {
        _start = result;
        if (_end.isBefore(_start)) {
          _end = _start.add(const Duration(hours: 1));
        }
      } else {
        _end = result.isBefore(_start)
            ? _start.add(const Duration(hours: 1))
            : result;
      }
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final String title = _titleController.text.trim();
    final String description = _noteController.text.trim();

    final CreateCalendarEventDraft draft = CreateCalendarEventDraft(
      title: title,
      note: description.isEmpty ? null : description,
      startsAt: _start,
      endsAt: _end,
      calendarId: widget.initialEvent?.calendarId ?? 'primary',
    );

    final CalendarEventSnapshot? editing = widget.initialEvent;
    if (editing == null) {
      await ref
          .read(calendarSyncControllerProvider.notifier)
          .createEvent(draft);
    } else {
      await ref
          .read(calendarSyncControllerProvider.notifier)
          .updateEvent(editing, draft);
    }

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            editing == null
                ? '\'$title\' 일정이 저장되었습니다.'
                : '\'$title\' 일정이 수정되었습니다.',
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }
}
