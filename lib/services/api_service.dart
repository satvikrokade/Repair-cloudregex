import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class ApiService {
  static const String baseUrl = 'https://repair.cloudregex.com/api';
  
  // Status notifier to let UI know if backend is reachable
  static final ValueNotifier<bool> isOnline = ValueNotifier<bool>(true);
  
  static String? _token;
  static Map<String, dynamic>? _currentUser;

  // Retrieve persisted token & user details
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    final userJson = prefs.getString('current_user');
    if (userJson != null) {
      try {
        _currentUser = json.decode(userJson);
      } catch (_) {}
    }
  }

  static String? get token => _token;
  static Map<String, dynamic>? get currentUser => _currentUser;

  static Map<String, String> _headers() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // Helper to handle requests and manage online/offline status
  static Future<http.Response> _wrapRequest(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 5));
      isOnline.value = true;
      return response;
    } catch (e) {
      isOnline.value = false;
      rethrow;
    }
  }

  // ── Authentication ────────────────────────────────────────────────────────
  static Future<bool> login(String username, String password) async {
    try {
      final url = Uri.parse('$baseUrl/auth/login');
      final response = await _wrapRequest(() => http.post(
        url,
        headers: _headers(),
        body: json.encode({
          'username': username,
          'password': password,
        }),
      ));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = json.decode(response.body);
        _token = body['token'] ?? body['data']?['token'];
        _currentUser = body['user'] ?? body['data']?['user'] ?? {
          'name': 'Admin User',
          'mobile_number': username,
          'email': 'admin@admin.com',
        };

        final prefs = await SharedPreferences.getInstance();
        if (_token != null) await prefs.setString('auth_token', _token!);
        if (_currentUser != null) await prefs.setString('current_user', json.encode(_currentUser));
        return true;
      }
      return false;
    } catch (_) {
      // In offline/mock mode, allow login with any valid dummy details
      if (username.length >= 4 && password.isNotEmpty) {
        _token = "offline_token_mock";
        _currentUser = {
          'name': 'Offline Admin',
          'mobile_number': username,
          'email': 'offline@admin.com',
        };
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        await prefs.setString('current_user', json.encode(_currentUser));
        return true;
      }
      return false;
    }
  }

  static Future<bool> register({
    required String name,
    required String mobileNumber,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/auth/register');
      final response = await _wrapRequest(() => http.post(
        url,
        headers: _headers(),
        body: json.encode({
          'name': name,
          'mobile_number': mobileNumber,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      ));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = json.decode(response.body);
        _token = body['token'] ?? body['data']?['token'];
        _currentUser = body['user'] ?? body['data']?['user'] ?? {
          'name': name,
          'mobile_number': mobileNumber,
        };

        final prefs = await SharedPreferences.getInstance();
        if (_token != null) await prefs.setString('auth_token', _token!);
        if (_currentUser != null) await prefs.setString('current_user', json.encode(_currentUser));
        return true;
      }
      return false;
    } catch (_) {
      // Fallback
      _token = "offline_token_mock";
      _currentUser = {
        'name': name,
        'mobile_number': mobileNumber,
        'email': '$name@offline.com'.toLowerCase().replaceAll(' ', ''),
      };
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('current_user', json.encode(_currentUser));
      return true;
    }
  }

  static Future<void> logout() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('current_user');
  }

  static bool get isAuthenticated => _token != null;

  // ── Repairs CRUD ──────────────────────────────────────────────────────────
  static Future<List<Repair>> getRepairs() async {
    try {
      final url = Uri.parse('$baseUrl/repairs');
      final response = await _wrapRequest(() => http.get(url, headers: _headers()));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data is List ? data : (data['data'] ?? []);
        final parsed = list.map((item) => Repair.fromJson(item)).toList();
        
        AppData.allRepairs.clear();
        AppData.allRepairs.addAll(parsed);

        // Cache to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_repairs', json.encode(list));
        
        return parsed;
      }
    } catch (_) {}
    
    // Offline Cache/Mock fallback
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('cached_repairs');
    if (cached != null) {
      final List list = json.decode(cached);
      final parsed = list.map((item) => Repair.fromJson(item)).toList();
      AppData.allRepairs.clear();
      AppData.allRepairs.addAll(parsed);
      return parsed;
    }
    return List.from(AppData.allRepairs);
  }

  static Future<Repair?> createRepair(Repair repair) async {
    try {
      final url = Uri.parse('$baseUrl/repairs');
      final response = await _wrapRequest(() => http.post(
        url,
        headers: _headers(),
        body: json.encode(repair.toJson()),
      ));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return Repair.fromJson(data['data'] ?? data);
      }
    } catch (_) {}
    return repair; // Offline fallback
  }

  static Future<Repair?> updateRepair(Repair repair) async {
    try {
      final url = Uri.parse('$baseUrl/repairs/${repair.id}');
      final response = await _wrapRequest(() => http.put(
        url,
        headers: _headers(),
        body: json.encode(repair.toJson()),
      ));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Repair.fromJson(data['data'] ?? data);
      }
    } catch (_) {}
    return repair; // Offline fallback
  }

  static Future<bool> deleteRepair(String id) async {
    try {
      final url = Uri.parse('$baseUrl/repairs/$id');
      final response = await _wrapRequest(() => http.delete(url, headers: _headers()));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {}
    return true; // Offline fallback
  }

  // ── Employees CRUD ────────────────────────────────────────────────────────
  static Future<List<AppEmployee>> getEmployees() async {
    try {
      final url = Uri.parse('$baseUrl/employees');
      final response = await _wrapRequest(() => http.get(url, headers: _headers()));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data is List ? data : (data['data'] ?? []);
        final parsed = list.map((item) => AppEmployee.fromJson(item)).toList();
        
        AppStore.employees.clear();
        AppStore.employees.addAll(parsed);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_employees', json.encode(list));
        
        return parsed;
      }
    } catch (_) {}
    
    // Offline Cache/Mock fallback
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('cached_employees');
    if (cached != null) {
      final List list = json.decode(cached);
      final parsed = list.map((item) => AppEmployee.fromJson(item)).toList();
      AppStore.employees.clear();
      AppStore.employees.addAll(parsed);
      return parsed;
    }
    return List.from(AppStore.employees);
  }

  static Future<AppEmployee?> createEmployee(AppEmployee employee) async {
    try {
      final url = Uri.parse('$baseUrl/employees');
      final response = await _wrapRequest(() => http.post(
        url,
        headers: _headers(),
        body: json.encode(employee.toJson()),
      ));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return AppEmployee.fromJson(data['data'] ?? data);
      }
    } catch (_) {}
    return employee;
  }

  static Future<AppEmployee?> updateEmployee(String oldName, AppEmployee employee) async {
    try {
      final url = Uri.parse('$baseUrl/employees/$oldName');
      final response = await _wrapRequest(() => http.put(
        url,
        headers: _headers(),
        body: json.encode(employee.toJson()),
      ));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return AppEmployee.fromJson(data['data'] ?? data);
      }
    } catch (_) {}
    return employee;
  }

  static Future<bool> deleteEmployee(String name) async {
    try {
      final url = Uri.parse('$baseUrl/employees/$name');
      final response = await _wrapRequest(() => http.delete(url, headers: _headers()));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {}
    return true;
  }

  // ── Customers CRUD ────────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getCustomers() async {
    try {
      final url = Uri.parse('$baseUrl/customers');
      final response = await _wrapRequest(() => http.get(url, headers: _headers()));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data is List ? data : (data['data'] ?? []);
        final parsed = list.map((item) => Map<String, dynamic>.from(item)).toList();
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_customers', json.encode(parsed));
        
        return parsed;
      }
    } catch (_) {}
    
    // Offline Cache/Mock fallback
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('cached_customers');
    if (cached != null) {
      final List list = json.decode(cached);
      return list.map((item) => Map<String, dynamic>.from(item)).toList();
    }
    return [
      {'name': 'RANI', 'email': null, 'phone': '8899471083', 'pending': 44, 'done': 101},
      {'name': 'Vivek Tanksale', 'email': null, 'phone': '8899891577', 'pending': 0, 'done': 2},
      {'name': 'anu prasad', 'email': null, 'phone': '7769040445', 'pending': 0, 'done': 0},
      {'name': 'SANTOSH', 'email': null, 'phone': '9209205283', 'pending': 0, 'done': 1},
      {'name': 'BHOGE', 'email': null, 'phone': '9970618404', 'pending': 0, 'done': 1},
      {'name': 'DIPAK K KALE', 'email': null, 'phone': '9960705007', 'pending': 0, 'done': 1},
      {'name': 'SHREE ENTERPRISES', 'email': 'info@shree.com', 'phone': '9876543210', 'pending': 1, 'done': 2},
      {'name': 'Randhir G', 'email': null, 'phone': '9876543211', 'pending': 0, 'done': 2},
    ];
  }

  static Future<Map<String, dynamic>?> createCustomer(Map<String, dynamic> customer) async {
    try {
      final url = Uri.parse('$baseUrl/customers');
      final response = await _wrapRequest(() => http.post(
        url,
        headers: _headers(),
        body: json.encode(customer),
      ));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return Map<String, dynamic>.from(data['data'] ?? data);
      }
    } catch (_) {}
    return customer;
  }

  static Future<Map<String, dynamic>?> updateCustomer(String oldPhone, Map<String, dynamic> customer) async {
    try {
      final url = Uri.parse('$baseUrl/customers/$oldPhone');
      final response = await _wrapRequest(() => http.put(
        url,
        headers: _headers(),
        body: json.encode(customer),
      ));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Map<String, dynamic>.from(data['data'] ?? data);
      }
    } catch (_) {}
    return customer;
  }

  static Future<bool> deleteCustomer(String phone) async {
    try {
      final url = Uri.parse('$baseUrl/customers/$phone');
      final response = await _wrapRequest(() => http.delete(url, headers: _headers()));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {}
    return true;
  }

  // ── Database Backup ───────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getBackups() async {
    try {
      final url = Uri.parse('$baseUrl/backups');
      final response = await _wrapRequest(() => http.get(url, headers: _headers()));
      if (response.statusCode == 200) {
        final List list = json.decode(response.body);
        return list.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> triggerBackup() async {
    try {
      final url = Uri.parse('$baseUrl/backups/create');
      final response = await _wrapRequest(() => http.post(url, headers: _headers()));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }
}
