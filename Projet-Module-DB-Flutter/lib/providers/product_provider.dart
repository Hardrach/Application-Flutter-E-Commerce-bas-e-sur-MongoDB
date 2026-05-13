import 'package:flutter/material.dart';
// import 'package:flutter/widgets.dart'; // Ajouté pour AssetImage
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _items = [];
  bool _isLoading = false;
  String? _error; // Stocker le message d'erreur

  // État de pagination et de recherche
  int _currentPage = 1;
  final int _itemsPerPage = 100;
  String _searchQuery = '';

  // État des filtres
  double _minPrice = 0.0;
  double _maxPrice = double.infinity;
  String? _selectedCountry;
  String _sortOption = 'default'; // par défaut, prixCroissant, prixDecroissant, nomCroissant

  // Getters pour l'état
  int get currentPage => _currentPage;
  int get itemsPerPage => _itemsPerPage;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error; // Getter pour l'erreur
  
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  String? get selectedCountry => _selectedCountry;
  String get sortOption => _sortOption;

  // Getter de base pour les produits (pour admin ou usage général)
  // Maintient le tri "Images locales en premier" par défaut
  List<Product> get products {
    List<Product> orderedProducts = List.from(_items);
    orderedProducts.sort((a, b) {
      bool aHasLocal = a.hasLocalImage;
      bool bHasLocal = b.hasLocalImage;
      if (aHasLocal && !bHasLocal) return -1;
      if (!aHasLocal && bHasLocal) return 1;
      return 0;
    });
    return orderedProducts;
  }

  // Getters d'aide pour l'UI (Filtres)
  List<String> get uniqueCountries {
    // Collecter les pays uniques
    final countries = _items
        .map((e) => e.country ?? 'Unknown') // Use new country field
        .where((c) => c != 'Unknown' && c.isNotEmpty)
        .toSet()
        .toList();
    countries.sort();
    return countries;
  }

  double get highestPrice {
    if (_items.isEmpty) return 1000.0; 
    return _items.map((e) => e.price).reduce((curr, next) => curr > next ? curr : next);
  }

  // Produits filtrés et triés (pour la vue client)
  List<Product> get displayedProducts {
    List<Product> availableProducts = List.from(_items);
    
    // 1. Filtrer par requête de recherche
    if (_searchQuery.isNotEmpty) {
      availableProducts = availableProducts.where((prod) {
        return prod.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               prod.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // 2. Filtrer par prix
    if (_maxPrice != double.infinity) {
       availableProducts = availableProducts.where((prod) {
         return prod.price >= _minPrice && prod.price <= _maxPrice;
       }).toList();
    }

    // 3. Filtrer par pays
    if (_selectedCountry != null) {
      availableProducts = availableProducts.where((prod) {
        return prod.country == _selectedCountry; 
      }).toList();
    }

    // 4. Trier
    availableProducts.sort((a, b) {
      // Tri primaire : Images locales en premier (Niveau 1)
      bool aHasLocal = a.hasLocalImage;
      bool bHasLocal = b.hasLocalImage;

      if (aHasLocal && !bHasLocal) return -1;
      if (!aHasLocal && bHasLocal) return 1;

      // Tri secondaire : Option sélectionnée (Niveau 2)
      switch (_sortOption) {
        case 'priceAsc':
          return a.price.compareTo(b.price);
        case 'priceDesc':
          return b.price.compareTo(a.price);
        case 'nameAsc':
          return a.title.compareTo(b.title);
        default:
          return 0; // Garder l'ordre original
      }
    });

    return availableProducts;
  }

  // Tranche paginée (pour l'affichage)
  List<Product> get paginatedProducts {
    final productsToShow = displayedProducts;
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    
    if (startIndex >= productsToShow.length) {
       return [];
    }

    final endIndex = startIndex + _itemsPerPage;
    return productsToShow.sublist(
      startIndex, 
      endIndex < productsToShow.length ? endIndex : productsToShow.length
    );
  }
  
  int get totalItems => displayedProducts.length;
  int get totalPages => (totalItems / _itemsPerPage).ceil();

  // Actions
  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1; 
    notifyListeners();
  }

  void applyFilters({
    required double min, 
    required double max, 
    String? country, 
    required String sort
  }) {
    _minPrice = min;
    _maxPrice = max;
    _selectedCountry = country;
    _sortOption = sort;
    _currentPage = 1;
    notifyListeners();
  }
  
  void clearFilters() {
    _minPrice = 0.0;
    _maxPrice = double.infinity;
    _selectedCountry = null;
    _sortOption = 'default';
    _currentPage = 1;
    notifyListeners();
  }

  void setPage(int page) {
    if (page >= 1 && page <= totalPages) {
      _currentPage = page;
      notifyListeners();
    }
  }

  void nextPage() {
    if (_currentPage < totalPages) {
      _currentPage++;
      notifyListeners();
    }
  }

  void previousPage() {
    if (_currentPage > 1) {
      _currentPage--;
      notifyListeners();
    }
  }

  Future<void> fetchAndSetProducts() async {
    _isLoading = true;
    _error = null; // Réinitialiser l'erreur
    notifyListeners();

    try {
      final productsData = await ApiService.fetchProducts();
      final List<Product> loadedProducts = [];

      for (var item in productsData) {
        // Utiliser l'ID fourni par le backend ou en générer un basé sur les données
        String productId =
            item['id']?.toString() ??
            item['name']?.toString().hashCode.toString() ??
            DateTime.now().millisecondsSinceEpoch.toString();

        // Extraire la description MongoDB originale comme ID (unique pour chaque produit)
        String originalId =
            item['Description']?.toString() ??
            item['Invoice']?.toString() ??
            item['StockCode']?.toString() ??
            item['_id']?.toString() ??
            item['id']?.toString() ??
            productId;

        loadedProducts.add(
          Product(
            id: originalId, 
            title: item['name']?.toString() ?? 'Unknown Product',
            description: item['description']?.toString() ?? 'No description available',
            country: item['country']?.toString() ?? 'Unknown',
            price: (item['price'] is num)
                ? (item['price'] as num).toDouble()
                : double.tryParse(item['price']?.toString() ?? '0') ?? 0.0,
            // imageUrl supprimé
            totalSales: (item['totalSales'] is int)
                ? item['totalSales'] as int
                : (item['totalSales'] != null)
                ? int.tryParse(item['totalSales'].toString())
                : null,
            totalQuantity: (item['quantity'] is int)
                ? item['quantity'] as int
                : (item['totalQuantity'] is int)
                ? item['totalQuantity'] as int
                : (item['totalQuantity'] != null)
                ? int.tryParse(item['totalQuantity'].toString())
                : null,
            totalRevenue: (item['totalRevenue'] is num)
                ? (item['totalRevenue'] as num).toDouble()
                : double.tryParse(item['totalRevenue']?.toString() ?? '0'),
            rating: 3.5 + (originalId.hashCode % 15) / 10.0, // Note simulée 3.5 - 5.0
            reviewCount: 10 + (originalId.hashCode % 100),   // Compteur simulé
          ),
        );
      }

      _items = loadedProducts;
      _isLoading = false;
      notifyListeners();
    } catch (error) {
      _isLoading = false;
      _error = error.toString(); // Capturer l'erreur
      notifyListeners();
      debugPrint('Error fetching products: $error');
      // rethrow; // Ne pas relancer, gérer dans l'UI via l'état
    }
  }

  // State for initial entry animation
  bool _hasShownEntryAnimation = false;
  bool get hasShownEntryAnimation => _hasShownEntryAnimation;

  void markEntryAnimationShown() {
    _hasShownEntryAnimation = true;
    // No notifyListeners needed as this is consumed by logic, not UI directly in build
  }

  Product? findById(String id) {
    try {
      return _items.firstWhere((prod) => prod.id == id);
    } catch (e) {
      return null;
    }
  }
}
