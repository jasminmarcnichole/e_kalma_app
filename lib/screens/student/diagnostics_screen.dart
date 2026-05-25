import 'package:flutter/material.dart';

import '../../models/diagnostic_log_entry.dart';
import '../../services/app_telemetry_service.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class DiagnosticsScreen extends StatefulWidget {
  const DiagnosticsScreen({super.key});

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> {
  List<DiagnosticLogEntry> logs = [];

  @override
  void initState() {
    super.initState();
    loadLogs();
  }

  Future<void> loadLogs() async {
    final savedLogs = await LocalAppStorage.loadDiagnosticLogs();
    if (!mounted) return;
    setState(() => logs = savedLogs);
  }

  Future<void> addTestLog() async {
    await AppTelemetryService.recordInfo(
      'Manual diagnostics check completed.',
      source: 'diagnostics',
    );
    await loadLogs();
  }

  Future<void> clearLogs() async {
    await LocalAppStorage.clearDiagnosticLogs();
    await loadLogs();
  }

  @override
  Widget build(BuildContext context) {
    final errorCount = logs.where((log) => log.level == 'error').length;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Diagnostics')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
                boxShadow: AppTheme.elevatedShadow(alpha: 0.04),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.bug_report_outlined,
                    color: AppColors.pineGreen,
                    size: 38,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${logs.length} local logs, $errorCount errors',
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: addTestLog,
                  icon: const Icon(Icons.add_task_outlined),
                  label: const Text('Add Test Log'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: logs.isEmpty ? null : clearLogs,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Clear'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (logs.isEmpty)
            const _NoDiagnosticsCard()
          else
            ...List.generate(logs.length, (index) {
              return AppFadeSlide(
                delay: Duration(milliseconds: 35 * index),
                child: _DiagnosticLogCard(log: logs[index]),
              );
            }),
        ],
      ),
    );
  }
}

class _DiagnosticLogCard extends StatelessWidget {
  final DiagnosticLogEntry log;

  const _DiagnosticLogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    final color = switch (log.level) {
      'error' => const Color(0xFFE0643A),
      'event' => const Color(0xFF6E8CB8),
      _ => AppColors.leafGreen,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(Icons.circle, color: color, size: 12),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${log.level.toUpperCase()} - ${log.source}',
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  log.message,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _dateLabel(log.createdAt),
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoDiagnosticsCard extends StatelessWidget {
  const _NoDiagnosticsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Text(
        'No local diagnostics logs yet.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.deepGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

String _dateLabel(DateTime date) {
  final hour = date.hour == 0 ? 12 : ((date.hour - 1) % 12) + 1;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour >= 12 ? 'PM' : 'AM';
  return '${date.month}/${date.day}/${date.year} $hour:$minute $suffix';
}
