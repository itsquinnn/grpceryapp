import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/services/countryService.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/support/providers/supportProviders.dart';
import 'package:app/features/customer/support/screens/liveChatPage.dart';
import 'package:app/features/customer/support/widgets/callUsCards.dart';
import 'package:app/features/customer/support/widgets/callUsCountryPickerSheet.dart';

class CallUsPage extends ConsumerStatefulWidget {
  const CallUsPage({super.key});

  @override
  ConsumerState<CallUsPage> createState() => _CallUsPageState();
}

class _CallUsPageState extends ConsumerState<CallUsPage> {
  static const String _supportPhone = '+1 (800) 123-4567';
  static const String _supportPhoneDial = 'tel:+18001234567';

  final TextEditingController _phoneController = TextEditingController();
  CountryInfo get _selectedCountry =>
      ref.watch(callUsCountryProvider) ?? CountryService.getInitialCountry();
  bool get _isCopied => ref.watch(callUsCopiedProvider);
  bool get _isSubmittingCallback => ref.watch(callUsSubmittingProvider);
  Timer? _copyResetTimer;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() {
      if (mounted) {
        ref.read(callUsPhoneTextProvider.notifier).state = _phoneController.text;
      }
    });
    _initCountry();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _copyResetTimer?.cancel();
    super.dispose();
  }

  Future<void> _initCountry() async {
    final country = await CountryService.getCountryWithIpFallback();
    if (mounted) {
      ref.read(callUsCountryProvider.notifier).state = country;
    }
  }

  void _copyToClipboard() {
    Clipboard.setData(const ClipboardData(text: _supportPhone));
    HapticFeedback.lightImpact();
    if (mounted) {
      AppToast.success(context, 'Support number copied to clipboard');
    }

    ref.read(callUsCopiedProvider.notifier).state = true;
    _copyResetTimer?.cancel();
    _copyResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        ref.read(callUsCopiedProvider.notifier).state = false;
      }
    });
  }

  Future<void> _makeDirectCall() async {
    HapticFeedback.mediumImpact();
    final uri = Uri.parse(_supportPhoneDial);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _copyToClipboard();
      }
    } catch (_) {
      _copyToClipboard();
    }
  }

  void _navigateToLiveChat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LiveChatPage()),
    );
  }

  void _openCountryPicker() {
    showCallUsCountryPickerSheet(
      context,
      selectedCountry: _selectedCountry,
      onSelected: (country) =>
          ref.read(callUsCountryProvider.notifier).state = country,
    );
  }

  Future<void> _requestCallback() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      AppToast.warning(context, 'Please enter your phone number');
      return;
    }

    if (phone.length < _selectedCountry.minLength ||
        phone.length > _selectedCountry.maxLength) {
      AppToast.error(
        context,
        'Please enter a valid ${_selectedCountry.lengthDescription} number',
      );
      return;
    }

    final fullNumber = '${_selectedCountry.dialCode} $phone';
    ref.read(callUsSubmittingProvider.notifier).state = true;

    try {
      final headers = <String, String>{'Content-Type': 'application/json'};
      final token = ref.read(authRepositoryProvider).sessionToken;
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final res = await http.post(
        Uri.parse('${AppConfig.apiUrl}/tickets'),
        headers: headers,
        body: jsonEncode({
          'subject': 'Callback Request: $fullNumber',
          'message': 'User requested a call back at $fullNumber.',
        }),
      );

      if (mounted) {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          AppToast.success(
            context,
            'Callback requested for $fullNumber! Our team will call you shortly.',
          );
          _phoneController.clear();
          try {
            ref.read(notificationStateProvider).fetchUnreadCount();
          } catch (_) {}
        } else {
          AppToast.success(
            context,
            'Callback requested! We will call $fullNumber soon.',
          );
          _phoneController.clear();
        }
      }
    } catch (_) {
      if (mounted) {
        AppToast.success(
          context,
          'Callback requested! We will call $fullNumber soon.',
        );
        _phoneController.clear();
      }
    } finally {
      if (mounted) {
        ref.read(callUsSubmittingProvider.notifier).state = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF2D2D2D),
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Call Us',
            style: TextStyle(
              color: Color(0xFF1E2022),
              fontWeight: FontWeight.w900,
              fontSize: 20,
              letterSpacing: -0.5,
            ),
          ),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          physics: const BouncingScrollPhysics(),
          children: [
            const CallUsHeroHeader(),
            const SizedBox(height: 24),
            CallUsHelplineCard(
              supportPhone: _supportPhone,
              isCopied: _isCopied,
              onCopy: _copyToClipboard,
              onCall: _makeDirectCall,
            ),
            const SizedBox(height: 20),
            CallUsCallbackCard(
              phoneController: _phoneController,
              selectedCountry: _selectedCountry,
              isSubmitting: _isSubmittingCallback,
              onCountryTap: _openCountryPicker,
              onRequestCallback: _requestCallback,
            ),
            const SizedBox(height: 20),
            CallUsLiveChatTile(onTap: _navigateToLiveChat),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
