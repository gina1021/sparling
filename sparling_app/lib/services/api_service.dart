import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/post.dart';
import '../models/conversation.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5001/api';
  
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _accessToken;
  String? _refreshToken;

  // Initialize tokens from storage
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
    _refreshToken = prefs.getString('refresh_token');
  }

  // Save tokens to storage
  Future<void> _saveTokens(String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', accessToken);
    await prefs.setString('refresh_token', refreshToken);
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  // Clear tokens from storage
  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    _accessToken = null;
    _refreshToken = null;
  }

  // Get headers with authentication
  Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (includeAuth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    
    return headers;
  }

  // Handle HTTP response
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      final error = json.decode(response.body);
      throw ApiException(
        message: error['error'] ?? 'An error occurred',
        statusCode: response.statusCode,
      );
    }
  }

  // Authentication endpoints
  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: _getHeaders(includeAuth: false),
        body: json.encode(userData),
      );
      
      return _handleResponse(response);
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Connection refused')) {
        throw ApiException(
          message: 'Unable to connect to server. Please check your internet connection and try again.',
          statusCode: 0,
        );
      }
      throw ApiException(
        message: 'Registration failed: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: _getHeaders(includeAuth: false),
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );
      
      final data = _handleResponse(response);
      
      // Save tokens
      await _saveTokens(data['access_token'], data['refresh_token']);
      
      return data;
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Connection refused')) {
        throw ApiException(
          message: 'Unable to connect to server. Please check your internet connection and try again.',
          statusCode: 0,
        );
      }
      throw ApiException(
        message: 'Login failed: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  Future<String> refreshToken() async {
    if (_refreshToken == null) {
      throw ApiException(message: 'No refresh token available');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/refresh'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_refreshToken',
      },
    );
    
    final data = _handleResponse(response);
    
    // Update access token
    await _saveTokens(data['access_token'], _refreshToken!);
    
    return data['access_token'];
  }

  // Posts endpoints
  Future<List<Post>> getPosts({Map<String, String>? filters}) async {
    final queryParams = filters?.entries
        .where((entry) => entry.value.isNotEmpty)
        .map((entry) => '${entry.key}=${Uri.encodeComponent(entry.value)}')
        .join('&');
    
    final url = queryParams != null 
        ? '$baseUrl/posts/?$queryParams'
        : '$baseUrl/posts/';
    
    final response = await http.get(
      Uri.parse(url),
      headers: _getHeaders(),
    );
    
    final data = _handleResponse(response);
    return (data['posts'] as List)
        .map((json) => Post.fromJson(json))
        .toList();
  }

  Future<Post> createPost(Map<String, dynamic> postData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/posts/'),
      headers: _getHeaders(),
      body: json.encode(postData),
    );
    
    final data = _handleResponse(response);
    return Post.fromJson(data['post']);
  }

  // Users endpoints
  Future<User> updateProfile(int userId, Map<String, dynamic> profileData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/$userId'),
      headers: _getHeaders(),
      body: json.encode(profileData),
    );
    
    final data = _handleResponse(response);
    return User.fromJson(data['user']);
  }

  // Conversations endpoints
  Future<List<Conversation>> getConversations() async {
    final response = await http.get(
      Uri.parse('$baseUrl/boxers/conversations'),
      headers: _getHeaders(),
    );
    
    final data = _handleResponse(response);
    return (data['conversations'] as List)
        .map((json) => Conversation.fromJson(json))
        .toList();
  }

  Future<Conversation> createConversation({String? title}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/boxers/conversations'),
      headers: _getHeaders(),
      body: json.encode({'title': title ?? 'New Conversation'}),
    );
    
    final data = _handleResponse(response);
    return Conversation.fromJson(data['conversation']);
  }

  Future<Message> createMessage(int conversationId, String content, {String role = 'user'}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/boxers/conversations/$conversationId/messages'),
      headers: _getHeaders(),
      body: json.encode({
        'content': content,
        'role': role,
      }),
    );
    
    final data = _handleResponse(response);
    return Message.fromJson(data['message_data']);
  }

  // Health check
  Future<Map<String, dynamic>> healthCheck() async {
    final response = await http.get(
      Uri.parse('http://localhost:5001/health'),
      headers: _getHeaders(includeAuth: false),
    );
    
    return _handleResponse(response);
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, this.statusCode});

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}
