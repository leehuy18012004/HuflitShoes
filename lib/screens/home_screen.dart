import 'package:flutter/material.dart';
import '../data/model/productmodel.dart';
import '../data/service/productservice.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late Future<List<Product>> _products;
  bool _showBanner = true;

  Set<String> selectedBrands = {};
  Set<String> selectedColors = {};
  Set<String> selectedGenders = {};
  Set<String> selectedPrices = {};
  bool saleOnly = false;
  Set<String> selectedTypes = {};

  @override
  void initState() {
    super.initState();
    _products = ProductService().loadProducts();
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _showFilterPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Widget buildChoiceChips(
              List<String> items,
              Set<String> selectedSet,
            ) {
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    items.map((item) {
                      final selected = selectedSet.contains(item);
                      return ChoiceChip(
                        label: Text(item),
                        selected: selected,
                        onSelected: (_) {
                          setModalState(() {
                            selected
                                ? selectedSet.remove(item)
                                : selectedSet.add(item);
                          });
                        },
                      );
                    }).toList(),
              );
            }

            Widget buildColorBoxes(
              List<Color> colors,
              Set<String> selectedSet,
            ) {
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    colors.map((color) {
                      final hex = color.value.toRadixString(16);
                      final selected = selectedSet.contains(hex);
                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            selected
                                ? selectedSet.remove(hex)
                                : selectedSet.add(hex);
                          });
                        },
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  selected ? Colors.black : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thương hiệu',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    buildChoiceChips([
                      'Nike',
                      'Adidas',
                      'Puma',
                    ], selectedBrands),
                    const SizedBox(height: 20),
                    const Text(
                      'Màu sắc',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    buildColorBoxes([
                      Colors.black,
                      Colors.white,
                      Colors.red,
                      Colors.blue,
                      Colors.green,
                      Colors.orange,
                    ], selectedColors),
                    const SizedBox(height: 20),
                    const Text(
                      'Giới tính',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    buildChoiceChips(['Nam', 'Nữ', 'Unisex'], selectedGenders),
                    const SizedBox(height: 20),
                    const Text(
                      'Giá',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    buildChoiceChips([
                      '< 1 triệu',
                      '1–2 triệu',
                      '2–5 triệu',
                      '> 5 triệu',
                    ], selectedPrices),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Text(
                          'Sale & Ưu đãi',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Switch(
                          value: saleOnly,
                          onChanged:
                              (val) => setModalState(() => saleOnly = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Loại giày',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    buildChoiceChips([
                      'Sneakers',
                      'Running',
                      'Casual',
                      'Sport',
                    ], selectedTypes),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() {}); // Refresh
                        },
                        child: const Text('Áp dụng bộ lọc'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'HUFLIT Shoes',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Tìm kiếm giày...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.filter_alt_outlined),
                      onPressed: () => _showFilterPanel(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: FutureBuilder<List<Product>>(
                    future: _products,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return const Center(
                          child: Text('Lỗi khi tải sản phẩm'),
                        );
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text('Không có sản phẩm'));
                      }

                      final products = snapshot.data!;
                      return GridView.builder(
                        itemCount: products.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.7,
                            ),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.grey.shade100,
                                ),
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Image.asset(
                                        product.image,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'BÁN CHẠY',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      product.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text('${product.price}đ'),
                                  ],
                                ),
                              ),
                              Positioned(
                                right: 8,
                                bottom: 8,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.blue,
                                  ),
                                  padding: const EdgeInsets.all(6),
                                  child: const Icon(
                                    Icons.add,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // BANNER NỔI
          if (_showBanner)
            Center(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/banner.png',
                      width: MediaQuery.of(context).size.width * 0.9,
                      height: MediaQuery.of(context).size.height * 0.24,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _showBanner = false),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Xu hướng',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'Live'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Thông báo',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Tôi'),
        ],
      ),
    );
  }
}
