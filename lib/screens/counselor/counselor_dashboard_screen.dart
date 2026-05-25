import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/student_request.dart';
import '../../services/counselor_support_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import 'counselor_case_board_screen.dart';
import 'student_detail_screen.dart';

class CounselorDashboardScreen extends StatefulWidget {
  final AppUser currentUser;
  final VoidCallback onLogout;

  const CounselorDashboardScreen({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  @override
  State<CounselorDashboardScreen> createState() =>
      _CounselorDashboardScreenState();
}

class _CounselorDashboardScreenState extends State<CounselorDashboardScreen> {
  List<StudentRequest> requests = [];
  bool loadingRequests = true;
  bool publishingProfile = false;
  late final TextEditingController notesController;
  late final TextEditingController profileNameController;
  late final TextEditingController profileTitleController;
  late final TextEditingController profileSpecialtyController;
  late final TextEditingController profileAvailabilityController;

  @override
  void initState() {
    super.initState();
    notesController = TextEditingController();
    profileNameController = TextEditingController(
      text: widget.currentUser.name == 'Counselor Account'
          ? ''
          : widget.currentUser.name,
    );
    profileTitleController = TextEditingController(text: 'Guidance Counselor');
    profileSpecialtyController = TextEditingController(
      text: 'Student wellness support',
    );
    profileAvailabilityController = TextEditingController(
      text: 'Availability to be confirmed',
    );
    loadDashboard();
  }

  @override
  void dispose() {
    notesController.dispose();
    profileNameController.dispose();
    profileTitleController.dispose();
    profileSpecialtyController.dispose();
    profileAvailabilityController.dispose();
    super.dispose();
  }

  Future<void> loadDashboard() async {
    var loadedRequests = <StudentRequest>[];
    try {
      loadedRequests = await CounselorSupportService.loadCounselorRequests();
    } catch (_) {
      loadedRequests = [];
    }
    if (!mounted) return;
    setState(() {
      requests = loadedRequests;
      loadingRequests = false;
    });
  }

  Future<void> publishProfile() async {
    final name = profileNameController.text.trim();
    final title = profileTitleController.text.trim();
    final specialty = profileSpecialtyController.text.trim();
    final availability = profileAvailabilityController.text.trim();

    if ([name, title, specialty, availability].any((text) => text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete all counselor profile fields.')),
      );
      return;
    }

    setState(() => publishingProfile = true);
    try {
      await CounselorSupportService.publishCurrentCounselorProfile(
        name: name,
        title: title,
        specialty: specialty,
        availability: availability,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Counselor profile published.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile was not published. Confirm this Firebase account has the counselor role.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => publishingProfile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduledRequests = requests
        .where((request) => request.timeSlot.isNotEmpty)
        .toList();
    final pendingBookings = scheduledRequests
        .where((request) => request.status != 'Resolved')
        .length;
    final highPriority = requests
        .where((request) => request.status == 'New')
        .length;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                const Icon(
                  Icons.support_agent_outlined,
                  color: AppColors.pineGreen,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Counselor Dashboard',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepGreen,
                        ),
                      ),
                      Text(
                        widget.currentUser.email,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout, color: AppColors.pineGreen),
                ),
              ],
            ),
            const SizedBox(height: 20),
            AppFadeSlide(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.pineGreen,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
                ),
                child: const Text(
                  'Review new requests, scheduled sessions, and follow-up notes before responding.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppFadeSlide(
              delay: const Duration(milliseconds: 50),
              child: _PublishCounselorProfileCard(
                nameController: profileNameController,
                titleController: profileTitleController,
                specialtyController: profileSpecialtyController,
                availabilityController: profileAvailabilityController,
                publishing: publishingProfile,
                onPublish: publishProfile,
              ),
            ),
            const SizedBox(height: 12),
            AppFadeSlide(
              delay: const Duration(milliseconds: 85),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CounselorCaseBoardScreen(),
                      ),
                    );
                    await loadDashboard();
                  },
                  icon: const Icon(Icons.view_kanban_outlined),
                  label: const Text('Open Case Board'),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _DashboardMetric(
                    label: 'Requests',
                    value: '${requests.length}',
                    icon: Icons.inbox_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DashboardMetric(
                    label: 'Bookings',
                    value: '$pendingBookings',
                    icon: Icons.calendar_month_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DashboardMetric(
                    label: 'New',
                    value: '$highPriority',
                    icon: Icons.priority_high,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Session Bookings',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.deepGreen,
              ),
            ),
            const SizedBox(height: 12),
            if (scheduledRequests.isEmpty)
              const _EmptyDashboardCard(
                message: 'No scheduled session requests yet.',
              )
            else
              ...scheduledRequests.map(
                (request) => _SessionRequestCard(request: request),
              ),
            const SizedBox(height: 22),
            const Text(
              'Student Requests',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.deepGreen,
              ),
            ),
            if (loadingRequests)
              const Center(child: CircularProgressIndicator())
            else if (requests.isEmpty)
              const _EmptyDashboardCard(
                message: 'No student requests have been submitted yet.',
              )
            else
              ...requests.map(
                (request) => StudentRequestCard(
                  request: request,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StudentDetailScreen(request: request),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 22),
            _CounselorNotesCard(controller: notesController),
          ],
        ),
      ),
    );
  }
}

class _PublishCounselorProfileCard extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController titleController;
  final TextEditingController specialtyController;
  final TextEditingController availabilityController;
  final bool publishing;
  final VoidCallback onPublish;

  const _PublishCounselorProfileCard({
    required this.nameController,
    required this.titleController,
    required this.specialtyController,
    required this.availabilityController,
    required this.publishing,
    required this.onPublish,
  });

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
          const Text(
            'Counselor Profile',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Publish your profile so students on paid plans can find you.',
            style: TextStyle(color: AppColors.mutedText, height: 1.35),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Display name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: specialtyController,
            decoration: const InputDecoration(labelText: 'Specialty'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: availabilityController,
            decoration: const InputDecoration(labelText: 'Availability'),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: publishing ? null : onPublish,
              icon: publishing
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.publish_outlined),
              label: Text(publishing ? 'Publishing...' : 'Publish Profile'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DashboardMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 80),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.leafGreen),
            const SizedBox(height: 8),
            AppAnimatedValue(
              value: value,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionRequestCard extends StatelessWidget {
  final StudentRequest request;

  const _SessionRequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.mint,
            child: Icon(
              Icons.calendar_month_outlined,
              color: AppColors.pineGreen,
            ),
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
                  request.timeSlot,
                  style: const TextStyle(
                    color: AppColors.pineGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  request.concern,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Chip(
            label: Text(request.status),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class StudentRequestCard extends StatelessWidget {
  final StudentRequest request;
  final VoidCallback onTap;

  const StudentRequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.mint,
                  child: Icon(Icons.person_outline, color: AppColors.pineGreen),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.studentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepGreen,
                        ),
                      ),
                      Text(
                        request.concern,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${request.status} - ${request.time}',
                        style: const TextStyle(
                          color: AppColors.pineGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.pineGreen),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CounselorNotesCard extends StatelessWidget {
  final TextEditingController controller;

  const _CounselorNotesCard({required this.controller});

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
          const Text(
            'Private Notes',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Write follow-up notes for today...',
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notes saved for this session.')),
              ),
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Notes'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDashboardCard extends StatelessWidget {
  final String message;

  const _EmptyDashboardCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.deepGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
