import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  static const String base = 'https://fakestoreapi.com/products';

  static Future<List<Product>> fetchMyToko() async {
    try {
      final resp = await http.get(Uri.parse(base)).timeout(const Duration(seconds: 10));
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final data = jsonDecode(resp.body);
        if (data == null) return [];

        // API may return a top-level List or an object containing a 'data' List.
        List<dynamic> list;
        if (data is List) {
          list = data;
        } else if (data is Map && data['data'] is List) {
          list = data['data'] as List<dynamic>;
        } else {
          return [];
        }

        return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      } else {
        return [];
      }
    } catch (e) {
      // print supaya bisa debug tetapi tidak crash
      debugPrint('API error: $e');
      return [];
    }
  }
}
