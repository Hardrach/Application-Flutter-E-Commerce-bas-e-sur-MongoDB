import 'package:flutter/material.dart';
import '../services/api_service.dart';

class StatsProvider with ChangeNotifier {
  Map<String, dynamic> _stats = {};
  List<dynamic> _salesByCountry = [];
  List<dynamic> _salesByProduct = [];
  List<dynamic> _salesByDay = [];

  Map<String, dynamic> get stats => _stats;
  List<dynamic> get salesByCountry => _salesByCountry;
  List<dynamic> get salesByProduct => _salesByProduct;
  List<dynamic> get salesByDay => _salesByDay;

  // Getters pour les statistiques spécifiques - sécurisés
  int get totalSales {
    try {
      return (_stats['totalSales'] as num?)?.toInt() ?? 0;
    } catch (e) {
      print('Error getting totalSales: ' + e.toString());
      return 0;
    }
  }

  double get totalRevenue {
    try {
      return (_stats['totalRevenue'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      print('Error getting totalRevenue: ' + e.toString());
      return 0.0;
    }
  }

  int get totalQuantity {
    try {
      return (_stats['totalQuantity'] as num?)?.toInt() ?? 0;
    } catch (e) {
      print('Error getting totalQuantity: ' + e.toString());
      return 0;
    }
  }

  Future<void> fetchStats() async {
    try {
      final data = await ApiService.fetchStats();
      // If data is basically empty (all zeros), use mock stats for demo
      if (data['totalSales'] == 0 && data['totalRevenue'] == 0) {
        _stats = _getMockStats();
      } else {
        _stats = data;
      }
      notifyListeners();
    } catch (error) {
      print('Error fetching stats: ' + error.toString());
      _stats = _getMockStats(); // Fallback to demo data
      notifyListeners();
    }
  }

  Future<void> fetchSalesByCountry() async {
    try {
      final data = await ApiService.fetchSalesByCountry();
      if (data.isEmpty) {
        _salesByCountry = _getMockSalesByCountryData();
      } else {
        _salesByCountry = data;
      }
      notifyListeners();
    } catch (error) {
      print('Error fetching sales by country: ' + error.toString());
      _salesByCountry = _getMockSalesByCountryData();
      notifyListeners();
    }
  }

  Future<void> fetchSalesByProduct() async {
    try {
      final data = await ApiService.fetchSalesByProduct();
      if (data.isEmpty) {
        _salesByProduct = _getMockSalesByProductData();
      } else {
        _salesByProduct = data;
      }
      notifyListeners();
    } catch (error) {
      print('Error fetching sales by product: ' + error.toString());
      _salesByProduct = _getMockSalesByProductData();
      notifyListeners();
    }
  }

  Future<void> fetchSalesByDay() async {
    try {
      final data = await ApiService.fetchSalesByDay();
      if (data.isEmpty) {
        _salesByDay = _getMockSalesByDayData();
      } else {
        _salesByDay = data;
      }
      notifyListeners();
    } catch (error) {
      print('Error fetching sales by day: ' + error.toString());
      _salesByDay = _getMockSalesByDayData();
      notifyListeners();
    }
  }

  List<dynamic> _recentOrders = [];
  List<dynamic> get recentOrders => _recentOrders;

  double get averageOrderValue {
    if (totalSales == 0) return 0.0;
    return totalRevenue / totalSales;
  }

  Future<void> fetchRecentOrders() async {
    try {
      final data = await ApiService.getAllOrders();
      if (data.isEmpty) {
        _recentOrders = _getMockRecentOrders();
      } else {
        // Take top 5
        _recentOrders = data.take(5).toList();
      }
      notifyListeners();
    } catch (error) {
      print('Error fetching recent orders: ' + error.toString());
      _recentOrders = _getMockRecentOrders();
      notifyListeners();
    }
  }

  // --- SMART DEMO DATA GENERATORS ---

  List<dynamic> _getMockRecentOrders() {
    return [
      {
        'order_id': 'ORD-12345',
        'product_name': 'Casual Sneaker',
        'total_price': 89.99,
        'status': 'pending',
        'created_at': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
      },
      {
        'order_id': 'ORD-12344',
        'product_name': 'Smart Watch X',
        'total_price': 199.50,
        'status': 'shipped',
        'created_at': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      },
      {
        'order_id': 'ORD-12343',
        'product_name': 'Wireless Buds',
        'total_price': 59.99,
        'status': 'delivered',
        'created_at': DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(),
      },
       {
        'order_id': 'ORD-12342',
        'product_name': 'Laptop Sleeve',
        'total_price': 29.99,
        'status': 'pending',
        'created_at': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      },
       {
        'order_id': 'ORD-12341',
        'product_name': 'Travel Backpack',
        'total_price': 75.00,
        'status': 'cancelled',
        'created_at': DateTime.now().subtract(const Duration(days: 1, hours: 3)).toIso8601String(),
      },
    ];
  }

  Map<String, dynamic> _getMockStats() {
    return {
      'totalSales': 142,
      'totalRevenue': 12590.50,
      'totalQuantity': 385,
    };
  }

  List<dynamic> _getMockSalesByCountryData() {
    return [
      {'country': 'France', 'totalRevenue': 4500.0, 'totalSales': 45},
      {'country': 'USA', 'totalRevenue': 3200.0, 'totalSales': 30},
      {'country': 'Germany', 'totalRevenue': 2100.0, 'totalSales': 25},
      {'country': 'UK', 'totalRevenue': 1800.0, 'totalSales': 20},
      {'country': 'Spain', 'totalRevenue': 990.50, 'totalSales': 22},
    ];
  }

  List<dynamic> _getMockSalesByProductData() {
    return [
      {'name': 'Casual Sneaker', 'totalRevenue': 2500.0, 'totalQuantity': 50},
      {'name': 'Smart Watch X', 'totalRevenue': 1800.0, 'totalQuantity': 30},
      {'name': 'Wireless Buds', 'totalRevenue': 1200.0, 'totalQuantity': 40},
      {'name': 'Laptop Sleeve', 'totalRevenue': 800.0, 'totalQuantity': 25},
      {'name': 'Travel Backpack', 'totalRevenue': 600.0, 'totalQuantity': 15},
    ];
  }

  List<dynamic> _getMockSalesByDayData() {
    // Generate data for the last 7 days
    List<dynamic> data = [];
    DateTime now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      DateTime date = now.subtract(Duration(days: i));
      String dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      
      // Create a nice curve effect
      double revenue = 1500.0 + (i % 2 == 0 ? 500 : -300) + (i * 50); 
      
      data.add({
        'date': dateStr,
        'totalRevenue': revenue,
        'totalSales': 10 + i,
      });
    }
    return data;
  }
}
