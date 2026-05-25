import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/crisis_contact.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class CrisisContactsScreen extends StatefulWidget {
  const CrisisContactsScreen({super.key});

  @override
  State<CrisisContactsScreen> createState() => _CrisisContactsScreenState();
}

class _CrisisContactsScreenState extends State<CrisisContactsScreen> {
  List<CrisisContact> contacts = [];

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  Future<void> loadContacts() async {
    final savedContacts = await LocalAppStorage.loadCrisisContacts();
    if (!mounted) return;
    setState(() => contacts = savedContacts);
  }

  Future<void> saveContacts(List<CrisisContact> nextContacts) async {
    setState(() => contacts = nextContacts);
    await LocalAppStorage.saveCrisisContacts(nextContacts);
  }

  Future<void> deleteContact(CrisisContact contact) async {
    final nextContacts = contacts
        .where((item) => item.id != contact.id)
        .toList();
    await saveContacts(nextContacts);
  }

  Future<void> callContact(CrisisContact contact) async {
    if (contact.phone.trim().isEmpty) return;

    final url = Uri(scheme: 'tel', path: contact.phone.trim());
    final opened = await launchUrl(url);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not call ${contact.name}.')),
      );
    }
  }

  Future<void> copyContact(CrisisContact contact) async {
    await Clipboard.setData(
      ClipboardData(text: '${contact.name}: ${contact.phone}'),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${contact.name} copied to clipboard.')),
    );
  }

  void openEditor({CrisisContact? contact}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ContactEditorSheet(
        contact: contact,
        onSave: (savedContact) async {
          final nextContacts = [...contacts];
          final index = nextContacts.indexWhere(
            (item) => item.id == savedContact.id,
          );
          if (index >= 0) {
            nextContacts[index] = savedContact;
          } else {
            nextContacts.insert(0, savedContact);
          }
          await saveContacts(nextContacts);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Crisis Contacts')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openEditor(),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Add Contact'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 92),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFFFD4BD)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.health_and_safety_outlined,
                    color: Color(0xFFE0643A),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Save people or offices you can contact when you need immediate support. Use local emergency services if danger is immediate.',
                      style: TextStyle(
                        color: AppColors.deepGreen,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (contacts.isEmpty)
            const _NoContactsCard()
          else
            ...List.generate(contacts.length, (index) {
              final contact = contacts[index];
              return AppFadeSlide(
                delay: Duration(milliseconds: 55 * index),
                child: _ContactCard(
                  contact: contact,
                  onCall: () => callContact(contact),
                  onCopy: () => copyContact(contact),
                  onEdit: () => openEditor(contact: contact),
                  onDelete: () => deleteContact(contact),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final CrisisContact contact;
  final VoidCallback onCall;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ContactCard({
    required this.contact,
    required this.onCall,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.035),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.mint,
                child: Icon(Icons.contact_phone_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      contact.relationship,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (contact.phone.isNotEmpty)
                      Text(
                        contact.phone,
                        style: const TextStyle(
                          color: AppColors.pineGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
          if (contact.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                contact.note,
                style: const TextStyle(color: AppColors.mutedText, height: 1.4),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text('Copy'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: contact.phone.trim().isEmpty ? null : onCall,
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('Call'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactEditorSheet extends StatefulWidget {
  final CrisisContact? contact;
  final ValueChanged<CrisisContact> onSave;

  const _ContactEditorSheet({this.contact, required this.onSave});

  @override
  State<_ContactEditorSheet> createState() => _ContactEditorSheetState();
}

class _ContactEditorSheetState extends State<_ContactEditorSheet> {
  late final TextEditingController nameController;
  late final TextEditingController relationshipController;
  late final TextEditingController phoneController;
  late final TextEditingController noteController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.contact?.name ?? '');
    relationshipController = TextEditingController(
      text: widget.contact?.relationship ?? '',
    );
    phoneController = TextEditingController(text: widget.contact?.phone ?? '');
    noteController = TextEditingController(text: widget.contact?.note ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    relationshipController.dispose();
    phoneController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void saveContact() {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a contact name first.')),
      );
      return;
    }

    final existing = widget.contact;
    final contact = CrisisContact(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      relationship: relationshipController.text.trim().isEmpty
          ? 'Trusted support'
          : relationshipController.text.trim(),
      phone: phoneController.text.trim(),
      note: noteController.text.trim(),
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    widget.onSave(contact);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.contact == null ? 'Add Contact' : 'Edit Contact',
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: relationshipController,
            decoration: const InputDecoration(
              labelText: 'Relationship or office',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone number',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Short note',
              hintText: 'When should you contact this person?',
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saveContact,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Contact'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoContactsCard extends StatelessWidget {
  const _NoContactsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.contact_emergency_outlined,
            color: AppColors.leafGreen,
            size: 42,
          ),
          SizedBox(height: 12),
          Text(
            'No contacts saved',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Add a trusted person, school office, hotline, or family contact for quick access.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText, height: 1.45),
          ),
        ],
      ),
    );
  }
}
