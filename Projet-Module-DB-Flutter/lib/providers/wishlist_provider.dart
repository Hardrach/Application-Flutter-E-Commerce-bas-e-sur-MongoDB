import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class WishlistProvider with ChangeNotifier {
  List<Product> _items = [];

  List<Product> get items => _items;

  WishlistProvider() {
    _loadWishlist(); // Load on init
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('wishlist')) return;

    final extractedUserData =
        json.decode(prefs.getString('wishlist')!) as Map<String, dynamic>;
    
    // Note: In a real app, we would store only IDs and fetch details from API
    // For this mock, we are storing basic details or we need to sync with ProductProvider
    // Ideally, store IDs and use ProductProvider to resolve them.
    // However, since ProductProvider fetches from API, let's keep it simple:
    // We will verify against ProductProvider in the UI or fetch fresh data.
    // BUT, for fully offline feel, let's just store IDs basically.
    
    // Actually, to display them nicely without re-fetching everything immediately:
    // Let's rely on ProductProvider to provide the objects if possible, 
    // or just store IDs and assume ProductProvider is loaded.
    // Better yet: Store IDs. When asking for items, filtering ProductProvider.items is safer to keep data in sync.
    // BUT WishlistProvider doesn't have reference to ProductProvider easily without passing it.
    
    // Alternative: Just store the IDs locally in a Set<String>.
    // Then expose a method `List<Product> getWishlistItems(ProductProvider products)`?
    // Or, lets just duplicate the minimal data needed for display if we want it standalone.
    
    // Let's stick to: Store IDs string list.
    // And maintain a local List<String> _wishlistIds.
    // The UI will use these IDs to filter the main product list.
  }
  
  // Revised approach: Simple ID tracking
  Set<String> _wishlistIds = {};

  Set<String> get wishlistIds => _wishlistIds;

  bool isFavorite(String id) {
    return _wishlistIds.contains(id);
  }

  Future<void> toggleFavorite(String id) async {
    if (_wishlistIds.contains(id)) {
      _wishlistIds.remove(id);
    } else {
      _wishlistIds.add(id);
    }
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('wishlistIds', _wishlistIds.toList());
  }
  
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('wishlistIds')) {
      _wishlistIds = prefs.getStringList('wishlistIds')!.toSet();
      notifyListeners();
    }
  }
}
