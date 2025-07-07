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

  final String type; // thêm type
  final bool sale; // thêm sale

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
      colorCode: _mapColorNameToColor(colorString),
      type: json['type'] ?? '', // thêm type
      sale: json['sale'] ?? false, // thêm sale
    );
  }

  static Color _mapColorNameToColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'đen':
        return Colors.black;
      case 'trắng':
        return Colors.white;
      case 'xám':
        return Colors.grey;
      case 'đỏ':
        return Colors.red;
      case 'xanh dương':
        return Colors.blue;
      case 'xanh navy':
        return Color(0xFF001F3F);
      case 'cam':
        return Colors.orange;
      case 'be':
        return Color(0xFFF5F5DC);
      case 'hồng':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }
}
