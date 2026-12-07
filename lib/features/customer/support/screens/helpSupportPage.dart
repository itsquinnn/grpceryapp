import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/bounceButton.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/support/providers/supportProviders.dart';
import 'package:app/features/customer/support/screens/callUsPage.dart';
import 'package:app/features/customer/support/screens/liveChatPage.dart';
import 'package:app/features/customer/support/screens/ticketStatusPage.dart';
import 'package:app/features/customer/support/widgets/supportActionCards.dart';
import 'package:app/features/customer/support/widgets/supportFaqSection.dart';
import 'package:app/features/customer/support/widgets/supportLoginSheet.dart';
import 'package:app/features/customer/support/widgets/supportMessageCard.dart';

export 'package:app/features/customer/support/widgets/supportMessageCard.dart'
    show SupportAttachment;

class HelpSupportPage extends ConsumerStatefulWidget {
  const HelpSupportPage({super.key});

  @override
  ConsumerState<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends ConsumerState<HelpSupportPage> {
  static const List<Map<String, String>> _faqs = [
    {
      'question': 'How long does delivery take?',
      'answer':
          'Standard delivery takes 30–45 mins. Express orders arrive within 30 mins.',
    },
    {
      'question': 'What are the delivery charges?',
      'answer':
          'FREE on orders above Rs 500. Standard delivery is Rs 50 for smaller orders.',
    },
    {
      'question': 'Can I return or exchange items?',
      'answer':
          'Report any quality or freshness issue within 24 hours for instant refund or replacement.',
    },
  ];

  final TextEditingController _messageController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  List<bool> get _expandedStates {
    final list = ref.watch(helpSupportExpandedFaqsProvider);
    if (list.length != _faqs.length) {
      return List<bool>.filled(_faqs.length, false);
    }
    return list;
  }

  List<SupportAttachment> get _selectedAttachments =>
      ref.watch(helpSupportAttachmentsProvider).cast<SupportAttachment>();
  bool get _isSubmitting => ref.watch(helpSupportSubmittingProvider);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (ref.read(helpSupportExpandedFaqsProvider).length != _faqs.length) {
        ref.read(helpSupportExpandedFaqsProvider.notifier).state =
            List<bool>.filled(_faqs.length, false);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final authRepo = ref.read(authRepositoryProvider);
    if (!authRepo.isLoggedIn) {
      showSupportLoginRequiredSheet(
        context,
        action: 'attach photos to your ticket',
      );
      return;
    }
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image != null) {
        final data = await image.readAsBytes();
        if (mounted) {
          ref.read(helpSupportAttachmentsProvider.notifier).state = [
            ...ref.read(helpSupportAttachmentsProvider),
            SupportAttachment(
              name: image.name,
              path: image.path,
              bytes: data.lengthInBytes,
              isImage: true,
              data: data,
            ),
          ];
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not pick photo: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _pickFile() async {
    final authRepo = ref.read(authRepositoryProvider);
    if (!authRepo.isLoggedIn) {
      showSupportLoginRequiredSheet(
        context,
        action: 'attach files to your ticket',
      );
      return;
    }
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles();
      if (files.isNotEmpty) {
        for (final f in files) {
          final isImg = ['jpg', 'jpeg', 'png', 'webp', 'gif', 'heic']
              .contains(f.extension?.toLowerCase());
          Uint8List? fileData;
          try {
            fileData = await f.readAsBytes();
          } catch (_) {}
          final size = fileData?.lengthInBytes ?? (await f.length());
          if (mounted) {
            ref.read(helpSupportAttachmentsProvider.notifier).state = [
              ...ref.read(helpSupportAttachmentsProvider),
              SupportAttachment(
                name: f.name,
                path: f.path ?? '',
                bytes: size,
                isImage: isImg,
                data: fileData,
              ),
            ];
          }
        }
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open file explorer: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _submitTicket() async {
    if (_isSubmitting) return;

    final authRepo = ref.read(authRepositoryProvider);
    if (!authRepo.isLoggedIn) {
      showSupportLoginRequiredSheet(context, action: 'submit a support ticket');
      return;
    }

    final message = _messageController.text.trim();
    if (message.isEmpty && _selectedAttachments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a message or attach a file/photo.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    ref.read(helpSupportSubmittingProvider.notifier).state = true;

    try {
      final uploadedAttachments = <Map<String, dynamic>>[];

      for (final att in _selectedAttachments) {
        try {
          final uri = Uri.parse('${AppConfig.apiUrl}/tickets/upload');
          final request = http.MultipartRequest('POST', uri);
          if (authRepo.sessionToken != null) {
            request.headers['Authorization'] = 'Bearer ${authRepo.sessionToken}';
          }
          final fileBytes = att.data ??
              (att.path.isNotEmpty
                  ? await File(att.path).readAsBytes()
                  : Uint8List(0));
          if (fileBytes.isEmpty) continue;

          request.files.add(
            http.MultipartFile.fromBytes('file', fileBytes, filename: att.name),
          );

          final streamedResponse = await request.send();
          final response = await http.Response.fromStream(streamedResponse);
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            final payload = data['data'] ?? data;
            if (payload['url'] != null) {
              uploadedAttachments.add({
                'url': payload['url'],
                'file_name': payload['file_name'] ?? att.name,
                'file_size': payload['file_size'] ?? att.bytes,
                'file_type':
                    payload['file_type'] ?? (att.isImage ? 'image' : 'file'),
              });
            }
          }
        } catch (uploadErr) {
          debugPrint('Error uploading attachment ${att.name}: $uploadErr');
        }
      }

      final headers = <String, String>{'Content-Type': 'application/json'};
      if (authRepo.sessionToken != null) {
        headers['Authorization'] = 'Bearer ${authRepo.sessionToken}';
      }

      final res = await http.post(
        Uri.parse('${AppConfig.apiUrl}/tickets'),
        headers: headers,
        body: jsonEncode({
          'message': message.isNotEmpty
              ? message
              : 'Support request with attachment(s)',
          'attachments': uploadedAttachments,
        }),
      );

      if (!mounted) return;

      if (res.statusCode >= 200 && res.statusCode < 300) {
        AppToast.success(
          context,
          'Message sent! Our support team will get back to you soon.',
          title: 'Ticket Submitted',
        );
        _messageController.clear();
        ref.read(helpSupportMessageTextProvider.notifier).state = '';
        ref.read(helpSupportAttachmentsProvider.notifier).state = [];
        try {
          ref.read(notificationStateProvider).fetchUnreadCount();
        } catch (_) {}
      } else {
        AppToast.error(
          context,
          'Failed to submit ticket. Please try again.',
          title: 'Submission Error',
        );
      }
    } catch (e) {
      debugPrint('Error submitting ticket: $e');
      if (mounted) {
        AppToast.error(
          context,
          'Connection error. Please try again.',
          title: 'Network Error',
        );
      }
    } finally {
      if (mounted) {
        ref.read(helpSupportSubmittingProvider.notifier).state = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final messageText = ref.watch(helpSupportMessageTextProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: const Color(0xFFF9F9F9),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          leading: BounceButton(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1E2022),
              size: 19,
            ),
          ),
          title: const Text(
            'Help & Support',
            style: TextStyle(
              color: Color(0xFF1E2022),
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          centerTitle: true,
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: BounceButton(
                  onTap: () {
                    final authRepo = ref.read(authRepositoryProvider);
                    if (!authRepo.isLoggedIn) {
                      showSupportLoginRequiredSheet(
                        context,
                        action: 'view and track your support tickets',
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TicketStatusPage()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD4EBDC)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.confirmation_number_outlined,
                          size: 13,
                          color: Color(0xFF2E7D32),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'My Tickets',
                          style: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          physics: const BouncingScrollPhysics(),
          children: [
            const SupportHeroBanner(),
            const SizedBox(height: 16),
            SupportContactCardsRow(
              onLiveChatTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LiveChatPage()),
              ),
              onCallUsTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CallUsPage()),
              ),
            ),
            const SizedBox(height: 20),
            SupportFaqSection(
              faqs: _faqs,
              expandedStates: _expandedStates,
              onToggle: (index) {
                final list = List<bool>.from(_expandedStates);
                list[index] = !list[index];
                ref.read(helpSupportExpandedFaqsProvider.notifier).state = list;
              },
            ),
            const SizedBox(height: 20),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Send us a Message',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E2022),
                  ),
                ),
                Text(
                  'Fast reply',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              'Leave a message and our support team will get back to you.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: ref.read(authRepositoryProvider).authStateNotifier,
              builder: (context, _, _) {
                if (ref.read(authRepositoryProvider).isLoggedIn) {
                  return const SizedBox.shrink();
                }
                return const SupportGuestBanner();
              },
            ),
            SupportMessageCard(
              messageController: _messageController,
              messageLength: messageText.length,
              attachments: _selectedAttachments,
              isSubmitting: _isSubmitting,
              onMessageChanged: (val) =>
                  ref.read(helpSupportMessageTextProvider.notifier).state = val,
              onPickImageTap: () => showSupportImagePickerModal(
                context,
                onSourceSelected: _pickImage,
              ),
              onPickFileTap: _pickFile,
              onRemoveAttachment: (idx) {
                final list =
                    List<dynamic>.from(ref.read(helpSupportAttachmentsProvider));
                list.removeAt(idx);
                ref.read(helpSupportAttachmentsProvider.notifier).state = list;
              },
              onSubmit: _submitTicket,
            ),
            const SizedBox(height: 14),
            const SupportGuaranteeBanner(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
