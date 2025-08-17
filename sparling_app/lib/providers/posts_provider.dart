import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Post> _posts = [];
  bool _isLoading = false;
  String? _error;
  Map<String, String> _filters = {};

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, String> get filters => _filters;

  // Load posts with optional filters
  Future<void> loadPosts({Map<String, String>? filters}) async {
    _setLoading(true);
    _clearError();
    
    try {
      if (filters != null) {
        _filters = Map.from(filters);
      }
      
      final posts = await _apiService.getPosts(filters: _filters);
      _posts = posts;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Create a new post
  Future<bool> createPost(Map<String, dynamic> postData) async {
    _setLoading(true);
    _clearError();
    
    try {
      final newPost = await _apiService.createPost(postData);
      _posts.insert(0, newPost); // Add to beginning of list
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update filters and reload posts
  Future<void> updateFilters(Map<String, String> newFilters) async {
    _filters = Map.from(newFilters);
    await loadPosts();
  }

  // Clear filters
  Future<void> clearFilters() async {
    _filters.clear();
    await loadPosts();
  }

  // Get posts by specific filter
  List<Post> getPostsByFilter(String filterKey, String filterValue) {
    return _posts.where((post) {
      switch (filterKey) {
        case 'weight_class':
          return post.weightClass == filterValue;
        case 'level':
          return post.level == filterValue;
        case 'sex':
          return post.sex == filterValue;
        case 'location_code':
          return post.locationCode == filterValue;
        default:
          return false;
      }
    }).toList();
  }

  // Get posts by user
  List<Post> getPostsByUser(int userId) {
    return _posts.where((post) => post.userId == userId).toList();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}
