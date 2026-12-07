import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/delivery/profile/widgets/rider_emergency_widgets.dart';

class RiderEmergencyPage extends ConsumerStatefulWidget {
  const RiderEmergencyPage({super.key});

  @override
  ConsumerState<RiderEmergencyPage> createState() => _RiderEmergencyPageState();
}

class _RiderEmergencyPageState extends ConsumerState<RiderEmergencyPage> {
  final List<Map<String, String>> _contacts = [
    {
      'name': 'Ram Shrestha',
      'relation': 'Brother',
      'phone': '+977 9841001122',
    },
  ];

  Future<void> _dial(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openContactForm({int? editIndex}) async {
    final existing = editIndex != null ? _contacts[editIndex] : null;
    final entry = await showEmergencyContactFormSheet(
      context,
      existing: existing,
    );
    if (entry != null && mounted) {
      setState(() {
        if (editIndex != null) {
          _contacts[editIndex] = entry;
        } else {
          _contacts.add(entry);
        }
      });
      AppToast.success(
        context,
        editIndex != null
            ? 'Emergency contact updated'
            : 'Emergency contact added',
      );
    }
  }

  Future<void> _confirmDeleteContact(int index) async {
    final name = _contacts[index]['name'] ?? 'contact';
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Delete $name?',
      message: 'Are you sure you want to remove this emergency contact?',
      confirmLabel: 'Delete',
      confirmColor: AppColors.danger,
    );
    if (confirm && mounted) {
      setState(() => _contacts.removeAt(index));
      AppToast.success(context, '$name removed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Emergency & SOS',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openContactForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SOS Dispatch Call Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sos_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '24/7 Rider SOS Support',
                              style: GoogleFonts.quicksand(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF991B1B),
                              ),
                            ),
                            Text(
                              'Tap below for immediate accident or breakdown help',
                              style: GoogleFonts.outfit(
                                fontSize: 12.5,
                                color: const Color(0xFFB91C1C),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () => _dial('+9779801234567'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(
                        Icons.call_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        'Call Dovan Emergency Dispatch',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Trusted Emergency Contacts',
              style: GoogleFonts.quicksand(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (_contacts.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'No emergency contacts added. Tap + to add one.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: const Color(0xFF64748B),
                  ),
                ),
              )
            else
              ..._contacts.asMap().entries.map((entry) {
                final idx = entry.key;
                final contact = entry.value;
                return EmergencyContactCard(
                  contact: contact,
                  onCall: () => _dial(contact['phone']!),
                  onEdit: () => _openContactForm(editIndex: idx),
                  onDelete: () => _confirmDeleteContact(idx),
                );
              }),
            const SizedBox(height: 12),

            Text(
              'Local Emergency Helplines',
              style: GoogleFonts.quicksand(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                EmergencyHelplineCard(
                  label: 'Police',
                  number: '100',
                  icon: Icons.local_police_outlined,
                  onTap: () => _dial('100'),
                ),
                const SizedBox(width: 10),
                EmergencyHelplineCard(
                  label: 'Ambulance',
                  number: '102',
                  icon: Icons.medical_services_outlined,
                  onTap: () => _dial('102'),
                ),
                const SizedBox(width: 10),
                EmergencyHelplineCard(
                  label: 'Traffic',
                  number: '103',
                  icon: Icons.traffic_outlined,
                  onTap: () => _dial('103'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
