import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/glass_card.dart';
import 'signup_view.dart';
import 'forgot_password_view.dart';
import '../main_navigation.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      
      final success = await ref.read(authProvider.notifier).login(email, password);
      
      if (success && mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const MainNavigation(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // Show server side errors
    if (authState.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authState.errorMessage!),
            backgroundColor: LuminousTheme.error,
          ),
        );
        ref.read(authProvider.notifier).clearError();
      });
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background Glow System
          Container(
            color: const Color(0xFF0A0E19),
          ),
          // Floating Ambient Neon Purple Blob
          Positioned(
            top: -100,
            left: -100,
            width: 400,
            height: 400,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2A1B4D).withOpacity(0.5),
                backgroundBlendMode: BlendMode.screen,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120.0, sigmaY: 120.0),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          // Floating Ambient Dark Blue Blob
          Positioned(
            bottom: -100,
            right: -100,
            width: 450,
            height: 450,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1A2B3C).withOpacity(0.5),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120.0, sigmaY: 120.0),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          // Subtle Dot Grid overlay
          Opacity(
            opacity: 0.03,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage('https://www.transparenttextures.com/patterns/micro-carbon.png'),
                  repeat: ImageRepeat.repeat,
                ),
              ),
            ),
          ),
          // Scrollable Canvas
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Brand Wallet Logo
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: LuminousTheme.primary,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: LuminousTheme.primaryGlow,
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet,
                        color: LuminousTheme.onPrimary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'FinSight',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: LuminousTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'INSTITUTIONAL WEALTH MANAGEMENT',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: LuminousTheme.onSurfaceVariant,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Glassmorphic Card
                    GlassCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome Back',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Enter your credentials to access your portfolio.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 24),

                            // Email Address Field
                            Text(
                              'Email Address',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: GoogleFonts.plusJakartaSans(color: LuminousTheme.onBackground),
                              decoration: const InputDecoration(
                                hintText: 'rayyan@finsight.com',
                                prefixIcon: Icon(Icons.mail_outline, color: LuminousTheme.secondaryText),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email.';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                  return 'Please enter a valid email.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Password Field
                            Text(
                              'Password',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: GoogleFonts.plusJakartaSans(color: LuminousTheme.onBackground),
                              decoration: InputDecoration(
                                hintText: '••••••••••••',
                                prefixIcon: const Icon(Icons.lock_outline, color: LuminousTheme.secondaryText),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    color: LuminousTheme.secondaryText,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your password.';
                                }
                                if (value.length < 6) {
                                  return 'Password must be at least 6 characters.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Remember Me & Forgot Password
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        activeColor: LuminousTheme.primary,
                                        checkColor: LuminousTheme.onPrimary,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                        side: BorderSide(color: Colors.white.withOpacity(0.2)),
                                        onChanged: (val) {
                                          setState(() {
                                            _rememberMe = val ?? false;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Remember me',
                                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                        color: LuminousTheme.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const ForgotPasswordView()),
                                    );
                                  },
                                  child: Text(
                                    'Forgot Password?',
                                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      color: LuminousTheme.primaryFixedDim,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // CTA Primary Button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: LuminousTheme.primary,
                                  foregroundColor: LuminousTheme.onPrimary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                ).copyWith(
                                  elevation: ButtonStyleButton.allOrNull(0.0),
                                ),
                                onPressed: authState.isLoading ? null : _submitForm,
                                child: authState.isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation<Color>(LuminousTheme.onPrimary),
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Login to Dashboard',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(Icons.arrow_forward, size: 18),
                                        ],
                                      ),
                              ),
                            ),

                            // Divider lines
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Text(
                                    'OR CONTINUE WITH',
                                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      fontSize: 10,
                                      letterSpacing: 1.2,
                                      color: LuminousTheme.outline.withOpacity(0.6),
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Social login grid
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: LuminousTheme.onBackground,
                                      side: BorderSide(color: Colors.white.withOpacity(0.05)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      backgroundColor: LuminousTheme.surfaceMedium.withOpacity(0.4),
                                    ),
                                    onPressed: () {},
                                    icon: Image.network(
                                      'https://lh3.googleusercontent.com/aida-public/AB6AXuDAC46LjmaFGqBMspGbjpmTfm5oqXGCeACvffF-84nzba3AhoxY4s-8HhBrCaAAUWSeMr4dh8wZf6KoSa6_hGD-iXOb4e6_yAOf5SCUXlJz6-7Ygy-16WhNklGAXdNfz6qY9KKyejcn9E39uiBjtqh4_H8a1kkfehaY9OnWCDd61XXd7_UEhfz3htllIuFVDnZlTA-CU9Qnuzz2Mr8WKLONVgpsMz3PqzecqXbT6Nc1ARswVokYDY2lR0H-ugOEyc0Yq1Q2CE8E-aFT',
                                      width: 20,
                                      height: 20,
                                    ),
                                    label: Text(
                                      'Google',
                                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: LuminousTheme.onBackground,
                                      side: BorderSide(color: Colors.white.withOpacity(0.05)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      backgroundColor: LuminousTheme.surfaceMedium.withOpacity(0.4),
                                    ),
                                    onPressed: () {},
                                    icon: const Icon(Icons.apple, size: 22),
                                    label: Text(
                                      'Apple ID',
                                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                    // Link to register
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const SignupView()),
                        );
                      },
                      child: RichText(
                        text: TextSpan(
                          text: 'New to FinSight? ',
                          style: GoogleFonts.plusJakartaSans(color: LuminousTheme.secondaryText, fontSize: 14),
                          children: const [
                            TextSpan(
                              text: 'Create an account',
                              style: TextStyle(
                                color: LuminousTheme.primary,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
