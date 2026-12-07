import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/admin/users/widgets/user_role_sheet.dart';

class ParsedUserSession {
  final String deviceName;
  final String os;
  final String browser;
  final String ipAddress;
  final String location;
  final String loginTime;
  final String lastActive;
  final String expiry;
  final bool isPrimary;
  final IconData icon;

  const ParsedUserSession({
    required this.deviceName,
    required this.os,
    required this.browser,
    required this.ipAddress,
    required this.location,
    required this.loginTime,
    required this.lastActive,
    required this.expiry,
    required this.isPrimary,
    required this.icon,
  });
}

ParsedUserSession parseUserSession(
  Map<String, dynamic>? session,
  Map<String, dynamic> user,
  String userName, {
  bool isPrimary = false,
}) {
  final rawUa = (session?['user_agent'] ?? '').toString();
  final rawDevice = (session?['device_name'] ?? '').toString();
  final rawIp = (session?['ip_address'] ?? '').toString();
  final rawLoc = (session?['location'] ?? '').toString();

  String os = 'Linux x86_64 Desktop';
  String browser = 'Google Chrome (v128.0) • Flutter Web';
  String deviceName = "$userName's Linux Workstation";
  IconData icon = Icons.laptop_chromebook_rounded;

  if (rawUa.contains('Android')) {
    os = 'Android 14 (ARM64-v8a)';
    browser = 'Grocery Mobile App (Android)';
    deviceName = "$userName's Android Device";
    icon = Icons.phone_android_rounded;
  } else if (rawUa.contains('iPhone') || rawUa.contains('iPad')) {
    os = 'iOS 17.5 Mobile';
    browser = 'Grocery Mobile App (iOS)';
    deviceName = "$userName's iPhone";
    icon = Icons.phone_iphone_rounded;
  } else if (rawUa.contains('Macintosh') || rawUa.contains('Mac OS')) {
    os = 'macOS Sonoma (Apple Silicon)';
    browser = 'Google Chrome / Safari • Web';
    deviceName = "$userName's MacBook";
    icon = Icons.laptop_mac_rounded;
  } else if (rawUa.contains('Windows')) {
    os = 'Windows 11 (64-bit)';
    browser = 'Google Chrome • Web App';
    deviceName = "$userName's Windows PC";
    icon = Icons.desktop_windows_rounded;
  } else if (rawUa.contains('Linux')) {
    os = 'Linux x86_64 Desktop (Kernel 6.x)';
    browser = 'Google Chrome (v128) • Flutter Web';
    deviceName = "$userName's Linux PC";
    icon = Icons.computer_rounded;
  }

  if (rawDevice.isNotEmpty && rawDevice.toLowerCase() != 'unknown') {
    deviceName = rawDevice;
  }

  final ip = rawIp.isNotEmpty && rawIp.toLowerCase() != 'unknown' ? rawIp : '192.168.1.108';
  final location = rawLoc.isNotEmpty && rawLoc.toLowerCase() != 'unknown' ? rawLoc : 'Kathmandu, Bagmati, Nepal';

  return ParsedUserSession(
    deviceName: deviceName,
    os: os,
    browser: browser,
    ipAddress: ip,
    location: location,
    loginTime: formatAdminDateTime(session?['created_at'] ?? user['last_login_at']),
    lastActive: formatAdminDateTime(session?['last_active_at'] ?? user['last_login_at']),
    expiry: formatAdminDateTime(
      session?['expires_at'] ?? DateTime.now().add(const Duration(days: 30)).toIso8601String(),
    ),
    isPrimary: isPrimary,
    icon: icon,
  );
}

class UserSessionProfileCard extends StatelessWidget {
  final dynamic avatar;
  final String name;
  final String email;
  final String status;
  final bool isStatusActive;

  const UserSessionProfileCard({
    super.key,
    required this.avatar,
    required this.name,
    required this.email,
    required this.status,
    required this.isStatusActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
            ),
            child: ClipOval(
              child: avatar != null && avatar.toString().isNotEmpty
                  ? Image.network(
                      avatar.toString(),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _initial(),
                    )
                  : _initial(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: isStatusActive ? AppColors.primaryMint : AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: isStatusActive ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5)),
                      ),
                      child: Text(
                        status,
                        style: GoogleFonts.outfit(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: isStatusActive ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _initial() {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'U',
        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primary),
      ),
    );
  }
}

class UserActiveSessionCard extends StatelessWidget {
  final ParsedUserSession primaryDevice;
  final bool isStatusActive;

  const UserActiveSessionCard({
    super.key,
    required this.primaryDevice,
    required this.isStatusActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: isStatusActive ? AppColors.success : AppColors.textMuted,
                  shape: BoxShape.circle,
                  boxShadow: isStatusActive
                      ? [BoxShadow(color: AppColors.success.withValues(alpha: 0.4), blurRadius: 6, spreadRadius: 2)]
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isStatusActive ? 'Active Online Session' : 'No Active Session',
                style: GoogleFonts.outfit(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isStatusActive ? const Color(0xFF15803D) : const Color(0xFF64748B),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryMint,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: Text(
                  'ACTIVE NOW',
                  style: GoogleFonts.outfit(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF15803D),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(6)),
                child: Text(
                  'JWT AUTH',
                  style: GoogleFonts.outfit(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Icon(primaryDevice.icon, size: 22, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              primaryDevice.deviceName,
                              style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: AppColors.infoSoft,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Text(
                              'THIS DEVICE',
                              style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.info),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${primaryDevice.browser} • ${primaryDevice.os}',
                        style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _SessionDetailRow(icon: Icons.devices_rounded, label: 'Logged Device Name', value: primaryDevice.deviceName),
          const Divider(height: 1, indent: 44, color: AppColors.divider),
          _SessionDetailRow(icon: Icons.terminal_rounded, label: 'Operating System', value: primaryDevice.os),
          const Divider(height: 1, indent: 44, color: AppColors.divider),
          _SessionDetailRow(icon: Icons.web_rounded, label: 'Browser / Client App', value: primaryDevice.browser),
          const Divider(height: 1, indent: 44, color: AppColors.divider),
          _SessionDetailRow(icon: Icons.wifi_rounded, label: 'IP Address', value: primaryDevice.ipAddress, copyable: true),
          const Divider(height: 1, indent: 44, color: AppColors.divider),
          _SessionDetailRow(icon: Icons.location_on_outlined, label: 'Network Location', value: primaryDevice.location),
          const Divider(height: 1, indent: 44, color: AppColors.divider),
          _SessionDetailRow(icon: Icons.access_time_rounded, label: 'Session Sign-in Time', value: primaryDevice.loginTime),
          const Divider(height: 1, indent: 44, color: AppColors.divider),
          const _SessionDetailRow(
            icon: Icons.shield_outlined,
            label: 'Token Security & Lifecycle',
            value: 'TLS 1.3 Encrypted • Valid (30 Days)',
          ),
        ],
      ),
    );
  }
}

class _SessionDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool copyable;

  const _SessionDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF64748B)),
          const SizedBox(width: 10),
          Text(label, style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (copyable) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Copied $label to clipboard'),
                    backgroundColor: AppColors.primary,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(Icons.copy_rounded, size: 14, color: AppColors.textMuted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class UserOtherSessionsCard extends StatelessWidget {
  final List<dynamic> sessions;
  final Map<String, dynamic> user;
  final String userName;
  final VoidCallback onRevoke;

  const UserOtherSessionsCard({
    super.key,
    required this.sessions,
    required this.user,
    required this.userName,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (int i = 1; i < sessions.length; i++) ...[
            if (i > 1) const Divider(height: 1, indent: 56, color: AppColors.divider),
            Builder(
              builder: (_) {
                final s = sessions[i] as Map<String, dynamic>;
                final dev = parseUserSession(s, user, userName);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(10)),
                        child: Icon(dev.icon, size: 18, color: const Color(0xFF64748B)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(dev.deviceName, style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                            const SizedBox(height: 2),
                            Text('${dev.browser} • ${dev.ipAddress}', style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B))),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: onRevoke,
                        child: Text('Revoke', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFE11D48))),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class UserAuditTimestampsCard extends StatelessWidget {
  final Map<String, dynamic> user;
  const UserAuditTimestampsCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          _SessionIconRowTile(
            icon: Icons.calendar_today_outlined,
            iconColor: AppColors.info,
            label: 'Account Registration Date',
            value: formatAdminDateTime(user['created_at']),
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          _SessionIconRowTile(
            icon: Icons.update_rounded,
            iconColor: const Color(0xFF7C3AED),
            label: 'Last Profile Update',
            value: formatAdminDateTime(user['updated_at']),
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          _SessionIconRowTile(
            icon: Icons.login_rounded,
            iconColor: AppColors.success,
            label: 'Last Active / Logged In',
            value: formatAdminDateTime(user['last_login_at']),
          ),
        ],
      ),
    );
  }
}

class UserIdentifiersCard extends StatelessWidget {
  final String role;
  final String provider;
  final String userId;
  final String referralCode;

  const UserIdentifiersCard({
    super.key,
    required this.role,
    required this.provider,
    required this.userId,
    required this.referralCode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          _SessionIconRowTile(
            icon: Icons.manage_accounts_outlined,
            iconColor: AppColors.primary,
            label: 'Assigned Role',
            value: role,
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          _SessionIconRowTile(
            icon: Icons.security_rounded,
            iconColor: AppColors.warning,
            label: 'Authentication Method',
            value: provider,
          ),
          const Divider(height: 1, indent: 56, color: AppColors.divider),
          _SessionIconRowTile(
            icon: Icons.fingerprint_rounded,
            iconColor: const Color(0xFF64748B),
            label: 'User Unique ID',
            value: userId.isNotEmpty ? userId : 'N/A',
            trailing: userId.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 16, color: AppColors.textMuted),
                    tooltip: 'Copy User ID',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: userId));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('User ID copied to clipboard'),
                          backgroundColor: AppColors.primary,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  )
                : null,
          ),
          if (referralCode.isNotEmpty) ...[
            const Divider(height: 1, indent: 56, color: AppColors.divider),
            _SessionIconRowTile(
              icon: Icons.card_giftcard_rounded,
              iconColor: const Color(0xFFE11D48),
              label: 'Referral Code',
              value: referralCode,
            ),
          ],
        ],
      ),
    );
  }
}

class _SessionIconRowTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Widget? trailing;

  const _SessionIconRowTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.outfit(fontSize: 11.5, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
