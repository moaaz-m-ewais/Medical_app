class Medication {
  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final String time;
  final String type; // pill, syrup, injection
  final bool isActive;
  final String? notes;

  const Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.time,
    required this.type,
    this.isActive = true,
    this.notes,
  });
}

class Reminder {
  final String id;
  final String medicationName;
  final String time;
  final bool isEnabled;
  final List<String> days;
  final ReminderStatus status;

  const Reminder({
    required this.id,
    required this.medicationName,
    required this.time,
    required this.isEnabled,
    required this.days,
    this.status = ReminderStatus.pending,
  });
}

enum ReminderStatus { pending, taken, missed, snoozed }

class HistoryEntry {
  final String id;
  final String medicationName;
  final String dosage;
  final DateTime dateTime;
  final HistoryStatus status;

  const HistoryEntry({
    required this.id,
    required this.medicationName,
    required this.dosage,
    required this.dateTime,
    required this.status,
  });
}

enum HistoryStatus { taken, missed, snoozed }

// Sample data
class SampleData {
  static List<Medication> medications = [
    const Medication(
      id: '1',
      name: 'أموكسيسيلين',
      dosage: '500 مجم',
      frequency: 'مرتان يومياً',
      time: '08:00 - 20:00',
      type: 'pill',
      notes: 'بعد الأكل',
    ),
    const Medication(
      id: '2',
      name: 'فيتامين د',
      dosage: '1000 وحدة',
      frequency: 'مرة يومياً',
      time: '09:00',
      type: 'pill',
    ),
    const Medication(
      id: '3',
      name: 'شراب السعال',
      dosage: '10 مل',
      frequency: '3 مرات يومياً',
      time: '08:00 - 14:00 - 20:00',
      type: 'syrup',
    ),
    const Medication(
      id: '4',
      name: 'باراسيتامول',
      dosage: '500 مجم',
      frequency: 'عند الحاجة',
      time: 'عند الألم',
      type: 'pill',
      isActive: false,
    ),
  ];

  static List<Reminder> reminders = [
    const Reminder(
      id: '1',
      medicationName: 'أموكسيسيلين',
      time: '08:00 ص',
      isEnabled: true,
      days: ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'],
      status: ReminderStatus.taken,
    ),
    const Reminder(
      id: '2',
      medicationName: 'فيتامين د',
      time: '09:00 ص',
      isEnabled: true,
      days: ['كل يوم'],
      status: ReminderStatus.pending,
    ),
    const Reminder(
      id: '3',
      medicationName: 'شراب السعال',
      time: '02:00 م',
      isEnabled: true,
      days: ['كل يوم'],
      status: ReminderStatus.missed,
    ),
    const Reminder(
      id: '4',
      medicationName: 'أموكسيسيلين',
      time: '08:00 م',
      isEnabled: false,
      days: ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'],
      status: ReminderStatus.pending,
    ),
  ];

  static List<HistoryEntry> history = [
    HistoryEntry(
      id: '1',
      medicationName: 'أموكسيسيلين',
      dosage: '500 مجم',
      dateTime: DateTime.now().subtract(const Duration(hours: 2)),
      status: HistoryStatus.taken,
    ),
    HistoryEntry(
      id: '2',
      medicationName: 'فيتامين د',
      dosage: '1000 وحدة',
      dateTime: DateTime.now().subtract(const Duration(hours: 3)),
      status: HistoryStatus.taken,
    ),
    HistoryEntry(
      id: '3',
      medicationName: 'شراب السعال',
      dosage: '10 مل',
      dateTime: DateTime.now().subtract(const Duration(hours: 8)),
      status: HistoryStatus.missed,
    ),
    HistoryEntry(
      id: '4',
      medicationName: 'باراسيتامول',
      dosage: '500 مجم',
      dateTime: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      status: HistoryStatus.taken,
    ),
    HistoryEntry(
      id: '5',
      medicationName: 'أموكسيسيلين',
      dosage: '500 مجم',
      dateTime: DateTime.now().subtract(const Duration(days: 1, hours: 12)),
      status: HistoryStatus.snoozed,
    ),
    HistoryEntry(
      id: '6',
      medicationName: 'فيتامين د',
      dosage: '1000 وحدة',
      dateTime: DateTime.now().subtract(const Duration(days: 2)),
      status: HistoryStatus.taken,
    ),
  ];
}
