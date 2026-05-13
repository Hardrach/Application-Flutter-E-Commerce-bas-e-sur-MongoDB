import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/product.dart';

import '../config/app_config.dart';

class ApiService {
  static const String baseUrl = AppConfig.baseUrl;

  // Méthode pour récupérer les produits
  static Future<List<dynamic>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  // Méthode pour récupérer les statistiques
  static Future<Map<String, dynamic>> fetchStats() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/stats/total-sales'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load stats');
      }
    } catch (e) {
      throw Exception('Error fetching stats: $e');
    }
  }

  // Méthode pour récupérer les ventes par pays
  static Future<List<dynamic>> fetchSalesByCountry() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/stats/sales-by-country'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load sales by country');
      }
    } catch (e) {
      throw Exception('Error fetching sales by country: $e');
    }
  }

  // Méthode pour récupérer les ventes par produit
  static Future<List<dynamic>> fetchSalesByProduct() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/stats/sales-by-product'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load sales by product');
      }
    } catch (e) {
      throw Exception('Error fetching sales by product: $e');
    }
  }

  // Méthode pour récupérer les ventes par jour
  static Future<List<dynamic>> fetchSalesByDay() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/stats/sales-by-day'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load sales by day');
      }
    } catch (e) {
      throw Exception('Error fetching sales by day: $e');
    }
  }

  // Méthode pour créer une commande
  static Future<Map<String, dynamic>> createOrder({
    required String productId,
    required String productName,
    required int quantity,
    required double unitPrice,
    required double totalPrice,
    required String country,
    String? userId,
    // Nouveaux champs
    String? name,
    String? shippingAddress,
    String? city,
    String? phone,
  }) async {
    try {
      final body = {
        'product_id': productId,
        'product_name': productName,
        'quantity': quantity,
        'unit_price': unitPrice,
        'total_price': totalPrice,
        'country': country,
      };

      if (userId != null) {
        body['user_id'] = userId;
      }

      // Ajouter les nouveaux champs si présents
      if (name != null) body['customer_name'] = name;
      if (shippingAddress != null) body['address'] = shippingAddress;
      if (city != null) body['city'] = city;
      if (phone != null) body['phone'] = phone;

      final response = await http.post(
        Uri.parse('$baseUrl/api/orders/create/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to create order');
      }
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }

  // Mettre à jour le profil utilisateur
  static Future<Map<String, dynamic>> updateUserProfile({
    required String userId,
    String? address,
    String? city,
    String? country,
    String? phone,
    // Ajouter les nouveaux champs
    String? name,
    String? email,
    String? password,
    String? oldPassword,
  }) async {
    try {
      final body = {
        'user_id': userId,
      };

      if (address != null) body['address'] = address;
      if (city != null) body['city'] = city;
      if (country != null) body['country'] = country;
      if (phone != null) body['phone'] = phone;
      // Ajouter les nouveaux champs au corps
      if (name != null) body['name'] = name;
      if (email != null) body['email'] = email;
      if (password != null) body['password'] = password;
      if (oldPassword != null) body['old_password'] = oldPassword;

      final response = await http.put(
        Uri.parse('$baseUrl/api/auth/update-profile/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update profile');
      }
    } catch (e) {
      throw Exception('Error updating profile: $e');
    }
  }

  // Récupérer toutes les commandes (Admin)
  static Future<List<dynamic>> getAllOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/orders/all/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch orders');
      }
    } catch (e) {
      throw Exception('Error fetching orders: $e');
    }
  }

  // Récupérer les commandes utilisateur (Client)
  static Future<List<dynamic>> getUserOrders(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/orders/user/?user_id=$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch user orders');
      }
    } catch (e) {
      throw Exception('Error fetching user orders: $e');
    }
  }

  // Mettre à jour le statut de la commande (Admin)
  static Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/orders/update-status/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'order_id': orderId, 'status': status}),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update order status');
      }
    } catch (e) {
      throw Exception('Error updating order status: $e');
    }
  }

  // Méthode pour enregistrer un utilisateur
  static Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      print('Attempting registration with name: $name, email: $email');

      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'name': name, 'email': email, 'password': password}),
      );

      print('Registration response status: ${response.statusCode}');
      print('Registration response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        // Stocker le token si fourni
        if (data['token'] != null) {
          // Dans une vraie app, stocker le token dans un stockage sécurisé
          // Pour l'instant, on le retourne juste pour être géré par le provider d'auth
        }
        return data;
      } else {
        throw Exception(
          'Failed to register user with status: ${response.statusCode}',
        );
      }
    } catch (error) {
      print('Registration API error: $error');
      throw Exception('Error registering user: $error');
    }
  }

  // Méthode universelle pour connecter un utilisateur (admin ou utilisateur)
  static Future<Map<String, dynamic>> universalLogin({
    required String email,
    required String password,
  }) async {
    try {
      print('Attempting login with email: $email');

      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        // Stocker le token si fourni
        if (data['token'] != null) {
          // Dans une vraie app, stocker le token dans un stockage sécurisé
          // Pour l'instant, on le retourne juste pour être géré par le provider d'auth
        }
        return data;
      } else {
        throw Exception(
          'Failed to login with status: ${response.statusCode}',
        );
      }
    } catch (error) {
      print('Login API error: $error');
      throw Exception('Error during login: $error');
    }
  }

  // Méthode pour mettre à jour un produit
  static Future<void> updateProduct({
    required String productId,
    required Map<String, dynamic> productData,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/products/$productId/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(productData),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update product');
      }
    } catch (e) {
      throw Exception('Error updating product: $e');
    }
  }

  // Méthode pour ajouter un produit
  static Future<void> createProduct({
    required Map<String, dynamic> productData,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/products/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(productData),
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to create product');
      }
    } catch (e) {
      throw Exception('Error creating product: $e');
    }
  }

  // Méthode pour supprimer un produit
  static Future<void> deleteProduct({required String productId}) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/products/$productId/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete product');
      }
    } catch (e) {
      throw Exception('Error deleting product: $e');
    }
  }
  // Vérifier OTP
  // Vérifier OTP
  static Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/verify-otp/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final decoded = json.decode(response.body);
        throw Exception(decoded['error'] ?? 'Failed to verify OTP');
      }
    } catch (e) {
      throw Exception('Error verifying OTP: $e');
    }
  }

  // Resend OTP
  static Future<Map<String, dynamic>> resendOtp(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/resend-otp/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message']};
      } else {
        throw Exception(responseData['error'] ?? 'Failed to resend OTP');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error resending OTP: $e');
      }
      rethrow;
    }
  }

  // Forgot Password: Request OTP
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/forgot-password/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message']};
      } else {
        throw Exception(responseData['error'] ?? 'Failed to send reset code');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error sending reset code: $e');
      }
      rethrow;
    }
  }

  // Forgot Password: Verify OTP
  static Future<Map<String, dynamic>> verifyResetOtp(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/verify-reset-otp/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'otp': otp}),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true, 
          'message': responseData['message'],
          'reset_token': responseData['reset_token'] // Assuming API returns a token/OTP
        };
      } else {
        throw Exception(responseData['error'] ?? 'Failed to verify code');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Forgot Password: Reset Password
  static Future<Map<String, dynamic>> resetPassword(String email, String otp, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/reset-password/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email, 
          'otp': otp, 
          'new_password': newPassword
        }),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message']};
      } else {
        throw Exception(responseData['error'] ?? 'Failed to reset password');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Delete Account
  static Future<void> deleteAccount(String userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/delete-account/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );

      if (response.statusCode != 200) {
        final decoded = json.decode(response.body);
        throw Exception(decoded['error'] ?? 'Failed to delete account');
      }
    } catch (e) {
      throw Exception('Error deleting account: $e');
    }
  }
}
