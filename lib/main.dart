import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/services/cacheService.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/splashPage.dart';
import 'package:app/features/customer/screens/mainPage.dart' as customer;
import 'package:app/features/admin/dashboard/screens/mainPage.dart' as admin;
import 'package:app/features/delivery/dashboard/screens/deliveryDashboardPage.dart' as delivery;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  await CacheService.init();
  setupDependencies();
  await appProviderContainer.read(authRepositoryProvider).init();

  runApp(
    UncontrolledProviderScope(
      container: appProviderContainer,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dovan',
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.mouse,
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.trackpad,
        },
      ),
      theme: AppTheme.light,
      home: const SplashPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  @override
  void initState() {
    super.initState();
    _prewarmStats();
  }

  void _prewarmStats() {
    try {
      final authRepo = ref.read(authRepositoryProvider);
      if (authRepo.isLoggedIn) {
        authRepo.syncCurrentUser();
        ref.read(userRepositoryProvider).fetchStats(authRepo.authHeaders);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: ref.read(authRepositoryProvider).authStateNotifier,
      builder: (context, user, _) {
        final role = (user?['role'] ?? 'customer').toString().toLowerCase();

        if (role == 'admin') {
          return const admin.MainPage();
        }

        if (role == 'delivery_man' || role.contains('delivery')) {
          return const delivery.DeliveryDashboardPage();
        }

        return const customer.MainPage();
      },
    );
  }
}
