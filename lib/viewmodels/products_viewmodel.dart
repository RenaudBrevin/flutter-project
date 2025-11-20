import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductsViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Product> _allProducts = [];
  List<Product> _products = [];
  List<String> _categories = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _searchQuery = '';
  String _selectedCategory = '';

  List<Product> get products => _products;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get hasError => _errorMessage.isNotEmpty;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  ProductsViewModel() {
    loadProducts();
    loadCategories();
  }

  Future<void> loadProducts() async {
    if (_isLoading) return;

    _setLoading(true);
    _clearError();

    try {
      _allProducts = await _apiService.fetchProducts();
      _applyFilters();
    } catch (error) {
      _setError('Impossible de charger les produits');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCategories() async {
    try {
      _categories = await _apiService.fetchCategories();
      notifyListeners();
    } catch (error) {
    }
  }

  void searchProducts(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = '';
    _applyFilters();
  }

  void _applyFilters() {
    _products = _allProducts.where((product) {
      final matchesSearch = _searchQuery.isEmpty ||
          product.title.toLowerCase().contains(_searchQuery) ||
          product.description.toLowerCase().contains(_searchQuery) ||
          product.category.toLowerCase().contains(_searchQuery);

      final matchesCategory = _selectedCategory.isEmpty ||
          product.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    notifyListeners();
  }

  Future<Product?> getProductById(int id) async {
    try {
      return _allProducts.firstWhere((product) => product.id == id);
    } catch (e) {
      try {
        return await _apiService.fetchProductById(id);
      } catch (error) {
        _setError('Impossible de charger le produit');
        return null;
      }
    }
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = '';
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}