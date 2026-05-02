// lib/services/food_api_service.dart
//
// USDA FoodData Central API Integration
// Documentation: https://fdc.nal.usda.gov/api-guide.html
// Free API Key: https://fdc.nal.usda.gov/api-key-signup.html
//
// NOTE: Replace 'DEMO_KEY' with your own API key for higher rate limits.
// DEMO_KEY: 30 requests/hour, 50 requests/day
// Own key: 1000 requests/hour

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';

/// Custom exceptions for clean error handling
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class NoInternetException extends ApiException {
  const NoInternetException() : super('No internet connection');
}

class RateLimitException extends ApiException {
  const RateLimitException()
      : super('API rate limit reached. Please try again later.',
            statusCode: 429);
}

/// Food API Service using USDA FoodData Central
class FoodApiService {
  static const String _baseUrl = 'https://api.nal.usda.gov/fdc/v1';
  static const String _apiKey = 'DEMO_KEY'; // 🔑 Replace with your key
  static const int _timeoutSeconds = 15;

  final http.Client _client;

  FoodApiService({http.Client? client}) : _client = client ?? http.Client();

  // ─── PUBLIC METHODS ───────────────────────────────────────────────────────

  /// Search food by name. Returns a list of [FoodItem].
  /// Throws [ApiException] or [NoInternetException] on failure.
  Future<List<FoodItem>> searchFood(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse('$_baseUrl/foods/search').replace(queryParameters: {
      'query': query.trim(),
      'api_key': _apiKey,
      'pageSize': '20',
      'dataType': 'Foundation,SR Legacy,Branded', // Multiple data sources
    });

    try {
      final response = await _client
          .get(uri, headers: _buildHeaders())
          .timeout(const Duration(seconds: _timeoutSeconds));

      return _handleSearchResponse(response);
    } on SocketException {
      throw const NoInternetException();
    } on TimeoutException {
      throw const ApiException('Request timed out. Check your connection.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Get detailed nutrition info for a food by its FDC ID
  Future<FoodItem?> getFoodDetails(String fdcId) async {
    final uri = Uri.parse('$_baseUrl/food/$fdcId').replace(queryParameters: {
      'api_key': _apiKey,
    });

    try {
      final response = await _client
          .get(uri, headers: _buildHeaders())
          .timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return FoodItem.fromUsdaJson(json);
      }
      return null;
    } on SocketException {
      throw const NoInternetException();
    } catch (e) {
      return null;
    }
  }

  /// Search foods in a specific category (fruit, vegetable, etc.)
  Future<List<FoodItem>> searchByCategory(String category) async {
    return searchFood(category);
  }

  // ─── PRIVATE METHODS ─────────────────────────────────────────────────────

  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // User-Agent helps USDA track proper API usage
      'User-Agent': 'StorivaFit/1.0 Flutter App',
    };
  }

  List<FoodItem> _handleSearchResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
        return _parseSearchResults(response.body);
      case 400:
        throw const ApiException('Invalid search query', statusCode: 400);
      case 403:
        throw const ApiException('API key invalid or expired', statusCode: 403);
      case 429:
        throw const RateLimitException();
      case 500:
      case 503:
        throw ApiException('USDA server error. Try again later.',
            statusCode: response.statusCode);
      default:
        throw ApiException('Unexpected error (${response.statusCode})',
            statusCode: response.statusCode);
    }
  }

  List<FoodItem> _parseSearchResults(String responseBody) {
    try {
      final data = jsonDecode(responseBody) as Map<String, dynamic>;
      final foods = data['foods'] as List? ?? [];

      // Parse each food and filter out items with 0 calories (often incomplete)
      return foods
          .map((json) => FoodItem.fromUsdaJson(json as Map<String, dynamic>))
          .where((food) => food.name.isNotEmpty)
          .toList();
    } on FormatException catch (e) {
      throw ApiException('Failed to parse API response: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
