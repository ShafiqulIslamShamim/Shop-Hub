import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/config/app_constants.dart';
import 'package:shop_hub/core/theme/app_theme.dart';
import 'package:shop_hub/state/auth_controller.dart';
import 'package:shop_hub/ui/admin/admin_dashboard.dart';
import 'package:shop_hub/ui/splash_screen.dart';
import 'package:shop_hub/ui/user/user_home_screen.dart';

class MarketplaceApp extends ConsumerWidget {
  const MarketplaceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final profileState = ref.watch(currentUserProfileProvider);

    late final Widget home;
    if (authState.isLoading || authState.hasError) {
      home = const SplashScreen();
    } else if (authState.value == null) {
      // Guests can browse the catalog; actions prompt them to sign in.
      home = const UserHomeScreen(isGuest: true);
    } else if (profileState.isLoading ||
        profileState.hasError ||
        profileState.value == null) {
      home = const SplashScreen();
    } else {
      home = profileState.value!.isAdmin
          ? const AdminDashboard()
          : const UserHomeScreen();
    }

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: home,
    );
  }
}
