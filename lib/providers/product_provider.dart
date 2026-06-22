import 'package:flutter/foundation.dart';

import '../core/database/product_dao.dart';
import '../core/models/product.dart';
import '../core/notifications/notification_service.dart';

enum SortOption { nearestExpiry, latestAdded, category }

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String? _filterCategory;
  String? _filterStatus; // 'active', 'expiring', 'expired'
  SortOption _sortOption = SortOption.nearestExpiry;

  List<Product> get allProducts => _products;
  bool get isLoading => _isLoading;
  SortOption get sortOption => _sortOption;
  String get searchQuery => _searchQuery;
  String? get filterCategory => _filterCategory;
  String? get filterStatus => _filterStatus;

  List<Product> get filteredProducts {
    var list = List<Product>.from(_products);

    // Search
    if (_searchQuery.isNotEmpty) {
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // Category filter
    if (_filterCategory != null && _filterCategory!.isNotEmpty) {
      list = list.where((p) => p.category == _filterCategory).toList();
    }

    // Status filter
    if (_filterStatus != null) {
      switch (_filterStatus) {
        case 'active':
          list = list.where((p) => !p.isExpired).toList();
          break;
        case 'expiring':
          list = list.where((p) => p.isExpiringSoon).toList();
          break;
        case 'expired':
          list = list.where((p) => p.isExpired).toList();
          break;
      }
    }

    // Sort
    switch (_sortOption) {
      case SortOption.nearestExpiry:
        list.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
        break;
      case SortOption.latestAdded:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortOption.category:
        list.sort((a, b) => a.category.compareTo(b.category));
        break;
    }

    return list;
  }

  // Dashboard stats
  int get totalCount => _products.length;
  int get activeCount => _products.where((p) => !p.isExpired).length;
  int get expiringSoonCount => _products.where((p) => p.isExpiringSoon).length;
  int get expiredCount => _products.where((p) => p.isExpired).length;

  List<Product> get expiringIn7Days =>
      _products.where((p) => p.daysRemaining >= 0 && p.daysRemaining <= 7).toList();
  List<Product> get expiringIn30Days =>
      _products.where((p) => p.daysRemaining >= 0 && p.daysRemaining <= 30).toList();
  List<Product> get expiringIn90Days =>
      _products.where((p) => p.daysRemaining >= 0 && p.daysRemaining <= 90).toList();
  List<Product> get expiredProducts =>
      _products.where((p) => p.isExpired).toList();
  List<Product> get activeProducts =>
      _products.where((p) => !p.isExpired).toList();

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _products = await ProductDao.instance.getAllProducts();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product,
      {bool notify30d = true, bool notify7d = true, bool notify0d = true}) async {
    final id = await ProductDao.instance.insertProduct(product);
    final saved = product.copyWith(id: id);
    _products.add(saved);
    _sortProducts();
    notifyListeners();
    await NotificationService.instance.scheduleForProduct(
      saved,
      notify30d: notify30d,
      notify7d: notify7d,
      notify0d: notify0d,
    );
  }

  Future<void> updateProduct(Product product,
      {bool notify30d = true, bool notify7d = true, bool notify0d = true}) async {
    await ProductDao.instance.updateProduct(product);
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx != -1) _products[idx] = product;
    _sortProducts();
    notifyListeners();
    await NotificationService.instance.scheduleForProduct(
      product,
      notify30d: notify30d,
      notify7d: notify7d,
      notify0d: notify0d,
    );
  }

  Future<void> deleteProduct(int id) async {
    await ProductDao.instance.deleteProduct(id);
    await NotificationService.instance.cancelForProduct(id);
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterCategory(String? category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setFilterStatus(String? status) {
    _filterStatus = status;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    _sortProducts();
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterCategory = null;
    _filterStatus = null;
    notifyListeners();
  }

  void _sortProducts() {
    switch (_sortOption) {
      case SortOption.nearestExpiry:
        _products.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
        break;
      case SortOption.latestAdded:
        _products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortOption.category:
        _products.sort((a, b) => a.category.compareTo(b.category));
        break;
    }
  }
}
