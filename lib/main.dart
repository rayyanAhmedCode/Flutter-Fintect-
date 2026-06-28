import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/auth/login_view.dart';
import 'views/main_navigation.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0A0E19),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(
    const ProviderScope(
      child: FinSightApp(),
    ),
  );
}

class FinSightApp extends StatelessWidget {
  const FinSightApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinSight',
      debugShowCheckedModeBanner: false,
      theme: LuminousTheme.darkTheme,
      home: const AuthSessionGate(),
    );
  }
}

// Session Gate that manages landing redirects depending on active token validations
class AuthSessionGate extends ConsumerWidget {
  const AuthSessionGate({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    // If session is verifying, show a high-fidelity brand splash screen
    if (authState.isLoading && authState.user == null) {
      return const SplashLoaderScreen();
    }

    // Direct routing dependent on verification result
    if (authState.isAuthenticated) {
      return const MainNavigation();
    } else {
      return const LoginView();
    }
  }
}

// Premium branding splash loading screen
class SplashLoaderScreen extends StatelessWidget {
  const SplashLoaderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E19),
      body: Stack(
        children: [
          // Floating Glow Bubble
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: MediaQuery.of(context).size.width * 0.1,
            width: 300,
            height: 300,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2A1B4D).withOpacity(0.4),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Brand Wallet Logo with pulsing neon shadow
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: LuminousTheme.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: LuminousTheme.primaryGlow,
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    color: LuminousTheme.onPrimary,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'FinSight',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: LuminousTheme.primary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'INSTITUTIONAL WEALTH',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: LuminousTheme.secondaryText.withOpacity(0.5),
                    letterSpacing: 2.5,
                  ),
                ),
                const SizedBox(height: 48),
                const SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(LuminousTheme.primary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
