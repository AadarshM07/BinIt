import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/constants.dart';

class User {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final bool isSponsor;
  final DateTime? dateJoined;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.isSponsor,
    this.dateJoined,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0, // Add null safety check with default value
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? json['name'] ?? '', // Support both formats
      lastName: json['last_name'] ?? '',
      isSponsor: json['is_sponsor'] ?? false,
      dateJoined: json['date_joined'] != null 
          ? DateTime.parse(json['date_joined'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'is_sponsor': isSponsor,
      'date_joined': dateJoined?.toIso8601String(),
    };
  }

  String get fullName => '$firstName $lastName'.trim();
}

class AuthResponse {
  final bool success;
  final String? token;
  final User? user;
  final String message;
  final Map<String, dynamic>? errors;

  AuthResponse({
    required this.success,
    this.token,
    this.user,
    required this.message,
    this.errors,
  });

  factory AuthResponse.success({
    required String token,
    required User user,
    String message = 'Login successful',
  }) {
    return AuthResponse(
      success: true,
      token: token,
      user: user,
      message: message,
    );
  }

  factory AuthResponse.error({
    required String message,
    Map<String, dynamic>? errors,
  }) {
    return AuthResponse(
      success: false,
      message: message,
      errors: errors,
    );
  }
}

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  String? _currentToken;

  User? get currentUser => _currentUser;
  String? get currentToken => _currentToken;
  bool get isLoggedIn => _currentToken != null && _currentUser != null;

  /// Initialize the auth service by loading saved user data
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      final userJson = prefs.getString(_userKey);

      if (token != null && userJson != null) {
        _currentToken = token;
        final userData = json.decode(userJson);
        _currentUser = User.fromJson(userData);
      }
    } catch (e) {
      print('Error initializing auth service: $e');
      await clearAuthData();
    }
  }

  /// Login volunteer
  Future<AuthResponse> loginVolunteer({
    required String username,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$apiURL/user/login/volunteer/');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      final responseData = json.decode(response.body);
      if (response.statusCode == 200) {
        final token = responseData['token'] as String;
        final userData = responseData['user'] as Map<String, dynamic>;
        final user = User.fromJson(userData);
        final message = responseData['message'] ?? 'Login successful';

        // Save auth data
        await _saveAuthData(token, user);

        return AuthResponse.success(
          token: token,
          user: user,
          message: message,
        );
      } else if (response.statusCode == 403) {
        return AuthResponse.error(
          message: responseData['error'] ?? 'Access forbidden',
        );
      } else if (response.statusCode == 400) {
        return AuthResponse.error(
          message: 'Invalid credentials',
          errors: responseData,
        );
      } else {
        return AuthResponse.error(
          message: 'Login failed. Please try again.',
        );
      }
    } catch (e) {
      print('Login error: $e');
      return AuthResponse.error(
        message: 'Network error. Please check your connection.',
      );
    }
  }

  /// Register volunteer
Future<AuthResponse> registerVolunteer({
  required String email,
  required String password,
  required String confirmPassword,
  required String username,
  required String phoneNumber,
}) async {
  try {
    // Print the request for debugging
    print('Registration request for: $username, $email');
    
    final url = Uri.parse('$apiURL/user/register/volunteer/');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'email': email,
        'password': password,
        'password_confirm': confirmPassword,
        'username': username,
        'phone_number': phoneNumber
      }),
    );
    
    // Print response for debugging
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    // Handle empty response
    if (response.body.isEmpty) {
      if (response.statusCode == 201) {
        // Handle success with empty body
        final user = User(
          id: 0,
          username: username,
          email: email,
          firstName: '',
          lastName: '',
          isSponsor: false,
        );
        
        // Generate a temporary token or handle accordingly
        final token = "temp_token_${DateTime.now().millisecondsSinceEpoch}";
        
        // Save auth data
        await _saveAuthData(token, user);
        
        return AuthResponse.success(
          token: token,
          user: user,
          message: 'Registration successful',
        );
      }
      
      return AuthResponse.error(
        message: 'Empty response with status: ${response.statusCode}',
      );
    }

    // Parse JSON with error handling
    Map<String, dynamic> responseData;
    try {
      responseData = json.decode(response.body);
    } catch (e) {
      print('JSON parse error: $e');
      return AuthResponse.error(
        message: 'Failed to parse server response',
      );
    }

    if (response.statusCode == 201) {
      try {
        // Extract token - provide default if missing
        final token = responseData['token'] as String? ?? 
            "temp_token_${DateTime.now().millisecondsSinceEpoch}";
            
        // Extract user data with type safety
        final userData = responseData['user'] as Map<String, dynamic>? ?? {};
        
        // Create custom user object from available data
        final user = User(
          id: 0, // Default ID since it may not be in the response
          username: username,
          email: email,
          firstName: userData['name'] ?? '',
          lastName: '',
          isSponsor: false,
        );
        
        final message = responseData['message'] ?? 'Registration successful';

        // Save auth data
        await _saveAuthData(token, user);

        return AuthResponse.success(
          token: token,
          user: user,
          message: message,
        );
      } catch (e) {
        print('Success response processing error: $e');
        return AuthResponse.error(
          message: 'Error processing registration data: $e',
        );
      }
    } else if (response.statusCode == 400) {
      // Handle validation errors
      String errorMessage = 'Registration failed';
      Map<String, dynamic>? errors;

      if (responseData is Map<String, dynamic>) {
        errors = responseData;
        
        // Try to extract a meaningful error message
        if (responseData.containsKey('email')) {
          errorMessage = 'Email already exists or is invalid';
        } else if (responseData.containsKey('username')) {
          errorMessage = 'Username already taken';
        } else if (responseData.containsKey('password')) {
          errorMessage = 'Password is too weak';
        } else if (responseData.containsKey('non_field_errors')) {
          errorMessage = responseData['non_field_errors'][0];
        }
      }

      return AuthResponse.error(
        message: errorMessage,
        errors: errors,
      );
    } else {
      return AuthResponse.error(
        message: 'Registration failed. Please try again.',
        errors: responseData is Map<String, dynamic> ? responseData : null,
      );
    }
  } catch (e) {
    print('Registration error: $e');
    return AuthResponse.error(
      message: 'Registration failed: $e',
    );
  }
}

  /// Logout user
  Future<void> logout() async {
    try {
      // Optionally call logout endpoint on server
      if (_currentToken != null) {
        final url = Uri.parse('$apiURL/user/logout/');
        await http.post(
          url,
          headers: {
            'Authorization': 'Token $_currentToken',
            'Content-Type': 'application/json',
          },
        );
      }
    } catch (e) {
      print('Logout API error: $e');
    } finally {
      await clearAuthData();
    }
  }

  /// Clear all auth data
  Future<void> clearAuthData() async {
    _currentUser = null;
    _currentToken = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  /// Save auth data to local storage
  Future<void> _saveAuthData(String token, User user) async {
    _currentToken = token;
    _currentUser = user;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, json.encode(user.toJson()));
  }

  /// Get authorization headers for API calls
  Map<String, String> getAuthHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };

    if (_currentToken != null) {
      headers['Authorization'] = 'Token $_currentToken';
    }

    return headers;
  }

  /// Check if token is still valid by making a test API call
  Future<bool> validateToken() async {
    if (_currentToken == null) return false;

    try {
      final url = Uri.parse('$apiURL/user/profile/');
      final response = await http.get(
        url,
        headers: getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        await clearAuthData();
        return false;
      }
    } catch (e) {
      print('Token validation error: $e');
      return false;
    }
  }

  /// Update user profile
  Future<AuthResponse> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
  }) async {
    if (_currentToken == null) {
      return AuthResponse.error(message: 'Not authenticated');
    }

    try {
      final url = Uri.parse('$apiURL/user/profile/update/');
      final body = <String, dynamic>{};
      
      if (firstName != null) body['first_name'] = firstName;
      if (lastName != null) body['last_name'] = lastName;
      if (email != null) body['email'] = email;

      final response = await http.patch(
        url,
        headers: getAuthHeaders(),
        body: json.encode(body),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final userData = responseData['user'] as Map<String, dynamic>;
        final updatedUser = User.fromJson(userData);
        
        // Update local user data
        await _saveAuthData(_currentToken!, updatedUser);

        return AuthResponse.success(
          token: _currentToken!,
          user: updatedUser,
          message: 'Profile updated successfully',
        );
      } else {
        return AuthResponse.error(
          message: 'Failed to update profile',
          errors: responseData,
        );
      }
    } catch (e) {
      print('Profile update error: $e');
      return AuthResponse.error(
        message: 'Network error. Please check your connection.',
      );
    }
  }

  /// Change password
  Future<AuthResponse> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentToken == null) {
      return AuthResponse.error(message: 'Not authenticated');
    }

    try {
      final url = Uri.parse('$apiURL/user/change-password/');
      final response = await http.post(
        url,
        headers: getAuthHeaders(),
        body: json.encode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return AuthResponse.success(
          token: _currentToken!,
          user: _currentUser!,
          message: responseData['message'] ?? 'Password changed successfully',
        );
      } else {
        return AuthResponse.error(
          message: responseData['error'] ?? 'Failed to change password',
          errors: responseData,
        );
      }
    } catch (e) {
      print('Change password error: $e');
      return AuthResponse.error(
        message: 'Network error. Please check your connection.',
      );
    }
  }

  /// Forgot password
  Future<AuthResponse> forgotPassword({required String email}) async {
    try {
      final url = Uri.parse('$apiURL/user/forgot-password/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return AuthResponse.success(
          token: '',
          user: User(
            id: 0,
            username: '',
            email: email,
            firstName: '',
            lastName: '',
            isSponsor: false,
          ),
          message: responseData['message'] ?? 'Password reset email sent',
        );
      } else {
        return AuthResponse.error(
          message: responseData['error'] ?? 'Failed to send reset email',
          errors: responseData,
        );
      }
    } catch (e) {
      print('Forgot password error: $e');
      return AuthResponse.error(
        message: 'Network error. Please check your connection.',
      );
    }
  }
}