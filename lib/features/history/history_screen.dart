import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByDate(SampleData.history);

    return Scaffold(
      appBar: AppBar(
        title: const Text('السجل'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryBar(),
          Expanded(
            child: grouped.isEmpty
                ? const EmptyState(
                    icon: Icons.history_rounded,
                    title: 'لا يوجد سجل',
                    subtitle: 'سيظهر هنا سجل أدويتك',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: grouped.length,
                    itemBuilder: (_, i) {
                      final entry = grouped[i];
                      if (entry is String) {
                        return _DateHeader(date: entry);
                      }
                      return _HistoryCard(entry: entry as HistoryEntry);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar() {
    final taken =
        SampleData.history.where((h) => h.status == HistoryStatus.taken).length;
    final missed = SampleData.history
        .where((h) => h.status == HistoryStatus.missed)
        .length;
    final snoozed = SampleData.history
        .where((h) => h.status == HistoryStatus.snoozed)
        .length;
    final total = SampleData.history.length;
    final adherence = total > 0 ? (taken / total * 100).round() : 0;

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SummaryItem(
                count: taken,
                label: 'تم',
                color: AppTheme.success,
              ),
              _SummaryItem(
                count: missed,
                label: 'فائت',
                color: AppTheme.danger,
              ),
              _SummaryItem(
                count: snoozed,
                label: 'مؤجل',
                color: AppTheme.accent,
              ),
              Column(
                children: [
                  Text(
                    '$adherence%',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                  const Text(
                    'الالتزام',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? taken / total : 0,
              backgroundColor: AppTheme.divider,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.success),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  List<dynamic> _groupByDate(List<HistoryEntry> entries) {
    final result = <dynamic>[];
    String? lastDate;

    for (final entry in entries) {
      final dateStr = _formatDate(entry.dateTime);
      if (dateStr != lastDate) {
        result.add(dateStr);
        lastDate = dateStr;
      }
      result.add(entry);
    }

    return result;
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(entryDay).inDays;

    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'أمس';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _SummaryItem extends StatelessWidget {
  final int count;
  final String label;
  final Color color;

  const _SummaryItem({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textMedium),
        ),
      ],
    );
  }
}

class _DateHeader extends StatelessWidget {
  final String date;

  const _DateHeader({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Text(
            date,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMedium,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(child: Divider(color: AppTheme.divider)),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final HistoryEntry entry;

  const _HistoryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    Color statusBg;
    String statusLabel;
    IconData statusIcon;

    switch (entry.status) {
      case HistoryStatus.taken:
        statusColor = AppTheme.success;
        statusBg = const Color(0xFFE8F5E9);
        statusLabel = 'تم';
        statusIcon = Icons.check_circle_rounded;
        break;
      case HistoryStatus.missed:
        statusColor = AppTheme.danger;
        statusBg = const Color(0xFFFFEBEE);
        statusLabel = 'فائت';
        statusIcon = Icons.cancel_rounded;
        break;
      default:
        statusColor = AppTheme.accent;
        statusBg = const Color(0xFFFFF8E1);
        statusLabel = 'مؤجل';
        statusIcon = Icons.snooze_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusBg,
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.medicationName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.dosage,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMedium,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatTime(entry.dateTime),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 2),
              StatusBadge(
                label: statusLabel,
                color: statusColor,
                bgColor: statusBg,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = hour < 12 ? 'ص' : 'م';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
