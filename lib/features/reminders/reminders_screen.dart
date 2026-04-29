import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late List<Reminder> _reminders;

  @override
  void initState() {
    super.initState();
    _reminders = List.from(SampleData.reminders);
  }

  void _toggleReminder(int index) {
    setState(() {
      final r = _reminders[index];
      _reminders[index] = Reminder(
        id: r.id,
        medicationName: r.medicationName,
        time: r.time,
        isEnabled: !r.isEnabled,
        days: r.days,
        status: r.status,
      );
    });
  }

  void _deleteReminder(int index) {
    setState(() {
      _reminders.removeAt(index);
    });
  }

  void _showAddReminderSheet(
    BuildContext context, {
    Reminder? existing,
    int? index,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddReminderSheet(
        existing: existing,
        onSave: (reminder) {
          setState(() {
            if (index != null) {
              _reminders[index] = reminder;
            } else {
              _reminders.add(reminder);
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التذكيرات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_alarm_rounded),
            onPressed: () => _showAddReminderSheet(context),
          ),
        ],
      ),
      body: _reminders.isEmpty
          ? const EmptyState(
              icon: Icons.alarm_off_rounded,
              title: 'لا توجد تذكيرات',
              subtitle: 'أضف تذكيراً لمواعيد دوائك',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _reminders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _ReminderCard(
                reminder: _reminders[i],
                onToggle: () => _toggleReminder(i),
                onEdit: () => _showAddReminderSheet(
                  context,
                  existing: _reminders[i],
                  index: i,
                ),
                onDelete: () => _deleteReminder(i),
              ),
            ),
    );
  }
}

// ─── Reminder Card ───────────────────────────────────────────────────────────

class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReminderCard({
    required this.reminder,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = reminder.isEnabled;

    return Dismissible(
      key: Key(reminder.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppTheme.danger,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('حذف التذكير'),
            content: Text(
              'هل تريد حذف تذكير "${reminder.medicationName}" الساعة ${reminder.time}؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                child: const Text('حذف'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEnabled
                ? AppTheme.primary.withValues(alpha: 0.15)
                : AppTheme.divider,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.time,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: isEnabled
                                ? AppTheme.textDark
                                : AppTheme.textLight,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reminder.medicationName,
                          style: TextStyle(
                            fontSize: 14,
                            color: isEnabled
                                ? AppTheme.textMedium
                                : AppTheme.textLight,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // زرار التعديل
                  IconButton(
                    icon: Icon(
                      Icons.edit_rounded,
                      size: 20,
                      color: isEnabled ? AppTheme.primary : AppTheme.textLight,
                    ),
                    onPressed: onEdit,
                    tooltip: 'تعديل',
                  ),
                  Switch(
                    value: isEnabled,
                    onChanged: (_) => onToggle(),
                    activeTrackColor: AppTheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Wrap(
                    spacing: 6,
                    children: reminder.days
                        .map((d) => _DayChip(day: d, isActive: isEnabled))
                        .toList(),
                  ),
                  const Spacer(),
                  if (isEnabled) _StatusIndicator(status: reminder.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Day Chip ────────────────────────────────────────────────────────────────

class _DayChip extends StatelessWidget {
  final String day;
  final bool isActive;

  const _DayChip({required this.day, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryLight : AppTheme.bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        day,
        style: TextStyle(
          fontSize: 11,
          color: isActive ? AppTheme.primary : AppTheme.textLight,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─── Status Indicator ────────────────────────────────────────────────────────

class _StatusIndicator extends StatelessWidget {
  final ReminderStatus status;

  const _StatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case ReminderStatus.taken:
        color = AppTheme.success;
        label = 'تم';
        icon = Icons.check_circle_rounded;
        break;
      case ReminderStatus.missed:
        color = AppTheme.danger;
        label = 'فائت';
        icon = Icons.cancel_rounded;
        break;
      case ReminderStatus.snoozed:
        color = AppTheme.accent;
        label = 'مؤجل';
        icon = Icons.snooze_rounded;
        break;
      default:
        color = AppTheme.primary;
        label = 'قريباً';
        icon = Icons.schedule_rounded;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─── Add / Edit Reminder Sheet ───────────────────────────────────────────────

class _AddReminderSheet extends StatefulWidget {
  final Reminder? existing;
  final void Function(Reminder) onSave;

  const _AddReminderSheet({this.existing, required this.onSave});

  @override
  State<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<_AddReminderSheet> {
  static const List<String> _daysAr = [
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
  ];

  final _medNameCtrl = TextEditingController();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  final Set<String> _selectedDays = {};

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _medNameCtrl.text = e.medicationName;
      _selectedDays.addAll(e.days);
      // تحليل الوقت من النص مثل "08:00 ص"
      _selectedTime = _parseTime(e.time);
    }
  }

  TimeOfDay _parseTime(String timeStr) {
    try {
      final clean = timeStr.replaceAll('ص', '').replaceAll('م', '').trim();
      final parts = clean.split(':');
      int hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final isPm = timeStr.contains('م');
      if (isPm && hour != 12) hour += 12;
      if (!isPm && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return const TimeOfDay(hour: 8, minute: 0);
    }
  }

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'ص' : 'م';
    return '$hour:$minute $period';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _save() {
    if (_medNameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('من فضلك أدخل اسم الدواء')));
      return;
    }
    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك اختر يوم واحد على الأقل')),
      );
      return;
    }

    final reminder = Reminder(
      id:
          widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      medicationName: _medNameCtrl.text.trim(),
      time: _formatTime(_selectedTime),
      isEnabled: widget.existing?.isEnabled ?? true,
      days: _selectedDays.toList(),
      status: widget.existing?.status ?? ReminderStatus.pending,
    );
    widget.onSave(reminder);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _medNameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isEdit ? 'تعديل التذكير' : 'تذكير جديد',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 20),

            // اسم الدواء
            const Text(
              'اسم الدواء',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textMedium,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _medNameCtrl,
              decoration: InputDecoration(
                hintText: 'مثال: أموكسيسيلين',
                hintStyle: const TextStyle(color: AppTheme.textLight),
                prefixIcon: const Icon(
                  Icons.medication_rounded,
                  color: AppTheme.textMedium,
                  size: 20,
                ),
                filled: true,
                fillColor: AppTheme.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppTheme.primary,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // الوقت
            const Text(
              'الوقت',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textMedium,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickTime,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatTime(_selectedTime),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.edit_rounded,
                      size: 18,
                      color: AppTheme.primary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // الأيام
            const Text(
              'الأيام',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textMedium,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _daysAr.map((d) {
                final isSelected = _selectedDays.contains(d);
                return FilterChip(
                  label: Text(d),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedDays.add(d);
                      } else {
                        _selectedDays.remove(d);
                      }
                    });
                  },
                  selectedColor: AppTheme.primaryLight,
                  checkmarkColor: AppTheme.primary,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: isSelected ? AppTheme.primary : AppTheme.textMedium,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppTheme.primary : AppTheme.divider,
                  ),
                  padding: EdgeInsets.zero,
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isEdit ? 'حفظ التعديلات' : 'إضافة التذكير',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
