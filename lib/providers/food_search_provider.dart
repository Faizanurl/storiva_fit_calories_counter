// lib/providers/food_search_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/food_item.dart';
import '../services/food_api_service.dart';
import '../services/static_foods_data.dart';

enum SearchState { idle, loading, success, error, empty }

class FoodSearchProvider extends ChangeNotifier {
  final FoodApiService _apiService;

  List<FoodItem> _results = [];
  SearchState _state = SearchState.idle;
  String _errorMessage = '';
  String _lastQuery = '';
  Timer? _debounceTimer;

  FoodSearchProvider(this._apiService);

  List<FoodItem> get results => _results;
  SearchState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == SearchState.loading;

  /// Search food via USDA API with debounce
  void searchFood(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      _results = [];
      _state = SearchState.idle;
      notifyListeners();
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query == _lastQuery && _state == SearchState.success) return;
    _lastQuery = query;
    _state = SearchState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final results = await _apiService.searchFood(query);
      _results = results;
      _state = results.isEmpty ? SearchState.empty : SearchState.success;
    } on NoInternetException {
      _errorMessage =
          '📵 No internet connection.\nCheck your WiFi or mobile data.';
      _state = SearchState.error;
      // Fall back to static data
      _results = _fallbackSearch(query);
      if (_results.isNotEmpty) _state = SearchState.success;
    } on RateLimitException {
      _errorMessage = '⏳ API rate limit reached.\nShowing local results.';
      _results = _fallbackSearch(query);
      _state = _results.isEmpty ? SearchState.error : SearchState.success;
    } on ApiException catch (e) {
      _errorMessage = '⚠️ ${e.message}';
      _results = _fallbackSearch(query);
      _state = _results.isEmpty ? SearchState.error : SearchState.success;
    } catch (e) {
      _errorMessage = '❌ Something went wrong. Try again.';
      _results = _fallbackSearch(query);
      _state = _results.isEmpty ? SearchState.error : SearchState.success;
    }

    notifyListeners();
  }

  List<FoodItem> _fallbackSearch(String query) {
    final q = query.toLowerCase();
    final allStatic = [
      ...StaticFoodsData.getByCategory('desi foods'),
      ...StaticFoodsData.getByCategory('fruits'),
      ...StaticFoodsData.getByCategory('vegetables'),
      ...StaticFoodsData.getByCategory('fast food'),
      ...StaticFoodsData.getByCategory('sweets'),
      ...StaticFoodsData.getByCategory('gym diet'),
    ];
    return allStatic.where((f) => f.name.toLowerCase().contains(q)).toList();
  }

  void clear() {
    _results = [];
    _state = SearchState.idle;
    _errorMessage = '';
    _lastQuery = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _apiService.dispose();
    super.dispose();
  }
}
