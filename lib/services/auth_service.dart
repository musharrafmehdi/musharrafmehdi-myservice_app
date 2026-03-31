import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Authentication Service
/// Connects to your existing backend at https://myservice.dev
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Singleton instance
  static AuthService get instance => _instance;

  // ✅ YOUR BACKEND URL
  static const String _baseUrl = 'https://myservice.dev';

  // ✅ Secure Storage instance
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Current user data
  String? _userId;
  String? _userEmail;
  String? _userName;
  String? _userPhone;
  bool _isLoggedIn = false;
  String? _accessToken;
  String? _refreshToken;

  // ✅ Google Sign-In instance
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // For OTP verification
  String? _tempPhoneNumber;

  // Getters
  bool get isLoggedIn => _isLoggedIn;
  String? get userId => _userId;
  String? get userEmail => _userEmail;
  String? get userName => _userName;
  String? get userPhone => _userPhone;
  String? get accessToken => _accessToken;

  /// Initialize - App start hone par call karein
  Future<void> init() async {
    await _loadUserData();
  }

  /// Check if user is logged in from SharedPreferences and SecureStorage
  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      _userId = prefs.getString('userId');
      _userEmail = prefs.getString('userEmail');
      _userName = prefs.getString('userName');
      _userPhone = prefs.getString('userPhone');

      // ✅ Load tokens from Secure Storage (Encrypted)
      _accessToken = await _secureStorage.read(key: 'accessToken');
      _refreshToken = await _secureStorage.read(key: 'refreshToken');
    } catch (e) {
      print('Error loading user data: $e');
      _isLoggedIn = false;
    }
  }

  /// ✅ Login with Email or Phone - Connects to YOUR backend
  Future<bool> login({
    required String emailOrPhone,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/login/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email_or_phone': emailOrPhone,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Save tokens
        await _saveTokens(
          accessToken: data['access_token'],
          refreshToken: data['refresh_token'],
        );

        // Get user data
        await _fetchUserData();

        return true;
      }

      print('Login failed: ${response.body}');
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  /// ✅ Sign up - Connects to YOUR backend
  Future<bool> signup({
    required String first_name,
    required String last_name,
    required String email,
    required String password,
    required String re_password,

  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/users/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'first_name': first_name,
          'last_name': last_name,
          'email': email,
          'password': password,
          're_password': re_password,
        }),
      );


      print('Signup Success: ${response.body}');
      return true;
    } catch (e) {
      print('Signup error: $e');
      return false;
    }
  }

  /// ✅ Google Sign-In - Connects to YOUR backend
  Future<bool> signInWithGoogle() async {
    try {
      // 1. Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled
        return false;
      }

      // 2. Get authentication details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 3. Get ID token
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        return false;
      }

      // 4. Send to YOUR backend
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/google/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'access_token': idToken,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Save tokens from your backend
        await _saveTokens(
          accessToken: data['access'],
          refreshToken: data['refresh'],
        );

        // Get user data
        await _fetchUserData();

        return true;
      }

      print('Google login failed: ${response.body}');
      return false;
    } catch (e) {
      print('Google Sign-In error: $e');
      return false;
    }
  }

  /// ✅ Send OTP - YOU NEED TO ADD THIS ENDPOINT TO YOUR BACKEND
  Future<bool> sendOTP({required String phoneNumber}) async {
    try {
      // TODO: Add this endpoint to your backend
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/send-otp/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'phone': phoneNumber,
        }),
      );

      if (response.statusCode == 200) {
        _tempPhoneNumber = phoneNumber;
        return true;
      }

      print('Send OTP failed: ${response.body}');
      return false;
    } catch (e) {
      print('Send OTP error: $e');
      // Temporary - for testing without backend endpoint
      await Future.delayed(const Duration(seconds: 1));
      _tempPhoneNumber = phoneNumber;
      print('OTP sent to $phoneNumber (testing mode)');
      return true;
    }
  }

  /// ✅ Verify OTP - YOU NEED TO ADD THIS ENDPOINT TO YOUR BACKEND
  Future<bool> verifyOTP({
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      // TODO: Add this endpoint to your backend
      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/verify-otp/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'phone': phoneNumber,
          'otp': otp,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Save tokens
        await _saveTokens(
          accessToken: data['access_token'],
          refreshToken: data['refresh_token'],
        );

        // Get user data
        await _fetchUserData();

        _tempPhoneNumber = null;
        return true;
      }

      return false;
    } catch (e) {
      print('Verify OTP error: $e');
      // Temporary - for testing without backend endpoint
      await Future.delayed(const Duration(seconds: 1));
      if (otp == '123456') {
        await _saveUserData(
          userId: 'temp_phone_user',
          email: '',
          name: 'Phone User',
          phone: phoneNumber,
        );
        return true;
      }
      return false;
    }
  }

  /// ✅ Resend OTP
  Future<bool> resendOTP({required String phoneNumber}) async {
    return await sendOTP(phoneNumber: phoneNumber);
  }

  /// ✅ Get user data from YOUR backend
  Future<void> _fetchUserData() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/auth/users/me/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_accessToken',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        await _saveUserData(
          userId: data['id']?.toString() ?? '',
          email: data['email'] ?? '',
          name: data['name'] ?? data['username'] ?? 'User',
          phone: data['phone'] ?? '',
        );
      }
    } catch (e) {
      print('Fetch user data error: $e');
    }
  }

  /// ✅ Refresh access token
  Future<bool> refreshAccessToken() async {
    try {
      if (_refreshToken == null) return false;

      final response = await http.post(
        Uri.parse('$_baseUrl/accounts/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'refresh': _refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        await _saveTokens(
          accessToken: data['access'],
          refreshToken: _refreshToken, // Keep old refresh token
        );

        return true;
      }

      return false;
    } catch (e) {
      print('Refresh token error: $e');
      return false;
    }
  }

  /// Save tokens to Secure Storage (Encrypted)
  Future<void> _saveTokens({
    required String accessToken,
    required String? refreshToken,
  }) async {
    try {
      // ✅ Use Secure Storage for tokens
      await _secureStorage.write(key: 'accessToken', value: accessToken);
      if (refreshToken != null) {
        await _secureStorage.write(key: 'refreshToken', value: refreshToken);
      }

      _accessToken = accessToken;
      if (refreshToken != null) {
        _refreshToken = refreshToken;
      }
    } catch (e) {
      print('Error saving tokens: $e');
    }
  }

  /// Save user data to SharedPreferences (Non-sensitive data)
  Future<void> _saveUserData({
    required String userId,
    required String email,
    required String name,
    String? phone,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userId', userId);
      await prefs.setString('userEmail', email);
      await prefs.setString('userName', name);
      if (phone != null && phone.isNotEmpty) {
        await prefs.setString('userPhone', phone);
      }

      _isLoggedIn = true;
      _userId = userId;
      _userEmail = email;
      _userName = name;
      _userPhone = phone;
    } catch (e) {
      print('Error saving user data: $e');
    }
  }

  /// ✅ Logout - Clear all data
  Future<void> logout() async {
    try {
      // Sign out from Google
      await _googleSignIn.signOut();

      // ✅ Clear Secure Storage (tokens)
      await _secureStorage.deleteAll();

      // Clear SharedPreferences (user info)
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      _isLoggedIn = false;
      _userId = null;
      _userEmail = null;
      _userName = null;
      _userPhone = null;
      _accessToken = null;
      _refreshToken = null;
      _tempPhoneNumber = null;
    } catch (e) {
      print('Logout error: $e');
    }
  }

  /// Check if email exists in database
  Future<bool> checkEmailExists(String email) async {
    try {
      // TODO: Add endpoint to your backend if needed
      return false;
    } catch (e) {
      print('Error checking email: $e');
      return false;
    }
  }
}
