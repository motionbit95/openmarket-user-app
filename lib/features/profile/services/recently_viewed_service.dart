import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recently_viewed_model.dart';

class RecentlyViewedService {
  static const String _recentlyViewedKey = 'recently_viewed_products';
  static const int _maxRecentlyViewed = 20;

  Future<List<RecentlyViewedProduct>> getRecentlyViewedProducts(String userId) async {
    try {
      if (kDebugMode) print('Getting recently viewed products for user: $userId');
      final prefs = await SharedPreferences.getInstance();
      final recentlyViewedJson = prefs.getString('${_recentlyViewedKey}_$userId');
      
      if (recentlyViewedJson == null) {
      if (kDebugMode) print('No recently viewed products found for user: $userId');
        return [];
      }
      
      final List<dynamic> data = jsonDecode(recentlyViewedJson);
      final products = data.map((json) => RecentlyViewedProduct.fromJson(json)).toList();
      
      products.sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
      if (kDebugMode) print('Found ${products.length} recently viewed products for user: $userId');
      return products;
    } catch (e) {
      if (kDebugMode) print('Error getting recently viewed products: $e');
      return [];
    }
  }


  Future<bool> addRecentlyViewedProduct(
    String userId,
    String productId,
    String productName,
    double price,
    {
    double? originalPrice,
    String? imageUrl,
    String? categoryName,
    bool isAvailable = true,
  }) async {
    try {
      if (kDebugMode) print('Adding recently viewed product: $productName for user: $userId');
      final prefs = await SharedPreferences.getInstance();
      final currentProducts = await getRecentlyViewedProducts(userId);
      
      currentProducts.removeWhere((product) => product.productId == productId);
      
      final newProduct = RecentlyViewedProduct(
        productId: productId,
        productName: productName,
        price: price,
        originalPrice: originalPrice,
        imageUrl: imageUrl,
        categoryName: categoryName,
        isAvailable: isAvailable,
        viewedAt: DateTime.now(),
      );
      
      currentProducts.insert(0, newProduct);
      
      if (currentProducts.length > _maxRecentlyViewed) {
        currentProducts.removeRange(_maxRecentlyViewed, currentProducts.length);
      }
      
      final recentlyViewedJson = jsonEncode(
        currentProducts.map((product) => product.toJson()).toList(),
      );
      await prefs.setString('${_recentlyViewedKey}_$userId', recentlyViewedJson);
      
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeRecentlyViewedProduct(String userId, String productId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentProducts = await getRecentlyViewedProducts(userId);
      
      currentProducts.removeWhere((product) => product.productId == productId);
      
      final recentlyViewedJson = jsonEncode(
        currentProducts.map((product) => product.toJson()).toList(),
      );
      await prefs.setString('${_recentlyViewedKey}_$userId', recentlyViewedJson);
      
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> clearRecentlyViewedProducts(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('${_recentlyViewedKey}_$userId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<int> getRecentlyViewedCount(String userId) async {
    try {
      final products = await getRecentlyViewedProducts(userId);
      return products.length;
    } catch (e) {
      return 0;
    }
  }
}