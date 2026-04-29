import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

class MyMedicationsScreen extends StatefulWidget {
  const MyMedicationsScreen({super.key});

  @override
  State<MyMedicationsScreen> createState() => _MyMedicationsScreenState();
}

class _MyMedicationsScreenState extends State<MyMedicationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _deleteMedication(String id) {
    setState(() {
      SampleData.medications.removeWhere((m) => m.id == id);
    });
  }

  void _showAddDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddMedicationSheet(
        onSave: (med) {
          setState(() {
            SampleData.medications.add(med);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = SampleData.medications.where((m) => m.isActive).toList();
    final inactive = SampleData.medications.where((m) => !m.isActive).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('أدويتي'),
        actions: [
          IconButton(icon: const Icon(Icons.search_rounded), onPressed: () {}),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textMedium,
          indicatorColor: AppTheme.primary,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: [
            Tab(text: 'نشط (${active.length})'),
            Tab(text: 'متوقف (${inactive.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MedicationList(medications: active, onDelete: _deleteMedication),
          _MedicationList(
            medications: inactive,
            isInactive: true,
            onDelete: _deleteMedication,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'إضافة دواء',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _MedicationList extends StatelessWidget {
  final List<Medication> medications;
  final bool isInactive;
  final void Function(String id) onDelete;

  const _MedicationList({
    required this.medications,
    required this.onDelete,
    this.isInactive = false,
  });

  @override
  Widget build(BuildContext context) {
    if (medications.isEmpty) {
      return const EmptyState(
        icon: Icons.medication_outlined,
        title: 'لا توجد أدوية',
        subtitle: 'أضف أدويتك للبدء في تتبعها',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: medications.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _MedicationCard(
        medication: medications[i],
        isInactive: isInactive,
        onDelete: () => onDelete(medications[i].id),
      ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  final Medication medication;
  final bool isInactive;
  final VoidCallback onDelete;

  const _MedicationCard({
    required this.medication,
    required this.onDelete,
    this.isInactive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(medication.id),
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
            title: const Text('حذف الدواء'),
            content: Text('هل تريد حذف "${medication.name}" من قائمة أدويتك؟'),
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
          border: Border.all(color: AppTheme.divider),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isInactive
                          ? const Color(0xFFF3F4F6)
                          : AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: MedIcon(
                      type: medication.type,
                      size: 26,
                      color: isInactive ? AppTheme.textLight : null,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medication.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isInactive
                                ? AppTheme.textMedium
                                : AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          medication.dosage,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.danger,
                      size: 22,
                    ),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: const Text('حذف الدواء'),
                          content: Text(
                            'هل تريد حذف "${medication.name}" من قائمة أدويتك؟',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('إلغاء'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.danger,
                              ),
                              child: const Text('حذف'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) onDelete();
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppTheme.divider),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  _InfoChip(
                    icon: Icons.schedule_rounded,
                    label: medication.time,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.repeat_rounded,
                    label: medication.frequency,
                  ),
                  if (medication.notes != null) ...[
                    const SizedBox(width: 8),
                    _InfoChip(
                      icon: Icons.info_outline_rounded,
                      label: medication.notes!,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.textMedium),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textMedium),
          ),
        ],
      ),
    );
  }
}

// ─── Add Medication Sheet ────────────────────────────────────────────────────

class _AddMedicationSheet extends StatefulWidget {
  final void Function(Medication) onSave;

  const _AddMedicationSheet({required this.onSave});

  @override
  State<_AddMedicationSheet> createState() => _AddMedicationSheetState();
}

class _AddMedicationSheetState extends State<_AddMedicationSheet> {
  final _nameCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _freqCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _selectedType = 'pill';

  static const _types = [
    ('pill', 'حبة', Icons.medication_rounded),
    ('syrup', 'شراب', Icons.local_drink_rounded),
    ('injection', 'حقنة', Icons.vaccines_rounded),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _freqCtrl.dispose();
    _timeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('من فضلك أدخل اسم الدواء')));
      return;
    }
    final med = Medication(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      dosage: _dosageCtrl.text.trim().isEmpty ? '-' : _dosageCtrl.text.trim(),
      frequency: _freqCtrl.text.trim().isEmpty ? '-' : _freqCtrl.text.trim(),
      time: _timeCtrl.text.trim().isEmpty ? '-' : _timeCtrl.text.trim(),
      type: _selectedType,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );
    widget.onSave(med);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
            const Text(
              'إضافة دواء جديد',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 20),

            // نوع الدواء
            const Text(
              'نوع الدواء',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textMedium,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: _types.map((t) {
                final isSelected = _selectedType == t.$1;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = t.$1),
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primaryLight : AppTheme.bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.divider,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            t.$3,
                            size: 22,
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.textMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            t.$2,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? AppTheme.primary
                                  : AppTheme.textMedium,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            _buildField('اسم الدواء *', Icons.medication_rounded, _nameCtrl),
            const SizedBox(height: 12),
            _buildField('الجرعة', Icons.scale_rounded, _dosageCtrl),
            const SizedBox(height: 12),
            _buildField(
              'التكرار',
              Icons.repeat_rounded,
              _freqCtrl,
              hint: 'مثال: مرتان يومياً',
            ),
            const SizedBox(height: 12),
            _buildField(
              'وقت التناول',
              Icons.schedule_rounded,
              _timeCtrl,
              hint: 'مثال: 08:00 ص',
            ),
            const SizedBox(height: 12),
            _buildField(
              'ملاحظات',
              Icons.info_outline_rounded,
              _notesCtrl,
              hint: 'مثال: بعد الأكل',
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
                child: const Text(
                  'حفظ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    IconData icon,
    TextEditingController ctrl, {
    String? hint,
  }) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: hint ?? label,
        hintStyle: const TextStyle(color: AppTheme.textLight),
        prefixIcon: Icon(icon, color: AppTheme.textMedium, size: 20),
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
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}
