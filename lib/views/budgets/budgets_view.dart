import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';
import '../../viewmodels/budget_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/skeleton_loader.dart';

class BudgetsView extends ConsumerStatefulWidget {
  const BudgetsView({Key? key}) : super(key: key);

  @override
  ConsumerState<BudgetsView> createState() => _BudgetsViewState();
}

class _BudgetsViewState extends ConsumerState<BudgetsView> {
  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(budgetProvider.notifier).fetchBudgets();
    });
  }

  void _showSetLimitModal(String category, double currentLimit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SetBudgetLimitSheet(category: category, currentLimit: currentLimit),
    );
  }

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
      default:
        return Icons.folder_open_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(budgetProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20.0, 60.0, 20.0, 120.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Budget Limits',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Set boundaries to keep your cash flow healthy',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: LuminousTheme.secondaryText,
              ),
            ),
            const SizedBox(height: 32),

            // Active budgets lists
            state.isLoading
                ? Column(
                    children: List.generate(4, (index) => SkeletonLoader.listTileShimmer()),
                  )
                : state.budgets.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.budgets.length,
                        itemBuilder: (context, index) {
                          final budget = state.budgets[index];
                          final percent = budget.progress;
                          final isExceeded = budget.isOverBudget;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: GestureDetector(
                              onTap: () => _showSetLimitModal(budget.category, budget.budgetLimit),
                              child: GlassCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: LuminousTheme.surfaceHigh,
                                                borderRadius: BorderRadius.circular(12),
                                                border: LuminousTheme.glassBorder,
                                              ),
                                              child: Icon(
                                                _getCategoryIcon(budget.category),
                                                color: isExceeded ? LuminousTheme.error : LuminousTheme.primary,
                                                size: 20,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  budget.category,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                Text(
                                                  'Tap to adjust limits',
                                                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                    color: LuminousTheme.secondaryText.withOpacity(0.4),
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${_currencyFormat.format(budget.spentAmount)} / ${_currencyFormat.format(budget.budgetLimit)}',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: isExceeded ? LuminousTheme.error : Colors.white,
                                              ),
                                            ),
                                            Text(
                                              '${(percent * 100).toStringAsFixed(0)}% Used',
                                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                color: isExceeded
                                                    ? LuminousTheme.error
                                                    : LuminousTheme.secondaryText.withOpacity(0.6),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    // Progress bar
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: LinearProgressIndicator(
                                        value: percent.clamp(0.0, 1.0),
                                        minHeight: 8,
                                        backgroundColor: LuminousTheme.surfaceHigh,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          isExceeded ? LuminousTheme.error : LuminousTheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          children: [
            const Icon(Icons.pie_chart_outline_outlined, size: 48, color: LuminousTheme.secondaryText),
            const SizedBox(height: 12),
            Text(
              'No Budgets Set',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: LuminousTheme.secondaryText),
            ),
          ],
        ),
      ),
    );
  }
}

// Sheet modal dialog to configure bounds limits
class SetBudgetLimitSheet extends ConsumerStatefulWidget {
  final String category;
  final double currentLimit;

  const SetBudgetLimitSheet({
    Key? key,
    required this.category,
    required this.currentLimit,
  }) : super(key: key);

  @override
  ConsumerState<SetBudgetLimitSheet> createState() => _SetBudgetLimitSheetState();
}

class _SetBudgetLimitSheetState extends ConsumerState<SetBudgetLimitSheet> {
  final _formKey = GlobalKey<FormState>();
  final _limitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _limitController.text = widget.currentLimit.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final limit = double.parse(_limitController.text.trim());
      
      final success = await ref
          .read(budgetProvider.notifier)
          .setBudgetLimit(widget.category, limit);

      if (success && mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.category} limit updated to \$${limit.toStringAsFixed(0)}!'),
            backgroundColor: LuminousTheme.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(budgetProvider).isLoading;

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
                    'Configure Limit',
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
              const SizedBox(height: 12),
              Text(
                'Set the maximum amount you want to spend on "${widget.category}" category for this month.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Limit Input
              Text('Monthly Budget Limit (\$)', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _limitController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.attach_money, color: LuminousTheme.primary, size: 28),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a limit.';
                  }
                  final limitVal = double.tryParse(value);
                  if (limitVal == null || limitVal < 0) {
                    return 'Please enter a valid positive limit.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Action CTA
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
                          'Save Spending Limit',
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
