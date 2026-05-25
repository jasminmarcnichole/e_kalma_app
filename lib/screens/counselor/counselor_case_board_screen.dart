import 'package:flutter/material.dart';

import '../../models/student_request.dart';
import '../../services/counselor_support_service.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import 'student_detail_screen.dart';

class CounselorCaseBoardScreen extends StatefulWidget {
  const CounselorCaseBoardScreen({super.key});

  @override
  State<CounselorCaseBoardScreen> createState() =>
      _CounselorCaseBoardScreenState();
}

class _CounselorCaseBoardScreenState extends State<CounselorCaseBoardScreen> {
  Map<String, String> statuses = {};
  List<StudentRequest> requests = [];
  bool loading = true;

  static const columns = ['New', 'In Progress', 'Follow-up', 'Resolved'];

  @override
  void initState() {
    super.initState();
    loadBoard();
  }

  Future<void> loadBoard() async {
    final savedStatuses = await LocalAppStorage.loadCounselorCaseStatuses();
    var loadedRequests = <StudentRequest>[];
    try {
      loadedRequests = await CounselorSupportService.loadCounselorRequests();
    } catch (_) {
      loadedRequests = [];
    }
    if (!mounted) return;
    setState(() {
      statuses = savedStatuses;
      requests = loadedRequests;
      loading = false;
    });
  }

  Future<void> updateStatus(StudentRequest request, String status) async {
    final key = request.id.isEmpty ? request.studentName : request.id;
    final nextStatuses = {...statuses, key: status};
    setState(() => statuses = nextStatuses);
    await LocalAppStorage.saveCounselorCaseStatuses(nextStatuses);
    await CounselorSupportService.updateRequestStatus(request.id, status);
  }

  String statusFor(StudentRequest request) {
    final key = request.id.isEmpty ? request.studentName : request.id;
    final saved = statuses[key];
    if (saved != null) return saved;
    if (request.status == 'Pending') return 'In Progress';
    if (request.status == 'Follow-up') return 'Follow-up';
    return 'New';
  }

  List<StudentRequest> requestsFor(String status) {
    return requests.where((request) => statusFor(request) == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = requests
        .where((request) => statusFor(request) != 'Resolved')
        .length;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Case Board')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                AppFadeSlide(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.pineGreen,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.view_kanban_outlined,
                          color: Colors.white,
                          size: 38,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            '$activeCount active student cases',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (requests.isEmpty)
                  const AppFadeSlide(child: _EmptyBoardCard())
                else
                  ...List.generate(columns.length, (index) {
                    final column = columns[index];
                    final requests = requestsFor(column);
                    return AppFadeSlide(
                      delay: Duration(milliseconds: 60 * index),
                      child: _CaseColumn(
                        title: column,
                        requests: requests,
                        statusColor: _statusColor(column),
                        onOpen: (request) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StudentDetailScreen(
                                request: request.copyWith(
                                  status: statusFor(request),
                                ),
                              ),
                            ),
                          );
                        },
                        onStatusChanged: updateStatus,
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}

class _EmptyBoardCard extends StatelessWidget {
  const _EmptyBoardCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: const Text(
        'No student requests yet. Submitted booking requests will appear here automatically.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.mutedText,
          height: 1.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CaseColumn extends StatelessWidget {
  final String title;
  final List<StudentRequest> requests;
  final Color statusColor;
  final ValueChanged<StudentRequest> onOpen;
  final Future<void> Function(StudentRequest request, String status)
  onStatusChanged;

  const _CaseColumn({
    required this.title,
    required this.requests,
    required this.statusColor,
    required this.onOpen,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 12,
                width: 12,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Chip(
                label: Text('${requests.length}'),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (requests.isEmpty)
            const _EmptyCaseSlot()
          else
            ...requests.map(
              (request) => _CaseCard(
                request: request,
                color: statusColor,
                onTap: () => onOpen(request),
                onStatusChanged: (status) => onStatusChanged(request, status),
              ),
            ),
        ],
      ),
    );
  }
}

class _CaseCard extends StatelessWidget {
  final StudentRequest request;
  final Color color;
  final VoidCallback onTap;
  final ValueChanged<String> onStatusChanged;

  const _CaseCard({
    required this.request,
    required this.color,
    required this.onTap,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.frost,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.16),
                  child: Icon(Icons.person_outline, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.studentName,
                        style: const TextStyle(
                          color: AppColors.deepGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        request.concern,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        request.time,
                        style: const TextStyle(
                          color: AppColors.pineGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Move case',
                  onSelected: onStatusChanged,
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'New', child: Text('Move to New')),
                    PopupMenuItem(
                      value: 'In Progress',
                      child: Text('Move to In Progress'),
                    ),
                    PopupMenuItem(
                      value: 'Follow-up',
                      child: Text('Move to Follow-up'),
                    ),
                    PopupMenuItem(
                      value: 'Resolved',
                      child: Text('Move to Resolved'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCaseSlot extends StatelessWidget {
  const _EmptyCaseSlot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Text(
        'No cases in this column.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.deepGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Color _statusColor(String status) {
  return switch (status) {
    'New' => const Color(0xFFE0643A),
    'In Progress' => const Color(0xFF6E8CB8),
    'Follow-up' => const Color(0xFFD6A667),
    'Resolved' => AppColors.leafGreen,
    _ => AppColors.pineGreen,
  };
}
