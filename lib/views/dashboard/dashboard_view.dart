import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../../viewmodels/analytics_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/skeleton_loader.dart';
import '../transactions/add_transaction_view.dart';
import '../transactions/transaction_detail_view.dart';
import '../notifications/notifications_center_view.dart';

class DashboardView extends ConsumerStatefulWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends ConsumerState<DashboardView> {
  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    // Proactively load fresh data on mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analyticsProvider.notifier).loadDashboardAnalytics();
      ref.read(transactionProvider.notifier).fetchTransactions();
    });
  }

  Future<void> _refreshData() async {
    await ref.read(analyticsProvider.notifier).loadDashboardAnalytics();
    await ref.read(transactionProvider.notifier).fetchTransactions();
  }

  void _showNotificationsCenter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const NotificationsCenterView(),
    );
  }

  void _showAddTransaction(String initialType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddTransactionView(initialType: initialType),
    );
  }

  // Returns standard Material icons based on category text
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'food':
        return Icons.restaurant_outlined;
      case 'transport':
        return Icons.directions_car_outlined;
      case 'housing':
        return Icons.home_work_outlined;
      case 'entertainment':
        return Icons.movie_outlined;
      case 'groceries':
        return Icons.local_grocery_store_outlined;
      case 'salary':
        return Icons.payments_outlined;
      case 'freelance':
        return Icons.work_outline;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final txState = ref.watch(transactionProvider);
    final analyticsState = ref.watch(analyticsProvider);

    final summary = analyticsState.summary;
    final balance = (summary?['total_balance'] as num?)?.toDouble() ?? 0.0;
    final income = (summary?['total_income'] as num?)?.toDouble() ?? 0.0;
    final expense = (summary?['total_expense'] as num?)?.toDouble() ?? 0.0;

    final accounts = summary?['accounts'] as List<dynamic>? ?? [];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshData,
        backgroundColor: LuminousTheme.surfaceLow,
        color: LuminousTheme.primary,
        edgeOffset: 100,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 120), // Clear floating bottom nav
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Header App Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 60.0, 20.0, 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // User Avatar
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: LuminousTheme.primary, width: 1.5),
                            image: const DecorationImage(
                              image: NetworkImage(
                                'https://lh3.googleusercontent.com/aida-public/AB6AXuB6MQO0edwM1vveVEQa4qiGdwHLbrQBvx4sYozLjEZjyJvgUMhvkGjlqFOhS1hsUXzQUy9c5HQ44_EjgOSS1cFVEnnqvSOLBIHeBe5jXdXM3jhcYWEYTHJZYCL9QZc8DZfSHBhzN_6dhatEB2WlgaK8soG5P3xeWc9Bs9IdEfZbpTj4Yo3d0Xfx574K3mff5azsOzw2BiBAks3HjL9lPzk29XcuCeDaqhs5fgiAa0gpHNjRq5IfVf4s71zbMkECaOuwWDTxmSTSHvtI',
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello ${user?.name ?? 'Investor'}',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            Text(
                              DateFormat('MMMM yyyy').format(DateTime.now()),
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: LuminousTheme.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Action Buttons (Search & Notifications)
                    Row(
                      children: [
                        _buildCircleActionButton(
                          icon: Icons.search,
                          onTap: () {},
                        ),
                        const SizedBox(width: 8),
                        _buildCircleActionButton(
                          icon: Icons.notifications_none,
                          onTap: _showNotificationsCenter,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. Hero Balance Card (Electric Lime)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: LuminousTheme.primary,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: LuminousTheme.primaryGlow,
                  ),
                  child: Stack(
                    children: [
                      // Subtle atmospheric design circle
                      Positioned(
                        top: -50,
                        right: -50,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      // Core details
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            Text(
                              'TOTAL BALANCE',
                              style: GoogleFonts.plusJakartaSans(
                                color: LuminousTheme.onPrimary.withOpacity(0.65),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            analyticsState.isLoading
                                ? const SkeletonLoader.rectangular(width: 180, height: 40)
                                : Text(
                                    _currencyFormat.format(balance),
                                    style: GoogleFonts.plusJakartaSans(
                                      color: LuminousTheme.onPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 38.0,
                                      letterSpacing: -1.0,
                                    ),
                                  ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: LuminousTheme.onPrimary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.trending_up, size: 14, color: LuminousTheme.onPrimary),
                                  const SizedBox(width: 4),
                                  Text(
                                    '+12.4%',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: LuminousTheme.onPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Divider line
                            Container(
                              height: 1,
                              color: LuminousTheme.onPrimary.withOpacity(0.08),
                            ),
                            const SizedBox(height: 20),
                            // Incomes vs Expenses
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildBalanceBreakdownItem(
                                  icon: Icons.arrow_downward,
                                  title: 'Total Income',
                                  amount: income,
                                  isLoading: analyticsState.isLoading,
                                ),
                                _buildBalanceBreakdownItem(
                                  icon: Icons.arrow_upward,
                                  title: 'Total Expenses',
                                  amount: expense,
                                  isLoading: analyticsState.isLoading,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 3. Sync Accounts Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildAccountCard(
                        bankName: accounts.isNotEmpty ? accounts[0]['name'] : 'Chase',
                        balance: accounts.isNotEmpty ? (accounts[0]['balance'] as num).toDouble() : (balance * 0.62),
                        syncTime: accounts.isNotEmpty ? accounts[0]['sync_time'] : '2 min ago',
                        icon: Icons.account_balance,
                        color: const Color(0xFF004A96),
                        isLoading: analyticsState.isLoading,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildAccountCard(
                        bankName: accounts.length > 1 ? accounts[1]['name'] : 'Wells Fargo',
                        balance: accounts.length > 1 ? (accounts[1]['balance'] as num).toDouble() : (balance * 0.38),
                        syncTime: accounts.length > 1 ? accounts[1]['sync_time'] : '10 min ago',
                        icon: Icons.payments,
                        color: const Color(0xFFD71E28),
                        isLoading: analyticsState.isLoading,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 4. Quick Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildQuickActionButton(
                        icon: Icons.add_circle,
                        label: 'Add Expense',
                        iconColor: LuminousTheme.primary,
                        onTap: () => _showAddTransaction('expense'),
                      ),
                      const SizedBox(width: 12),
                      _buildQuickActionButton(
                        icon: Icons.add_circle,
                        label: 'Add Income',
                        iconColor: LuminousTheme.success,
                        onTap: () => _showAddTransaction('income'),
                      ),
                      const SizedBox(width: 12),
                      _buildQuickActionButton(
                        icon: Icons.sync,
                        label: 'Sync All',
                        iconColor: LuminousTheme.secondaryText,
                        onTap: _refreshData,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // 5. Recent Transactions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transactions',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Today, ${DateFormat('MMM d').format(DateTime.now())}',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: LuminousTheme.secondaryText,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _currencyFormat.format(expense),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: LuminousTheme.error,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Scrollable transactions listing
              txState.isLoading
                  ? Column(
                      children: List.generate(3, (index) => SkeletonLoader.listTileShimmer()),
                    )
                  : txState.transactions.isEmpty
                      ? _buildEmptyState()
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: txState.transactions.take(5).length, // Show top 5 on dashboard
                            itemBuilder: (context, index) {
                              final tx = txState.transactions[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: GestureDetector(
                                  onTap: () {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) => TransactionDetailView(transaction: tx),
                                    );
                                  },
                                  child: GlassCard(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            // Category Icon Container
                                            Container(
                                              width: 48,
                                              height: 48,
                                              decoration: BoxDecoration(
                                                color: LuminousTheme.surfaceHigh,
                                                borderRadius: BorderRadius.circular(12),
                                                border: LuminousTheme.glassBorder,
                                              ),
                                              child: Icon(
                                                _getCategoryIcon(tx.category),
                                                color: tx.isIncome ? LuminousTheme.success : LuminousTheme.primary,
                                                size: 22,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  tx.notes.isNotEmpty ? tx.notes : tx.category,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontWeight: FontWeight.bold,
                                                    color: LuminousTheme.onBackground,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                Text(
                                                  tx.category,
                                                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                    color: LuminousTheme.secondaryText,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  '${tx.isIncome ? '+' : '-'}${_currencyFormat.format(tx.amount)}',
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    color: tx.isIncome ? LuminousTheme.success : Colors.white,
                                                  ),
                                                ),
                                                Text(
                                                  tx.paymentMethod,
                                                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                    color: LuminousTheme.secondaryText.withOpacity(0.6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.chevron_right,
                                              color: LuminousTheme.secondaryText,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircleActionButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: LuminousTheme.surfaceHighest.withOpacity(0.5),
          border: LuminousTheme.glassBorder,
        ),
        child: Icon(
          icon,
          color: LuminousTheme.onSurface,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildBalanceBreakdownItem({
    required IconData icon,
    required String title,
    required double amount,
    required bool isLoading,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: LuminousTheme.onPrimary.withOpacity(0.1),
          ),
          child: Icon(
            icon,
            size: 14,
            color: LuminousTheme.onPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isLoading
                ? const SkeletonLoader.rectangular(width: 70, height: 16)
                : Text(
                    _currencyFormat.format(amount),
                    style: GoogleFonts.plusJakartaSans(
                      color: LuminousTheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                color: LuminousTheme.onPrimary.withOpacity(0.6),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountCard({
    required String bankName,
    required double balance,
    required String syncTime,
    required IconData icon,
    required Color color,
    required bool isLoading,
  }) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuminousTheme.surfaceLow.withOpacity(0.65),
        borderRadius: BorderRadius.circular(24),
        border: LuminousTheme.glassBorder,
        boxShadow: LuminousTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                bankName,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              isLoading
                  ? const SkeletonLoader.rectangular(width: 80, height: 22)
                  : Text(
                      _currencyFormat.format(balance),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
              const SizedBox(height: 2),
              Text(
                'Synced $syncTime',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: LuminousTheme.secondaryText.withOpacity(0.5),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: LuminousTheme.surfaceHigh.withOpacity(0.6),
        foregroundColor: LuminousTheme.onBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        elevation: 0,
      ).copyWith(
        side: ButtonStyleButton.allOrNull(
          BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      onPressed: onTap,
      icon: Icon(icon, color: iconColor, size: 18),
      label: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: LuminousTheme.secondaryText.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No Transactions Yet',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: LuminousTheme.secondaryText.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your first expense or income above.',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: LuminousTheme.secondaryText.withOpacity(0.4),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
