import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/analytics_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../auth/login_view.dart';

class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<ProfileView> {
  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

  bool _pushNotifications = true;
  bool _biometricLock = false;

  void _showEditProfileModal(String name, double currentIncome) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditProfileSheet(initialName: name, currentIncome: currentIncome),
    );
  }

  void _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginView()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final income = user?.monthlyIncome ?? 0.00;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20.0, 60.0, 20.0, 120.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'My Profile',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Manage your wealth profile and security options',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: LuminousTheme.secondaryText,
              ),
            ),
            const SizedBox(height: 32),

            // Profile Core details card
            GlassCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: LuminousTheme.primary, width: 2),
                          image: const DecorationImage(
                            image: NetworkImage(
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuB6MQO0edwM1vveVEQa4qiGdwHLbrQBvx4sYozLjEZjyJvgUMhvkGjlqFOhS1hsUXzQUy9c5HQ44_EjgOSS1cFVEnnqvSOLBIHeBe5jXdXM3jhcYWEYTHJZYCL9QZc8DZfSHBhzN_6dhatEB2WlgaK8soG5P3xeWc9Bs9IdEfZbpTj4Yo3d0Xfx574K3mff5azsOzw2BiBAks3HjL9lPzk29XcuCeDaqhs5fgiAa0gpHNjRq5IfVf4s71zbMkECaOuwWDTxmSTSHvtI',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Investor',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              user?.email ?? 'investor@finsight.com',
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: LuminousTheme.secondaryText.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: LuminousTheme.primary,
                          side: const BorderSide(color: LuminousTheme.primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        onPressed: () => _showEditProfileModal(user?.name ?? '', income),
                        child: Text(
                          'Edit',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(height: 1, color: Colors.white.withOpacity(0.08)),
                  const SizedBox(height: 20),
                  // Income display
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.monetization_on_outlined, color: LuminousTheme.primary),
                          const SizedBox(width: 10),
                          Text(
                            'Monthly Income',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              color: LuminousTheme.secondaryText,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _currencyFormat.format(income),
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: LuminousTheme.success,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Settings toggles list
            Text(
              'Application Settings',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      'Push Notifications',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    subtitle: Text(
                      'Receive budget alerts & milestones',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: LuminousTheme.secondaryText.withOpacity(0.5),
                        fontSize: 11,
                      ),
                    ),
                    value: _pushNotifications,
                    activeColor: LuminousTheme.primary,
                    onChanged: (val) {
                      setState(() {
                        _pushNotifications = val;
                      });
                    },
                  ),
                  const Divider(color: Colors.white10),
                  SwitchListTile(
                    title: Text(
                      'Biometric Security Lock',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    subtitle: Text(
                      'FaceID or fingerprint authentication',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: LuminousTheme.secondaryText.withOpacity(0.5),
                        fontSize: 11,
                      ),
                    ),
                    value: _biometricLock,
                    activeColor: LuminousTheme.primary,
                    onChanged: (val) {
                      setState(() {
                        _biometricLock = val;
                      });
                    },
                  ),
                  const Divider(color: Colors.white10),
                  ListTile(
                    title: Text(
                      'Developer Details',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: LuminousTheme.secondaryText),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Logout CTA Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LuminousTheme.error.withOpacity(0.1),
                  foregroundColor: LuminousTheme.error,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ).copyWith(
                  side: ButtonStyleButton.allOrNull(
                    const BorderSide(color: LuminousTheme.error),
                  ),
                ),
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: Text(
                  'Log Out Session',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Edit profile sheet modal
class EditProfileSheet extends ConsumerStatefulWidget {
  final String initialName;
  final double currentIncome;

  const EditProfileSheet({
    Key? key,
    required this.initialName,
    required this.currentIncome,
  }) : super(key: key);

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _incomeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName;
    _incomeController.text = widget.currentIncome.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final income = double.parse(_incomeController.text.trim());

      final success = await ref.read(authProvider.notifier).updateProfile(name, income);

      if (success && mounted) {
        // Force refresh analytics cards with new income numbers
        ref.read(analyticsProvider.notifier).loadDashboardAnalytics();
        
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile information updated successfully.'),
            backgroundColor: LuminousTheme.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider).isLoading;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        decoration: BoxDecoration(
          color: LuminousTheme.surfaceBase.withOpacity(0.9),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.1), width: 1.5),
          ),
        ),
        padding: EdgeInsets.fromLTRB(20, 24, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edit Portfolio Profile',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: LuminousTheme.secondaryText),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Name Field
              Text('Display Name', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                style: GoogleFonts.plusJakartaSans(color: Colors.white),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline, color: LuminousTheme.secondaryText),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Income Field
              Text('Monthly Income (\$)', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _incomeController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.attach_money, color: LuminousTheme.primary, size: 28),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter monthly income.';
                  }
                  final limitVal = double.tryParse(value);
                  if (limitVal == null || limitVal < 0) {
                    return 'Please enter a valid amount.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LuminousTheme.primary,
                    foregroundColor: LuminousTheme.onPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(LuminousTheme.onPrimary),
                          ),
                        )
                      : Text(
                          'Save Settings',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
