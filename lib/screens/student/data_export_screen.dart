import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/mood_entry.dart';
import '../../models/wellness_profile.dart';
import '../../services/app_settings_controller.dart';
import '../../services/data_export_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class DataExportScreen extends StatefulWidget {
  final List<MoodEntry> moodHistory;
  final WellnessProfile? wellnessProfile;

  const DataExportScreen({
    super.key,
    required this.moodHistory,
    this.wellnessProfile,
  });

  @override
  State<DataExportScreen> createState() => _DataExportScreenState();
}

class _DataExportScreenState extends State<DataExportScreen> {
  final importController = TextEditingController();
  String exportText = '';
  String exportJson = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    buildExport();
  }

  Future<void> buildExport() async {
    final text = await DataExportService.buildExportText(
      moodHistory: widget.moodHistory,
      wellnessProfile: widget.wellnessProfile,
    );
    final json = await DataExportService.buildExportJson(
      moodHistory: widget.moodHistory,
      wellnessProfile: widget.wellnessProfile,
    );
    if (!mounted) return;
    setState(() {
      exportText = text;
      exportJson = json;
      loading = false;
    });
  }

  Future<void> copyExport() async {
    await Clipboard.setData(ClipboardData(text: exportText));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Local data export copied.')));
  }

  Future<void> copyJsonExport() async {
    await Clipboard.setData(ClipboardData(text: exportJson));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Restore-ready JSON export copied.')),
    );
  }

  Future<void> importJson() async {
    final raw = importController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paste a JSON export first.')),
      );
      return;
    }

    try {
      await DataExportService.importFromJson(raw);
      await AppSettingsController.load();
      importController.clear();
      await buildExport();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Local data imported. Reopen screens to refresh state.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Import failed. Paste the restore-ready JSON export.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    importController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Export Data')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.ios_share_outlined,
                    color: AppColors.pineGreen,
                    size: 34,
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Copy a full local export for documentation, testing, or backup.',
                      style: TextStyle(
                        color: AppColors.deepGreen,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: copyExport,
                icon: const Icon(Icons.copy_all_outlined),
                label: const Text('Copy Text Export'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: copyJsonExport,
                icon: const Icon(Icons.data_object_outlined),
                label: const Text('Copy Restore JSON'),
              ),
            ),
            const SizedBox(height: 18),
            _ImportCard(controller: importController, onImport: importJson),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.line),
              ),
              child: SelectableText(
                exportText,
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ImportCard extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onImport;

  const _ImportCard({required this.controller, required this.onImport});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.restore_outlined, color: AppColors.leafGreen),
              SizedBox(width: 8),
              Text(
                'Import / Restore',
                style: TextStyle(
                  color: AppColors.deepGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Paste a restore-ready JSON export to rebuild local data on this device.',
            style: TextStyle(color: AppColors.mutedText, height: 1.4),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Paste JSON export here...',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onImport,
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Import JSON'),
            ),
          ),
        ],
      ),
    );
  }
}
