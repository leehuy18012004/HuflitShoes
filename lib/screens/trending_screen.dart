import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../data/model/productmodel.dart';
import '../data/service/productservice.dart';
import '../data/provider/cart_provider.dart';
import 'dart:math';

class TrendingScreen extends StatefulWidget {
  const TrendingScreen({super.key});

  @override
  State<TrendingScreen> createState() => _TrendingScreenState();
}

class _TrendingScreenState extends State<TrendingScreen> {
  late Future<List<Product>> _products;

  @override
  void initState() {
    super.initState();
    _products = ProductService().loadProducts();
  }

  String _fmt(int v) => NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'đ',
    decimalDigits: 0,
  ).format(v);

  void _pickSize(Product p) async {
    int? sz = await showDialog<int>(
      context: context,
      builder: (c) {
        int? tmp;
        return StatefulBuilder(
          builder: (c, setState) {
            return AlertDialog(
              title: const Text('Chọn size'),
              content: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(8, (i) {
                  int s = 38 + i;
                  bool sel = tmp == s;
                  return ChoiceChip(
                    label: Text(s.toString()),
                    selected: sel,
                    selectedColor: Colors.blue,
                    onSelected: (_) => setState(() => tmp = s),
                  );
                }),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c),
                  child: const Text('Huỷ'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(c, tmp),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );
    if (sz != null) {
      Provider.of<CartProvider>(context, listen: false).addToCart(p, sz);
    }
  }

  Widget _card(Product p) => Stack(
    children: [
      Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Image.asset(p.image, fit: BoxFit.contain)),
            const SizedBox(height: 8),
            Text(
              p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              _fmt(p.price),
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      Positioned(
        right: 8,
        bottom: 8,
        child: GestureDetector(
          onTap: () => _pickSize(p),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue,
            ),
            padding: const EdgeInsets.all(6),
            child: const Icon(Icons.add, color: Colors.white, size: 18),
          ),
        ),
      ),
    ],
  );

  Widget _section(String title, List<Product> list) =>
      list.isEmpty
          ? const SizedBox.shrink()
          : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 12),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                itemBuilder: (c, i) => _card(list[i]),
              ),
            ],
          );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _products,
      builder: (c, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final all = List<Product>.from(snap.data!);
        all.shuffle(Random());
        final taken = <String>{};

        List<Product> takeWhere(bool Function(Product) f, [int? limit]) {
          final res = <Product>[];
          for (final p in all) {
            if (taken.contains(p.name)) continue;
            if (f(p)) {
              res.add(p);
              taken.add(p.name);
              if (limit != null && res.length >= limit) break;
            }
          }
          return res;
        }

        final top3 = takeWhere((p) => p.sale == true, 3);
        if (top3.length < 3) {
          top3.addAll(takeWhere((p) => true, 3 - top3.length));
        }

        var white = takeWhere((p) => p.color.toLowerCase().contains('trắng'));
        if (white.isEmpty) {
          white = takeWhere((p) => true, 4);
        }

        final male = takeWhere((p) => p.gender.toLowerCase() == 'nam');
        final female = takeWhere((p) => p.gender.toLowerCase() == 'nữ');

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _section('Top 3 hôm nay', top3),
              _section('Màu trắng thời trang', white),
              _section('Dành cho Nam', male),
              _section('Dành cho Nữ', female),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
