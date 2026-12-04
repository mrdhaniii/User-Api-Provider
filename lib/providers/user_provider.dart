import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state user dengan caching sederhana.
class UserProvider extends ChangeNotifier {
  final ApiService _apiService;

  UserProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // State
  List<User> _users = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDataLoaded = false;

  // Getter
  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _users.isEmpty && !_isLoading && !hasError;
  bool get isDataLoaded => _isDataLoaded;

  /// Memuat daftar user dari API.
  /// Jika data sudah dimuat dan [forceRefresh] bernilai false,
  /// data akan diambil dari cache tanpa request ulang ke API.
  Future<void> fetchUsers({bool forceRefresh = false}) async {
    if (_isDataLoaded && !forceRefresh) {
      debugPrint('UserProvider: Menggunakan data dari cache.');
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _apiService.getUsers();
      _errorMessage = null;
      _isDataLoaded = true;
    } catch (e) {
      _errorMessage = e.toString();
      _users = [];
      _isDataLoaded = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memaksa memuat ulang data dari API (mengabaikan cache).
  Future<void> forceRefresh() async {
    await fetchUsers(forceRefresh: true);
  }

  /// Refresh data user.
  Future<void> refresh() async {
    await forceRefresh();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}