import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state daftar post.
class PostProvider extends ChangeNotifier {
  final ApiService _apiService;

  PostProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // State
  List<Post> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getter
  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _posts.isEmpty && !_isLoading && !hasError;

  /// Memuat daftar post dari API.
  Future<void> fetchPosts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _posts = await _apiService.getPosts();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _posts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh data post.
  Future<void> refresh() async {
    await fetchPosts();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}