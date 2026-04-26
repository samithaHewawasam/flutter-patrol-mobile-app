import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../data/sample_products.dart';

class ProductProvider with ChangeNotifier {
  final List<Product> _products = sampleProducts;
  List<Product> _filteredProducts = sampleProducts;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  List<Product> get products => _products;
  List<Product> get filteredProducts => _filteredProducts;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  List<Product> get featuredProducts {
    return _products.where((product) => product.rating >= 4.6).take(6).toList();
  }

  void searchProducts(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredProducts = _products.where((product) {
      final matchesSearch = _searchQuery.isEmpty ||
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == 'All' ||
          product.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _filteredProducts = _products;
    notifyListeners();
  }
}
