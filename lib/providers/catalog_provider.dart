import 'package:flutter/foundation.dart';
import '../models/catalog_item.dart';
import '../services/api_service.dart';

class CatalogProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<CatalogItem> _items = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _selectedCategory = 'All';
  String _searchQuery = '';
  String _lastActionStatus = 'Idle';

  List<CatalogItem> get items => _items;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get lastActionStatus => _lastActionStatus;
  String get rawJsonResponse => _apiService.rawJsonResponse;

  List<String> get categories {
    final set = {'All'};
    for (final item in _items) {
      if (item.category.trim().isNotEmpty) {
        set.add(item.category.trim());
      }
    }
    return set.toList();
  }

  List<CatalogItem> get filteredItems {
    return _items.where((item) {
      final matchesCategory = _selectedCategory == 'All' ||
          item.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  CatalogProvider() {
    loadCatalog();
  }

  Future<void> loadCatalog() async {
    _isLoading = true;
    _errorMessage = '';
    _lastActionStatus = 'Executing HTTP GET...';
    notifyListeners();

    try {
      _items = await _apiService.fetchCatalogItems();
      _lastActionStatus = 'HTTP GET 200 OK (${_items.length} items)';
    } catch (e) {
      _errorMessage = e.toString();
      _lastActionStatus = 'HTTP GET Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(CatalogItem item) async {
    _isLoading = true;
    _lastActionStatus = 'Executing HTTP POST...';
    notifyListeners();

    try {
      final added = await _apiService.addCatalogItem(item);
      _items.insert(0, added);
      _lastActionStatus = 'HTTP POST Success: ${added.title} added';
    } catch (e) {
      _errorMessage = e.toString();
      _lastActionStatus = 'HTTP POST Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleItemActive(String id) {
    final idx = _items.indexWhere((it) => it.id == id);
    if (idx >= 0) {
      final current = _items[idx];
      _items[idx] = current.copyWith(isActive: !current.isActive);
      _lastActionStatus = 'Updated: ${current.title} isActive=${!current.isActive}';
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}

