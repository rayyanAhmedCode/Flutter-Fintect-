import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme.dart';
import 'dashboard/dashboard_view.dart';
import 'analytics/analytics_view.dart';
import 'budgets/budgets_view.dart';
import 'savings/savings_view.dart';
import 'profile/profile_view.dart';
import 'transactions/add_transaction_view.dart';
import '../viewmodels/notification_viewmodel.dart';

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardView(),
    const AnalyticsView(),
    const BudgetsView(),
    const SavingsView(),
    const ProfileView(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showAddTransactionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) => const AddTransactionView(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notificationCount = ref.watch(notificationProvider).notifications.length;

    return Scaffold(
      extendBody: true, // Let screens draw underneath the floating bottom navigation bar
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 40.0, sigmaY: 40.0),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.92,
                  constraints: const BoxConstraints(maxWidth: 420),
                  height: 68,
                  decoration: BoxDecoration(
                    color: LuminousTheme.surfaceMedium.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(999),
                    border: LuminousTheme.glassBorder,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 40,
                        spreadRadius: -10,
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // Home Icon Tab
                      _buildNavItem(
                        index: 0,
                        icon: Icons.home,
                        label: 'Home',
                        isActive: _selectedIndex == 0,
                      ),
                      // Analytics Tab
                      _buildNavItem(
                        index: 1,
                        icon: Icons.bar_chart,
                        label: 'Stats',
                        isActive: _selectedIndex == 1,
                      ),
                      // Quick Add button (electric lime action floater)
                      GestureDetector(
                        onTap: _showAddTransactionModal,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: LuminousTheme.primary,
                            shape: BoxShape.circle,
                            boxShadow: LuminousTheme.primaryGlow,
                          ),
                          child: const Icon(
                            Icons.add,
                            color: LuminousTheme.onPrimary,
                            size: 28,
                          ),
                        ),
                      ),
                      // Budgets & Savings Tab
                      _buildNavItem(
                        index: 2,
                        icon: Icons.pie_chart,
                        label: 'Budgets',
                        isActive: _selectedIndex == 2,
                      ),
                      // Goals Tab
                      _buildNavItem(
                        index: 3,
                        icon: Icons.donut_large,
                        label: 'Goals',
                        isActive: _selectedIndex == 3,
                      ),
                      // Profile Tab
                      _buildNavItem(
                        index: 4,
                        icon: Icons.person_outline,
                        label: 'Profile',
                        isActive: _selectedIndex == 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: isActive ? const EdgeInsets.all(8.0) : EdgeInsets.zero,
          decoration: isActive
              ? const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                )
              : null,
          child: Icon(
            icon,
            size: isActive ? 22 : 24,
            color: isActive ? LuminousTheme.surfaceBase : LuminousTheme.secondaryText,
          ),
        ),
      ),
    );
  }
}
