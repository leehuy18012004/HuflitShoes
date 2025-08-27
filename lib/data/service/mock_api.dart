import 'package:http/http.dart' as http;
import '../model/productmodel.dart';
import 'dart:convert';

class MockApi {
  static const String _baseUrl = 'https://688f8490f21ab1769f8971fb.mockapi.io';

  Future<List<Product>> loadProducts() async {
    final response = await http.get(Uri.parse('$_baseUrl/products'));
    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      if (jsonData is List) {
        return jsonData.map<Product>((json) => Product.fromJson(json)).toList();
      }
      if (jsonData is Map && jsonData.containsKey('products')) {
        final productsList = jsonData['products'] as List;
        return productsList
            .map<Product>((json) => Product.fromJson(json))
            .toList();
      }
      throw Exception('Unexpected JSON format');
    } else {
      throw Exception('Failed to load products');
    }
  }
}
