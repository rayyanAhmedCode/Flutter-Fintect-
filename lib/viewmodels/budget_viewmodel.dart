import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/budget.dart';
import '../services/api_service.dart';
import 'auth_viewmodel.dart';
import 'analytics_viewmodel.dart';

class BudgetState {
  final List<Budget> budgets;
  final bool isLoading;
  final String? errorMessage;
  final String activeMonth; // Format: YYYY-MM

  BudgetState({
    this.budgets = const [],
    this.isLoading = false,
    this.errorMessage,
    required this.activeMonth,
  });

  BudgetState copyWith({
    List<Budget>? budgets,
    bool? isLoading,
    String? errorMessage,
    String? activeMonth,
    bool clearError = false,
  }) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeMonth: activeMonth ?? this.activeMonth,
    );
  }
}

class BudgetNotifier extends StateNotifier<BudgetState> {
  final ApiService _apiService;
  final Ref _ref;

  BudgetNotifier(this._apiService, this._ref)
      : super(BudgetState(
          activeMonth: DateTime.now().toIso8601String().substring(0, 7),
        )) {
    fetchBudgets();
  }

  Future<void> fetchBudgets() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await _apiService.getBudgets(month: state.activeMonth);
      state = state.copyWith(budgets: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void changeMonth(String month) {
    state = state.copyWith(activeMonth: month);
    fetchBudgets();
  }

  Future<bool> setBudgetLimit(String category, double limit) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _apiService.setBudget(category, limit, month: state.activeMonth);
      await fetchBudgets();
      
      // Auto-update dashboard analytics
      _ref.read(analyticsProvider.notifier).loadDashboardAnalytics();
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return BudgetNotifier(apiService, ref);
});
