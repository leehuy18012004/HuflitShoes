import 'dart:convert';
import 'package:flutter/services.dart';
import '../model/productmodel.dart';

class ProductService {
  Future<List<Product>> loadProducts() async {
    final String response = await rootBundle.loadString(
      'assets/data/productlist.json',
    );
    final data = json.decode(response);
    final List productsJson = data['products'];
    return productsJson.map((json) => Product.fromJson(json)).toList();
  }
}
