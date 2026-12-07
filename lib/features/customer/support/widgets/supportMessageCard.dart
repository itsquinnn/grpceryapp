import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/bounceButton.dart';
import 'package:app/features/auth/screens/loginPage.dart';

class SupportAttachment {
  final String name;
  final String path;
  final int bytes;
  final bool isImage;
  final Uint8List? data;

  SupportAttachment({
    required this.name,
    required this.path,
    required this.bytes,
    required this.isImage,
    this.data,
  });

  String get formattedSize {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class SupportGuestBanner extends StatelessWidget {
  const SupportGuestBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            color: Color(0xFFB45309),
            size: 16,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Login is required to track tickets.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF92400E),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
            child: const Text(
              'Sign In',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SupportMessageCard extends StatelessWidget {
  final TextEditingController messageController;
  final int messageLength;
  final List<SupportAttachment> attachments;
  final bool isSubmitting;
  final ValueChanged<String> onMessageChanged;
  final VoidCallback onPickImageTap;
  final VoidCallback onPickFileTap;
  final ValueChanged<int> onRemoveAttachment;
  final VoidCallback onSubmit;

  const SupportMessageCard({
    super.key,
    required this.messageController,
    required this.messageLength,
    required this.attachments,
    required this.isSubmitting,
    required this.onMessageChanged,
    required this.onPickImageTap,
    required this.onPickFileTap,
    required this.onRemoveAttachment,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final hasImageAttachment = attachments.any((a) => a.isImage);
    final hasFileAttachment = attachments.any((a) => !a.isImage);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEFF1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: messageController,
            minLines: 3,
            maxLines: 6,
            maxLength: 1000,
            onChanged: onMessageChanged,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF1E2022)),
            decoration: InputDecoration(
              hintText: 'Describe your issue or ask a question...',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              border: InputBorder.none,
              counterText: '',
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    BounceButton(
                      onTap: onPickImageTap,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: hasImageAttachment
                              ? AppColors.primarySoft
                              : AppColors.divider,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.image_outlined,
                          color: hasImageAttachment
                              ? const Color(0xFF2E7D32)
                              : Colors.grey.shade700,
                          size: 19,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BounceButton(
                      onTap: onPickFileTap,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: hasFileAttachment
                              ? AppColors.primarySoft
                              : AppColors.divider,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.attach_file_outlined,
                          color: hasFileAttachment
                              ? const Color(0xFF2E7D32)
                              : Colors.grey.shade700,
                          size: 19,
                        ),
                      ),
                    ),
                    if (attachments.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${attachments.length} attached',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  '$messageLength/1000',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                ),
              ],
            ),
          ),
          if (attachments.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: attachments.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) => _AttachmentPreviewChip(
                    attachment: attachments[idx],
                    onRemove: () => onRemoveAttachment(idx),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
            child: BounceButton(
              onTap: isSubmitting ? () {} : onSubmit,
              child: Container(
                width: double.infinity,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF1B3D2F),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1B3D2F).withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isSubmitting) ...[
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Sending...',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'Send Message',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.send_outlined,
                        color: Colors.white,
                        size: 15,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentPreviewChip extends StatelessWidget {
  final SupportAttachment attachment;
  final VoidCallback onRemove;

  const _AttachmentPreviewChip({
    required this.attachment,
    required this.onRemove,
  });

  Widget _buildThumbnail() {
    if (!attachment.isImage) {
      return Container(
        width: 34,
        height: 34,
        color: AppColors.primary.withValues(alpha: 0.1),
        child: const Icon(
          Icons.insert_drive_file_rounded,
          size: 17,
          color: AppColors.primary,
        ),
      );
    }

    Widget fallback(IconData icon) => Container(
          width: 34,
          height: 34,
          color: AppColors.border,
          child: Icon(icon, size: 15, color: const Color(0xFF64748B)),
        );

    if (attachment.data != null) {
      return Image.memory(
        attachment.data!,
        width: 34,
        height: 34,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(Icons.broken_image_rounded),
      );
    }
    if (attachment.path.isNotEmpty) {
      return Image.file(
        File(attachment.path),
        width: 34,
        height: 34,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(Icons.broken_image_rounded),
      );
    }
    return fallback(Icons.image_outlined);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 140,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _buildThumbnail(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      attachment.formattedSize,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -3,
          right: -3,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Color(0xFFE11D48),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 10, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
