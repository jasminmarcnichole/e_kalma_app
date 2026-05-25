import 'package:flutter/material.dart';

import '../../models/counselor_booking.dart';
import '../../models/counselor_profile.dart';
import '../../services/counselor_support_service.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class CounselorBookingScreen extends StatefulWidget {
  final CounselorProfile counselor;

  const CounselorBookingScreen({super.key, required this.counselor});

  @override
  State<CounselorBookingScreen> createState() => _CounselorBookingScreenState();
}

class _CounselorBookingScreenState extends State<CounselorBookingScreen> {
  final concernController = TextEditingController();
  String selectedSlot = 'Today, 1:30 PM';
  String selectedConcern = 'School stress';
  bool saving = false;

  @override
  void dispose() {
    concernController.dispose();
    super.dispose();
  }

  Future<void> bookSession() async {
    if (saving) return;
    final detail = concernController.text.trim();
    final concern = detail.isEmpty
        ? selectedConcern
        : '$selectedConcern - $detail';
    final booking = CounselorBooking(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      counselorName: widget.counselor.name,
      counselorSpecialty: widget.counselor.specialty,
      timeSlot: selectedSlot,
      concern: concern,
      status: 'Pending',
      createdAt: DateTime.now(),
    );

    setState(() => saving = true);
    bool synced = false;
    try {
      await LocalAppStorage.saveCounselorBooking(booking);
      synced = await CounselorSupportService.submitBookingRequest(
        booking: booking,
        counselor: widget.counselor,
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BookingConfirmationScreen(
          counselor: widget.counselor,
          timeSlot: selectedSlot,
          synced: synced,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Book Session')),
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
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.mint,
                    child: Icon(
                      widget.counselor.icon,
                      color: AppColors.pineGreen,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.counselor.name,
                          style: const TextStyle(
                            color: AppColors.deepGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.counselor.specialty,
                          style: const TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _BookingSection(
            title: 'Choose a time',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  const [
                    'Today, 1:30 PM',
                    'Today, 3:00 PM',
                    'Tomorrow, 9:30 AM',
                    'Tomorrow, 11:00 AM',
                  ].map((slot) {
                    return ChoiceChip(
                      label: Text(slot),
                      selected: selectedSlot == slot,
                      onSelected: (_) => setState(() => selectedSlot = slot),
                    );
                  }).toList(),
            ),
          ),
          _BookingSection(
            title: 'Main concern',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  const [
                    'School stress',
                    'Anxiety',
                    'Sleep and mood',
                    'Family or relationships',
                    'Confidence',
                  ].map((concern) {
                    return ChoiceChip(
                      label: Text(concern),
                      selected: selectedConcern == concern,
                      onSelected: (_) =>
                          setState(() => selectedConcern = concern),
                    );
                  }).toList(),
            ),
          ),
          _BookingSection(
            title: 'Add details',
            child: TextField(
              controller: concernController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Share anything you want the counselor to know.',
              ),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: saving ? null : bookSession,
            icon: saving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.calendar_month_outlined),
            label: Text(saving ? 'Sending...' : 'Request Session'),
          ),
        ],
      ),
    );
  }
}

class BookingConfirmationScreen extends StatelessWidget {
  final CounselorProfile counselor;
  final String timeSlot;
  final bool synced;

  const BookingConfirmationScreen({
    super.key,
    required this.counselor,
    required this.timeSlot,
    required this.synced,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Session Requested')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.line),
                boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.leafGreen,
                    size: 58,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Request sent',
                    style: TextStyle(
                      color: AppColors.deepGreen,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    synced
                        ? '${counselor.name} will review your request for $timeSlot.'
                        : 'The request was saved on this device. It will sync when Firebase is available.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _BookingSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 80),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
