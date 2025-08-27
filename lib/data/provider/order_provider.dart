import 'package:flutter/material.dart';
import 'cart_provider.dart';

class Order {
  final List<CartItem> items;
  final int originalTotal;
  final double discountAmount;
  final int finalTotal;
  final DateTime date;

  Order({
    required this.items,
    required this.originalTotal,
    required this.discountAmount,
    required this.finalTotal,
    required this.date,
  });
}

class OrderProvider extends ChangeNotifier {
  final List<Order> _orders = [];

  List<Order> get orders => _orders;

  void addOrder(Order order) {
    _orders.add(order);
    notifyListeners();
  }
}
