import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/provider/order_provider.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = Provider.of<OrderProvider>(context).orders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng của tôi'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body:
          orders.isEmpty
              ? const Center(child: Text('Bạn chưa có đơn hàng nào.'))
              : ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.all(12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ngày đặt: ${order.date.day}/${order.date.month}/${order.date.year}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Column(
                            children:
                                order.items.map((item) {
                                  return ListTile(
                                    leading: Image.asset(
                                      item.product.image,
                                      width: 50,
                                    ),
                                    title: Text(item.product.name),
                                    subtitle: Text(
                                      'Size: ${item.size} - SL: ${item.quantity}',
                                    ),
                                    trailing: Text(
                                      '${item.product.price * item.quantity}đ',
                                    ),
                                  );
                                }).toList(),
                          ),
                          const Divider(),
                          Text('Tổng gốc: ${order.originalTotal}đ'),
                          Text(
                            'Giảm giá: -${order.discountAmount.toInt()}đ',
                            style: const TextStyle(color: Colors.green),
                          ),
                          Text(
                            'Thành tiền: ${order.finalTotal}đ',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
