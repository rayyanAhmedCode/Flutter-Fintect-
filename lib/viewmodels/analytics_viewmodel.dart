import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import 'auth_viewmodel.dart';

class AnalyticsState {
  final Map<String, dynamic>? summary;
  final List<dynamic> categoryAnalytics;
  final List<dynamic> monthlyVelocity;
  final bool isLoading;
  final String? errorMessage;
  final String activeMonth;

  AnalyticsState({
    this.summary,
    this.categoryAnalytics = const [],
    this.monthlyVelocity = const [],
    this.isLoading = false,
    this.errorMessage,
    required this.activeMonth,
  });

  AnalyticsState copyWith({
    Map<String, dynamic>? summary,
    List<dynamic>? categoryAnalytics,
    List<dynamic>? monthlyVelocity,
    bool? isLoading,
    String? errorMessage,
    String? activeMonth,
    bool clearError = false,
  }) {
    return AnalyticsState(
      summary: summary ?? this.summary,
      categoryAnalytics: categoryAnalytics ?? this.categoryAnalytics,
      monthlyVelocity: monthlyVelocity ?? this.monthlyVelocity,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeMonth: activeMonth ?? this.activeMonth,
    );
  }
}

class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  final ApiService _apiService;

  AnalyticsNotifier(this._apiService)
      : super(AnalyticsState(
          activeMonth: DateTime.now().toIso8601String().substring(0, 7),
        )) {
    loadDashboardAnalytics();
  }

  Future<void> loadDashboardAnalytics() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final summary = await _apiService.getAnalyticsSummary();
      final categories = await _apiService.getCategoryAnalytics(month: state.activeMonth);
      final monthly = await _apiService.getMonthlyVelocity();

      state = state.copyWith(
        summary: summary,
        categoryAnalytics: categories,
        monthlyVelocity: monthly,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void changeMonth(String month) {
    state = state.copyWith(activeMonth: month);
    loadDashboardAnalytics();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final analyticsProvider = StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return AnalyticsNotifier(apiService);
});
