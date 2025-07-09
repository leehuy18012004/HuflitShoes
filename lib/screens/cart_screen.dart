import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/provider/cart_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _voucherController = TextEditingController();
  String? _selectedPayment;
  double discountAmount = 0;
  bool voucherApplied = false;
  bool _showApplyButton = false;

  void _showOverlayMessage(String message, {Color color = Colors.redAccent}) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder:
          (context) => Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
    );
    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), () => overlayEntry.remove());
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final items = cart.items;
    int baseTotal = cart.totalPrice;
    int finalTotal = (baseTotal - discountAmount).clamp(0, baseTotal).toInt();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body:
          items.isEmpty
              ? const Center(
                child: Text(
                  'Chưa có sản phẩm nào trong giỏ hàng.',
                  style: TextStyle(fontSize: 16),
                ),
              )
              : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final product = item.product;
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                product.image,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Size: ${item.size}'),
                                Text('Giá: ${product.price}đ'),
                                Row(
                                  children: [
                                    const Text('Màu: '),
                                    Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: product.colorCode,
                                        border: Border.all(
                                          color: Colors.black12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove),
                                      onPressed: () {
                                        cart.decreaseQuantity(
                                          product,
                                          item.size,
                                        );
                                      },
                                    ),
                                    Text('${item.quantity}'),
                                    IconButton(
                                      icon: const Icon(Icons.add),
                                      onPressed: () {
                                        cart.increaseQuantity(
                                          product,
                                          item.size,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                cart.removeFromCart(product, item.size);
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            TextField(
                              controller: _voucherController,
                              decoration: const InputDecoration(
                                labelText: 'Mã giảm giá',
                                prefixIcon: Icon(
                                  Icons.local_offer_outlined,
                                  color: Colors.deepOrange,
                                ),
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _showApplyButton = value.trim().isNotEmpty;
                                });
                              },
                            ),
                            if (_showApplyButton)
                              Positioned(
                                right: 8,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    backgroundColor: Colors.lightBlueAccent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () {
                                    String code =
                                        _voucherController.text.trim();
                                    if (code == 'HUFLIT10' && !voucherApplied) {
                                      setState(() {
                                        discountAmount = baseTotal * 0.1;
                                        voucherApplied = true;
                                      });
                                      _showOverlayMessage(
                                        "Áp dụng mã giảm giá thành công!",
                                        color: Colors.lightBlueAccent,
                                      );
                                    } else {
                                      _showOverlayMessage(
                                        "Mã không hợp lệ hoặc đã dùng rồi",
                                      );
                                    }
                                  },
                                  child: const Text(
                                    'Áp dụng',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (voucherApplied)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Giảm: -${discountAmount.toInt()}đ',
                              style: const TextStyle(color: Colors.green),
                            ),
                          ),
                        const SizedBox(height: 16),
                        Row(
                          children: const [
                            Icon(Icons.location_on, color: Colors.redAccent),
                            SizedBox(width: 8),
                            Text('Địa chỉ nhận hàng'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            hintText: 'Nhập địa chỉ cụ thể...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: const [
                            Icon(Icons.payment, color: Colors.teal),
                            SizedBox(width: 8),
                            Text('Phương thức thanh toán'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _selectedPayment,
                          items: [
                            DropdownMenuItem(
                              value: 'Ví Momo',
                              child: Row(
                                children: [
                                  Image.asset(
                                    'assets/images/momo.png',
                                    width: 24,
                                    height: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Ví Momo'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Thẻ tín dụng',
                              child: Row(
                                children: [
                                  Image.asset(
                                    'assets/images/creditcard.jpg',
                                    width: 24,
                                    height: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Thẻ tín dụng'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Thanh toán khi nhận hàng',
                              child: Row(
                                children: [
                                  Image.asset(
                                    'assets/images/COD.jpg',
                                    width: 24,
                                    height: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Thanh toán khi nhận hàng'),
                                ],
                              ),
                            ),
                          ],
                          onChanged:
                              (value) =>
                                  setState(() => _selectedPayment = value),
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Tổng cộng:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${finalTotal}đ',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed:
                                baseTotal == 0
                                    ? null
                                    : () {
                                      if (_addressController.text.isEmpty ||
                                          _selectedPayment == null) {
                                        _showOverlayMessage(
                                          'Vui lòng nhập địa chỉ và chọn phương thức thanh toán',
                                        );
                                        return;
                                      }
                                      _showOverlayMessage(
                                        'Đặt hàng thành công!',
                                        color: Colors.lightBlueAccent,
                                      );
                                      cart.clearCart();
                                      setState(() {
                                        discountAmount = 0;
                                        voucherApplied = false;
                                        _voucherController.clear();
                                        _showApplyButton = false;
                                        _addressController.clear();
                                        _selectedPayment = null;
                                      });
                                    },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Đặt hàng'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
