import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  User? _user;
  String? _token;

  // Initialize auth state from shared preferences
  AuthProvider() {
    initAuthState();
  }

  Future<void> initAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userId = prefs.getString('userId');
    final userName = prefs.getString('userName');
    final userEmail = prefs.getString('userEmail');
    final userRole = prefs.getString('userRole');
    final isVerified = prefs.getBool('isVerified') ?? false;

    if (token != null && userId != null && userRole != null) {
      _token = token;
      _user = User(
        id: userId,
        name: userName ?? '',
        email: userEmail ?? '',
        role: userRole,
        isVerified: isVerified,
        address: prefs.getString('userAddress'),
        city: prefs.getString('userCity'),
        country: prefs.getString('userCountry'),
        phone: prefs.getString('userPhone'),
      );
      
      _isLoggedIn = true;
      notifyListeners();
    }
  }

  // Getters
  bool get isLoggedIn => _isLoggedIn;
  bool get isVerified => _user?.isVerified ?? false;
  User? get user => _user;
  String? get token => _token;
  
  // Backward compatibility getters
  String? get userId => _user?.id;
  String? get userName => _user?.name;
  String? get userEmail => _user?.email;
  String? get userRole => _user?.role;
  String? get address => _user?.address;
  String? get city => _user?.city;
  String? get country => _user?.country;
  String? get phone => _user?.phone;
  bool get isAdmin => _user?.role == 'admin';
  bool get isAuthenticated => _isLoggedIn && _user != null;

  // Register a new user
  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await ApiService.registerUser(
        name: name,
        email: email,
        password: password,
      );

      if (response['success'] == true) {
        // Auto-login after registration
        final loginResponse = await login(email, password);
        return loginResponse;
      }

      return false;
    } catch (error) {
      if (kDebugMode) {
        print('Registration error: ' + error.toString());
      }
      return false;
    }
  }

  // Universal login for both users and admins
  Future<bool> login(String email, String password) async {
    try {
      final response = await ApiService.universalLogin(
        email: email,
        password: password,
      );

      if (response['success'] == true) {
        final userData = response['user'];
        final token = response['token']; 
        
        _token = token;
        _isLoggedIn = true;
        _user = User.fromJson(userData);
        
        // Save to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('userId', _user!.id);
        await prefs.setString('userName', _user!.name);
        await prefs.setString('userEmail', _user!.email);
        await prefs.setString('userRole', _user!.role);
        await prefs.setBool('isVerified', _user!.isVerified);
        
        // Save profile fields
        if (_user!.address != null) await prefs.setString('userAddress', _user!.address!);
        if (_user!.city != null) await prefs.setString('userCity', _user!.city!);
        if (_user!.country != null) await prefs.setString('userCountry', _user!.country!);
        if (_user!.phone != null) await prefs.setString('userPhone', _user!.phone!);

        notifyListeners();
        return true;
      }

      return false;
    } catch (error) {
      if (kDebugMode) {
        print('Login error: ' + error.toString());
      }
      return false;
    }
  }
  
  // Update user profile
  Future<bool> updateUserProfile({
    String? address,
    String? city,
    String? country,
    String? phone,
    String? name,
    String? email,
    String? password,
    String? oldPassword,
  }) async {
    if (_user == null) return false;
    
    try {
      await ApiService.updateUserProfile(
        userId: _user!.id,
        address: address,
        city: city,
        country: country,
        phone: phone,
        name: name,
        email: email,
        password: password,
        oldPassword: oldPassword,
      );
      
      // Update local state by creating a new User object
      _user = User(
        id: _user!.id,
        name: name ?? _user!.name,
        email: email ?? _user!.email,
        role: _user!.role,
        isVerified: _user!.isVerified,
        address: address ?? _user!.address,
        city: city ?? _user!.city,
        country: country ?? _user!.country,
        phone: phone ?? _user!.phone,
      );
      
      // Update Shared Prefs
      final prefs = await SharedPreferences.getInstance();
      if (address != null) await prefs.setString('userAddress', address);
      if (city != null) await prefs.setString('userCity', city);
      if (country != null) await prefs.setString('userCountry', country);
      if (phone != null) await prefs.setString('userPhone', phone);
      if (name != null) await prefs.setString('userName', name);
      if (email != null) await prefs.setString('userEmail', email);
      
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error updating profile in provider: $e');
      }
      return false;
    }
  }

  // Verify OTP
  Future<bool> verifyOtp(String email, String otp) async {
    try {
      final response = await ApiService.verifyOtp(email, otp);
      if (response['success'] == true) {
        if (_user != null) {
          // Update verification status in local user object
          _user = User(
            id: _user!.id,
            name: _user!.name,
            email: _user!.email,
            role: _user!.role,
            isVerified: true,
            address: _user!.address,
            city: _user!.city,
            country: _user!.country,
            phone: _user!.phone,
          );
        }
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isVerified', true);
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error verifying OTP in provider: $e');
      }
      rethrow;
    }
  }

  // Resend OTP
  Future<void> resendOtp() async {
    if (_user?.email == null) return;
    try {
      await ApiService.resendOtp(_user!.email);
    } catch (e) {
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    _isLoggedIn = false;
    _user = null;
    _token = null;

    // Clear shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userId');
    await prefs.remove('userName');
    await prefs.remove('userEmail');
    await prefs.remove('userRole');
    await prefs.remove('isVerified');
    await prefs.remove('userAddress');
    await prefs.remove('userCity');
    await prefs.remove('userCountry');
    await prefs.remove('userPhone');

    notifyListeners();
  }

  // Forgot Password Flow
  Future<void> forgotPassword(String email) async {
    await ApiService.forgotPassword(email);
  }

  Future<void> verifyResetOtp(String email, String otp) async {
    await ApiService.verifyResetOtp(email, otp);
  }

  Future<void> resetPassword(String email, String otp, String newPassword) async {
    await ApiService.resetPassword(email, otp, newPassword);
  }

  // Delete Account
  Future<void> deleteAccount() async {
    if (_user == null) return;
    try {
      await ApiService.deleteAccount(_user!.id);
      await logout(); // Logout and clear local data
    } catch (e) {
      rethrow;
    }
  }
}
