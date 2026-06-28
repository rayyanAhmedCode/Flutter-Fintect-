import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import 'auth_viewmodel.dart';
import 'budget_viewmodel.dart';
import 'analytics_viewmodel.dart';
import 'notification_viewmodel.dart';

class TransactionState {
  final List<Transaction> transactions;
  final bool isLoading;
  final String? errorMessage;
  final String? filterType;
  final String? filterCategory;
  final String? searchQuery;

  TransactionState({
    this.transactions = const [],
    this.isLoading = false,
    this.errorMessage,
    this.filterType,
    this.filterCategory,
    this.searchQuery,
  });

  TransactionState copyWith({
    List<Transaction>? transactions,
    bool? isLoading,
    String? errorMessage,
    String? filterType,
    String? filterCategory,
    String? searchQuery,
    bool clearType = false,
    bool clearCategory = false,
    bool clearError = false,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      filterType: clearType ? null : (filterType ?? this.filterType),
      filterCategory: clearCategory ? null : (filterCategory ?? this.filterCategory),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  final ApiService _apiService;
  final Ref _ref;

  TransactionNotifier(this._apiService, this._ref) : super(TransactionState()) {
    // Fetch initial transactions when initialized
    fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final txs = await _apiService.getTransactions(
        type: state.filterType,
        category: state.filterCategory,
        search: state.searchQuery,
      );
      state = state.copyWith(transactions: txs, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void setTypeFilter(String? type) {
    if (type == null) {
      state = state.copyWith(clearType: true);
    } else {
      state = state.copyWith(filterType: type);
    }
    fetchTransactions();
  }

  void setCategoryFilter(String? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(filterCategory: category);
    }
    fetchTransactions();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query.isEmpty ? null : query);
    fetchTransactions();
  }

  Future<bool> addTransaction({
    required String type,
    required double amount,
    required String category,
    required String notes,
    required DateTime date,
    required String paymentMethod,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _apiService.createTransaction(
        type: type,
        amount: amount,
        category: category,
        notes: notes,
        date: date,
        paymentMethod: paymentMethod,
      );
      
      // Fetch fresh transactions list
      await fetchTransactions();
      
      // Auto-synchronize affected state providers
      _syncAllState();
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> deleteTransaction(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _apiService.deleteTransaction(id);
      
      // Fetch fresh transactions list
      await fetchTransactions();
      
      // Auto-synchronize affected state providers
      _syncAllState();
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  // Helper to trigger refreshes on budgets, summaries, analytics, and notification tray
  void _syncAllState() {
    _ref.read(budgetProvider.notifier).fetchBudgets();
    _ref.read(analyticsProvider.notifier).loadDashboardAnalytics();
    _ref.read(notificationProvider.notifier).fetchNotifications();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final transactionProvider = StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return TransactionNotifier(apiService, ref);
});
