import 'package:flutter/material.dart';
import '../model/productmodel.dart';

class CartItem {
  final Product product;
  final int size;
  int quantity;

  CartItem({
    required this.product,
    required this.size,
    this.quantity = 1,
  });
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  void addToCart(Product product, int size) {
    // Kiểm tra nếu sản phẩm cùng size đã tồn tại thì tăng số lượng
    final index = _items.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );

    if (index >= 0) {
      _items[index].quantity += 1;
    } else {
      _items.add(CartItem(product: product, size: size));
    }

    notifyListeners();
  }

  int get itemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  void removeItem(Product product, int size) {
    _items.removeWhere(
      (item) => item.product.id == product.id && item.size == size,
    );
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
