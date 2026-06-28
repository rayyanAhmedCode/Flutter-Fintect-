import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';
import '../../viewmodels/savings_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/skeleton_loader.dart';

class SavingsView extends ConsumerStatefulWidget {
  const SavingsView({Key? key}) : super(key: key);

  @override
  ConsumerState<SavingsView> createState() => _SavingsViewState();
}

class _SavingsViewState extends ConsumerState<SavingsView> {
  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(savingsProvider.notifier).fetchGoals();
    });
  }

  void _showAddGoalModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddSavingsGoalSheet(),
    );
  }

  void _showDepositModal(int id, String title, double currentSaved, double target) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DepositSavingsSheet(
        goalId: id,
        goalTitle: title,
        currentSaved: currentSaved,
        targetAmount: target,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(savingsProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20.0, 60.0, 20.0, 120.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row with floater Add button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Savings Goals',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Lock wealth away for custom targets',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: LuminousTheme.secondaryText,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: _showAddGoalModal,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: LuminousTheme.surfaceHigh,
                      shape: BoxShape.circle,
                      border: LuminousTheme.glassBorder,
                    ),
                    child: const Icon(Icons.add, color: LuminousTheme.primary, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Active Goals List
            state.isLoading
                ? Column(
                    children: List.generate(3, (index) => SkeletonLoader.listTileShimmer()),
                  )
                : state.goals.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.goals.length,
                        itemBuilder: (context, index) {
                          final goal = state.goals[index];
                          final percent = goal.progress;
                          final isAchieved = goal.isAchieved;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: GestureDetector(
                              onTap: () => _showDepositModal(
                                goal.id,
                                goal.title,
                                goal.savedAmount,
                                goal.targetAmount,
                              ),
                              child: GlassCard(
                                child: Row(
                                  children: [
                                    // 1. Circular Progress ring on left
                                    SizedBox(
                                      width: 64,
                                      height: 64,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          CircularProgressIndicator(
                                            value: percent.clamp(0.0, 1.0),
                                            strokeWidth: 6,
                                            backgroundColor: LuminousTheme.surfaceHigh,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              isAchieved ? LuminousTheme.success : LuminousTheme.primary,
                                            ),
                                          ),
                                          Center(
                                            child: Text(
                                              '${(percent * 100).toStringAsFixed(0)}%',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: isAchieved ? LuminousTheme.success : Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    // 2. Info details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            goal.title,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Target: ${_currencyFormat.format(goal.targetAmount)}',
                                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                              color: LuminousTheme.secondaryText.withOpacity(0.5),
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            'Deadline: ${DateFormat('MMM yyyy').format(goal.deadline)}',
                                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                              color: LuminousTheme.secondaryText.withOpacity(0.3),
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // 3. Current sum
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          _currencyFormat.format(goal.savedAmount),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: isAchieved ? LuminousTheme.success : LuminousTheme.primary,
                                          ),
                                        ),
                                        Text(
                                          isAchieved ? 'Achieved 🏆' : 'Saved',
                                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                            color: isAchieved
                                                ? LuminousTheme.success
                                                : LuminousTheme.secondaryText.withOpacity(0.6),
                                            fontSize: 11,
                                          ),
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
            const Icon(Icons.donut_large_outlined, size: 48, color: LuminousTheme.secondaryText),
            const SizedBox(height: 12),
            Text(
              'No Goals Configured',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: LuminousTheme.secondaryText.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 4),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LuminousTheme.surfaceHigh,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _showAddGoalModal,
              child: Text(
                'Add Your First Savings Goal',
                style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Modal overlay sheet to add custom savings funds to an existing goal
class DepositSavingsSheet extends ConsumerStatefulWidget {
  final int goalId;
  final String goalTitle;
  final double currentSaved;
  final double targetAmount;

  const DepositSavingsSheet({
    Key? key,
    required this.goalId,
    required this.goalTitle,
    required this.currentSaved,
    required this.targetAmount,
  }) : super(key: key);

  @override
  ConsumerState<DepositSavingsSheet> createState() => _DepositSavingsSheetState();
}

class _DepositSavingsSheetState extends ConsumerState<DepositSavingsSheet> {
  final _formKey = GlobalKey<FormState>();
  final _depositController = TextEditingController();

  @override
  void dispose() {
    _depositController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final depositAmount = double.parse(_depositController.text.trim());
      final newTotal = widget.currentSaved + depositAmount;

      final success = await ref
          .read(savingsProvider.notifier)
          .depositToGoal(widget.goalId, newTotal);

      if (success && mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deposited \$${depositAmount.toStringAsFixed(0)} towards ${widget.goalTitle}!'),
            backgroundColor: LuminousTheme.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(savingsProvider).isLoading;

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
                    'Add Savings Funds',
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
                'Grow your portfolio: deposit funds towards "${widget.goalTitle}".',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Deposit Input
              Text('Deposit Amount (\$)', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _depositController,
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
                    return 'Please enter deposit amount.';
                  }
                  final depVal = double.tryParse(value);
                  if (depVal == null || depVal <= 0) {
                    return 'Please enter a valid positive amount.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Action CTA
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LuminousTheme.error,
                        side: const BorderSide(color: LuminousTheme.error),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () async {
                        final success = await ref.read(savingsProvider.notifier).deleteGoal(widget.goalId);
                        if (success && mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Savings goal deleted.'), backgroundColor: LuminousTheme.error),
                          );
                        }
                      },
                      child: Text('Delete Goal', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LuminousTheme.primary,
                        foregroundColor: LuminousTheme.onPrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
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
                              'Confirm Deposit',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Sheet modal dialog to create a new savings goal
class AddSavingsGoalSheet extends ConsumerStatefulWidget {
  const AddSavingsGoalSheet({Key? key}) : super(key: key);

  @override
  ConsumerState<AddSavingsGoalSheet> createState() => _AddSavingsGoalSheetState();
}

class _AddSavingsGoalSheetState extends ConsumerState<AddSavingsGoalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController();
  final _savedController = TextEditingController();
  
  late DateTime _selectedDeadline;

  @override
  void initState() {
    super.initState();
    _selectedDeadline = DateTime.now().add(const Duration(days: 365)); // Default 1 year from now
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  void _presentDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: LuminousTheme.primary,
              onPrimary: LuminousTheme.onPrimary,
              surface: LuminousTheme.surfaceMedium,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDeadline = pickedDate;
      });
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final title = _titleController.text.trim();
      final target = double.parse(_targetController.text.trim());
      final saved = _savedController.text.isNotEmpty
          ? double.parse(_savedController.text.trim())
          : 0.00;

      final success = await ref
          .read(savingsProvider.notifier)
          .addGoal(title, target, saved, _selectedDeadline);

      if (success && mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Savings goal "$title" added successfully!'),
            backgroundColor: LuminousTheme.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(savingsProvider).isLoading;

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
        child: SingleChildScrollView(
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
                      'Create Savings Goal',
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
                const SizedBox(height: 20),

                // Title Input
                Text('Goal Title', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  style: GoogleFonts.plusJakartaSans(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'e.g., Tesla Model 3',
                    prefixIcon: Icon(Icons.flag_outlined, color: LuminousTheme.secondaryText),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a goal title.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Target and Starting Funds Row
                Row(
                  children: [
                    // Target
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Target Size (\$)', style: Theme.of(context).textTheme.labelLarge),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _targetController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
                            decoration: const InputDecoration(
                              hintText: '45000',
                              prefixIcon: Icon(Icons.attach_money, color: LuminousTheme.primary),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Required.';
                              }
                              final targetVal = double.tryParse(value);
                              if (targetVal == null || targetVal <= 0) {
                                return 'Must be positive.';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Starting Funds
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Starting Funds (\$)', style: Theme.of(context).textTheme.labelLarge),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _savedController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
                            decoration: const InputDecoration(
                              hintText: '0',
                              prefixIcon: Icon(Icons.attach_money, color: LuminousTheme.success),
                            ),
                            validator: (value) {
                              if (value != null && value.isNotEmpty) {
                                final savedVal = double.tryParse(value);
                                if (savedVal == null || savedVal < 0) {
                                  return 'Must be positive.';
                                }
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Deadline Picker
                Text('Target Deadline', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _presentDatePicker,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    decoration: BoxDecoration(
                      color: LuminousTheme.surfaceMedium,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 18, color: LuminousTheme.secondaryText),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            DateFormat('MMMM dd, yyyy').format(_selectedDeadline),
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Save CTA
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
                            'Launch Savings Goal',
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
      ),
    );
  }
}
