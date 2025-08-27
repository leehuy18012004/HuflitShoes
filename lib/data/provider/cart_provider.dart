import 'package:flutter/material.dart';
import '../model/productmodel.dart';

class CartItem {
  final Product product;
  final int size;
  int quantity;

  CartItem({required this.product, required this.size, this.quantity = 1});
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  void addToCart(Product product, int size, [int quantity = 1]) {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );

    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, size: size, quantity: quantity));
    }

    notifyListeners();
  }

  int get itemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// ➕ Tăng số lượng
  void increaseQuantity(Product product, int size) {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );
    if (index != -1) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  /// ➖ Giảm số lượng (không nhỏ hơn 1)
  void decreaseQuantity(Product product, int size) {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );
    if (index != -1 && _items[index].quantity > 1) {
      _items[index].quantity--;
      notifyListeners();
    }
  }

  /// 🗑️ Xoá sản phẩm
  void removeFromCart(Product product, int size) {
    _items.removeWhere(
      (item) => item.product.id == product.id && item.size == size,
    );
    notifyListeners();
  }

  /// 💰 Tổng tiền
  int get totalPrice {
    return _items.fold(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );
  }

  /// 🧹 Xoá toàn bộ giỏ hàng
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
