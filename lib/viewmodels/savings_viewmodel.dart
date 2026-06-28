import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/savings_goal.dart';
import '../services/api_service.dart';
import 'auth_viewmodel.dart';
import 'notification_viewmodel.dart';

class SavingsState {
  final List<SavingsGoal> goals;
  final bool isLoading;
  final String? errorMessage;

  SavingsState({
    this.goals = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  SavingsState copyWith({
    List<SavingsGoal>? goals,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SavingsState(
      goals: goals ?? this.goals,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SavingsNotifier extends StateNotifier<SavingsState> {
  final ApiService _apiService;
  final Ref _ref;

  SavingsNotifier(this._apiService, this._ref) : super(SavingsState()) {
    fetchGoals();
  }

  Future<void> fetchGoals() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await _apiService.getSavingsGoals();
      state = state.copyWith(goals: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<bool> addGoal(String title, double target, double initialSaved, DateTime deadline) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _apiService.createSavingsGoal(title, target, initialSaved, deadline);
      await fetchGoals();
      
      // Sync notifications in case a milestone alert was triggered
      _ref.read(notificationProvider.notifier).fetchNotifications();
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> depositToGoal(int id, double newSavedAmount) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _apiService.updateSavingsGoal(id, savedAmount: newSavedAmount);
      await fetchGoals();
      
      // Sync notifications in case goal completed
      _ref.read(notificationProvider.notifier).fetchNotifications();
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> deleteGoal(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _apiService.deleteSavingsGoal(id);
      await fetchGoals();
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

final savingsProvider = StateNotifierProvider<SavingsNotifier, SavingsState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return SavingsNotifier(apiService, ref);
});
