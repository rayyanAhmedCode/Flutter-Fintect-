import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../models/transaction.dart';
import '../models/budget.dart';
import '../models/savings_goal.dart';
import '../models/notification.dart';

class ApiService {
  static const String _tokenKey = 'jwt_auth_token';
  String? _cachedToken;

  // Dynamically resolve base URL depending on runtime environment
  String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }
    try {
      if (Platform.isAndroid) {
        // 10.0.2.2 points to host localhost in Android Emulator loops
        return 'http://10.0.2.2:5000/api';
      }
    } catch (e) {
      // In case Platform check is unsupported on some targets
    }
    return 'http://localhost:5000/api';
  }

  // Retrieve JWT token, checking local cache first then SharedPreferences
  Future<String?> getToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString(_tokenKey);
    return _cachedToken;
  }

  // Persist JWT token in cache and preferences
  Future<void> saveToken(String token) async {
    _cachedToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Discard stored credentials on logout
  Future<void> clearToken() async {
    _cachedToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Common wrapper to attach JWT header and execute outgoing requests
  Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // --- Authentication ---

  Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      final token = data['token'] as String;
      await saveToken(token);
      return User.fromJson(data['user']);
    } else {
      throw Exception(data['message'] ?? 'Authentication failed.');
    }
  }

  Future<User> register(String name, String email, String password, double monthlyIncome) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'monthly_income': monthlyIncome,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 201 && data['success'] == true) {
      final token = data['token'] as String;
      await saveToken(token);
      return User.fromJson(data['user']);
    } else {
      throw Exception(data['message'] ?? 'Registration failed.');
    }
  }

  Future<User?> tryAutoLogin() async {
    final token = await getToken();
    if (token == null) return null;

    try {
      final headers = await _headers();
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return User.fromJson(data['user']);
      } else {
        await clearToken(); // Token is expired or invalid
        return null;
      }
    } catch (_) {
      return null; // Connection issue, fail silently to keep offline state
    }
  }

  Future<User> updateProfile(String name, double monthlyIncome) async {
    final headers = await _headers();
    final response = await http.put(
      Uri.parse('$baseUrl/auth/me'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'monthly_income': monthlyIncome,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return User.fromJson(data['user']);
    } else {
      throw Exception(data['message'] ?? 'Failed to update profile.');
    }
  }

  Future<void> logout() async {
    try {
      final headers = await _headers();
      await http.post(Uri.parse('$baseUrl/auth/logout'), headers: headers);
    } catch (_) {}
    await clearToken();
  }

  // --- Transactions ---

  Future<List<Transaction>> getTransactions({String? type, String? category, String? search}) async {
    final headers = await _headers();
    
    // Construct query parameters
    final queryParams = <String, String>{};
    if (type != null) queryParams['type'] = type;
    if (category != null) queryParams['category'] = category;
    if (search != null) queryParams['search'] = search;

    final uri = Uri.parse('$baseUrl/transactions').replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
    
    final response = await http.get(uri, headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final list = data['transactions'] as List;
      return list.map((item) => Transaction.fromJson(item)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to retrieve transactions.');
    }
  }

  Future<Transaction> createTransaction({
    required String type,
    required double amount,
    required String category,
    required String notes,
    required DateTime date,
    required String paymentMethod,
  }) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('$baseUrl/transactions'),
      headers: headers,
      body: jsonEncode({
        'type': type,
        'amount': amount,
        'category': category,
        'notes': notes,
        'date': date.toIso8601String(),
        'payment_method': paymentMethod,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 201 && data['success'] == true) {
      return Transaction.fromJson(data['transaction']);
    } else {
      throw Exception(data['message'] ?? 'Failed to save transaction.');
    }
  }

  Future<void> deleteTransaction(int id) async {
    final headers = await _headers();
    final response = await http.delete(
      Uri.parse('$baseUrl/transactions/$id'),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to delete transaction.');
    }
  }

  // --- Budgets ---

  Future<List<Budget>> getBudgets({String? month}) async {
    final headers = await _headers();
    final uri = Uri.parse('$baseUrl/budgets').replace(
      queryParameters: month != null ? {'month': month} : null
    );

    final response = await http.get(uri, headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final list = data['budgets'] as List;
      return list.map((item) => Budget.fromJson(item)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to retrieve budgets.');
    }
  }

  Future<Budget> setBudget(String category, double limit, {String? month}) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('$baseUrl/budgets'),
      headers: headers,
      body: jsonEncode({
        'category': category,
        'budget_limit': limit,
        if (month != null) 'month': month,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return Budget.fromJson(data['budget']);
    } else {
      throw Exception(data['message'] ?? 'Failed to update budget.');
    }
  }

  // --- Savings Goals ---

  Future<List<SavingsGoal>> getSavingsGoals() async {
    final headers = await _headers();
    final response = await http.get(Uri.parse('$baseUrl/savings'), headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final list = data['goals'] as List;
      return list.map((item) => SavingsGoal.fromJson(item)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to retrieve savings goals.');
    }
  }

  Future<SavingsGoal> createSavingsGoal(String title, double target, double saved, DateTime deadline) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('$baseUrl/savings'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'target_amount': target,
        'saved_amount': saved,
        'deadline': deadline.toIso8601String().substring(0, 10),
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 201 && data['success'] == true) {
      return SavingsGoal.fromJson(data['goal']);
    } else {
      throw Exception(data['message'] ?? 'Failed to save savings goal.');
    }
  }

  Future<SavingsGoal> updateSavingsGoal(int id, {double? savedAmount, String? title, double? targetAmount, DateTime? deadline}) async {
    final headers = await _headers();
    final response = await http.put(
      Uri.parse('$baseUrl/savings/$id'),
      headers: headers,
      body: jsonEncode({
        if (savedAmount != null) 'saved_amount': savedAmount,
        if (title != null) 'title': title,
        if (targetAmount != null) 'target_amount': targetAmount,
        if (deadline != null) 'deadline': deadline.toIso8601String().substring(0, 10),
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return SavingsGoal.fromJson(data['goal']);
    } else {
      throw Exception(data['message'] ?? 'Failed to update savings goal.');
    }
  }

  Future<void> deleteSavingsGoal(int id) async {
    final headers = await _headers();
    final response = await http.delete(
      Uri.parse('$baseUrl/savings/$id'),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to delete savings goal.');
    }
  }

  // --- Notifications ---

  Future<List<AppNotification>> getNotifications() async {
    final headers = await _headers();
    final response = await http.get(Uri.parse('$baseUrl/notifications'), headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final list = data['notifications'] as List;
      return list.map((item) => AppNotification.fromJson(item)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to retrieve notifications.');
    }
  }

  Future<void> dismissNotification(int id) async {
    final headers = await _headers();
    final response = await http.delete(
      Uri.parse('$baseUrl/notifications/$id'),
      headers: headers,
    );

    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Failed to dismiss notification.');
    }
  }

  // --- Analytics ---

  Future<Map<String, dynamic>> getAnalyticsSummary() async {
    final headers = await _headers();
    final response = await http.get(Uri.parse('$baseUrl/analytics/summary'), headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['summary'] as Map<String, dynamic>;
    } else {
      throw Exception(data['message'] ?? 'Failed to retrieve analytics summary.');
    }
  }

  Future<List<dynamic>> getCategoryAnalytics({String? month}) async {
    final headers = await _headers();
    final uri = Uri.parse('$baseUrl/analytics/categories').replace(
      queryParameters: month != null ? {'month': month} : null
    );

    final response = await http.get(uri, headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['categories'] as List<dynamic>;
    } else {
      throw Exception(data['message'] ?? 'Failed to retrieve category analytics.');
    }
  }

  Future<List<dynamic>> getMonthlyVelocity() async {
    final headers = await _headers();
    final response = await http.get(Uri.parse('$baseUrl/analytics/monthly'), headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['history'] as List<dynamic>;
    } else {
      throw Exception(data['message'] ?? 'Failed to retrieve monthly velocity stats.');
    }
  }
}
