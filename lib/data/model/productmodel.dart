import 'package:flutter/material.dart';

class Product {
  final String id;
  final String brand;
  final String name;
  final int price;
  final String image;
  final String description;
  final String gender;
  final String category;
  final String color;
  final Color colorCode;

  final String type;
  final bool sale;

  Product({
    required this.id,
    required this.brand,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
    required this.gender,
    required this.category,
    required this.color,
    required this.colorCode,
    required this.type,
    required this.sale,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final String colorString = json['color'];
    return Product(
      id: json['id'],
      brand: json['brand'],
      name: json['name'],
      price: json['price'],
      image: json['image'],
      description: json['description'],
      gender: json['gender'],
      category: json['category'],
      color: colorString,
      colorCode: _parseHexColor(colorString),
      type: json['type'] ?? '',
      sale: json['sale'] ?? false,
    );
  }

  /// Hàm này hỗ trợ mã hex như "#FF0000" hoặc "FF0000"
  static Color _parseHexColor(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor"; // Thêm độ mờ nếu thiếu
    }
    return Color(int.parse("0x$hexColor"));
  }
}
