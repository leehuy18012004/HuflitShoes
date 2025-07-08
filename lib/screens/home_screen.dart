import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/model/productmodel.dart';
import '../data/service/productservice.dart';
import '../data/provider/cart_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _notifications = [
  {
    'title': 'Khuyến mãi lớn cuối tuần!',
    'content': 'Giảm giá đến 50% cho tất cả sản phẩm.',
    'read': false,
    'time': '2 giờ trước',
  },
  {
    'title': 'Đơn hàng đã được xác nhận',
    'content': 'Cảm ơn bạn đã đặt hàng tại HUFLIT Shoes.',
    'read': false,
    'time': '1 ngày trước',
  },
  {
    'title': 'Nhận ưu đãi sinh nhật',
    'content': 'Chúc mừng sinh nhật! Nhận ngay mã giảm giá 100k.',
    'read': true,
    'time': '3 ngày trước',
  },
];
  int _selectedIndex = 0;
  late Future<List<Product>> _products;
  bool _showBanner = true;

  Set<String> selectedBrands = {};
  Set<String> selectedColors = {};
  Set<String> selectedGenders = {};
  Set<String> selectedPrices = {};
  bool saleOnly = false;
  Set<String> selectedTypes = {};

  TextEditingController _searchController = TextEditingController();
  List<Product> _suggestions = [];
  List<Product> allProducts = []; // chứa toàn bộ sản phẩm gốc
  List<Product> displayedProducts = []; // chứa danh sách sản phẩm sau khi lọc

  List<Product> filteredProducts = [];

  @override
  void initState() {
    super.initState();
    _products = ProductService().loadProducts().then((products) {
      allProducts = products;
      filteredProducts = products;
      return products;
    });
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _applyFilters() {
    final filtered =
        allProducts.where((product) {
          final matchesBrand =
              selectedBrands.isEmpty || selectedBrands.contains(product.brand);

          final matchesColor =
              selectedColors.isEmpty ||
              selectedColors.contains(product.color.toLowerCase());

          final matchesGender =
              selectedGenders.isEmpty ||
              (product.gender != null &&
                  selectedGenders.contains(product.gender.toLowerCase()));

          final matchesType =
              selectedTypes.isEmpty ||
              (product.type != null &&
                  selectedTypes.contains(product.type.toLowerCase()));

          final matchesPrice =
              selectedPrices.isEmpty ||
              selectedPrices.any((priceRange) {
                int price = product.price;
                switch (priceRange.trim()) {
                  case '< 1 triệu':
                    return price < 1000000;
                  case '1–2 triệu':
                  case '1-2 triệu':
                    return price >= 1000000 && price <= 2000000;
                  case '2–5 triệu':
                  case '2-5 triệu':
                    return price > 2000000 && price <= 5000000;
                  case '> 5 triệu':
                    return price > 5000000;
                  default:
                    return true;
                }
              });

          final matchesSale = !saleOnly || product.sale == true;

          return matchesBrand &&
              matchesColor &&
              matchesGender &&
              matchesType &&
              matchesPrice &&
              matchesSale;
        }).toList();

    setState(() {
      displayedProducts = filtered;
    });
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
                          _applyFilters(); // Gọi hàm lọc ở đây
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

  void _showSizePicker(Product product) async {
    int? selectedSize = await showDialog<int>(
      context: context,
      builder: (context) {
        int? tempSize;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Chọn size giày'),
              content: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(8, (index) {
                  int size = 38 + index;
                  bool isSelected = tempSize == size;

                  return ChoiceChip(
                    label: Text(
                      size.toString(),
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: Colors.blue,
                    backgroundColor: Colors.grey.shade200,
                    onSelected: (_) {
                      setState(() => tempSize = size);
                    },
                  );
                }),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Huỷ'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, tempSize),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );

    if (selectedSize != null) {
      Provider.of<CartProvider>(
        context,
        listen: false,
      ).addToCart(product, selectedSize);
    }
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
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart, color: Colors.black),
                    onPressed: () => Navigator.pushNamed(context, '/cart'),
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: Stack(
  children: [
    IndexedStack(
      index: _selectedIndex,
      children: [
        // Trang chủ
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'Tìm kiếm giày...',
                                  prefixIcon: const Icon(Icons.search),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onChanged: (value) {
                                  final keyword = value.toLowerCase();
                                  setState(() {
                                    _suggestions =
                                        allProducts.where((product) {
                                          return product.name
                                                  .toLowerCase()
                                                  .contains(keyword) ||
                                              product.brand
                                                  .toLowerCase()
                                                  .contains(keyword);
                                        }).toList();
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.filter_alt_outlined),
                              onPressed: () => _showFilterPanel(context),
                            ),
                          ],
                        ),
                        if (_suggestions.isNotEmpty)
                          Container(
                            height: 200,
                            child: ListView.builder(
                              itemCount: _suggestions.length,
                              itemBuilder: (context, index) {
                                final suggestion = _suggestions[index];
                                return ListTile(
                                  title: Text(suggestion.name),
                                  subtitle: Text(suggestion.brand),
                                  onTap: () {
                                    setState(() {
                                      _searchController.text =
                                          suggestion.name;
                                      _suggestions.clear();
                                      filteredProducts = [suggestion];
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  itemCount: filteredProducts.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.7,
                      ),
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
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
                          child: GestureDetector(
                            onTap: () => _showSizePicker(product),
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
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // Xu hướng
        const Center(child: Text('Trang Xu hướng')),
        // Live
        const Center(child: Text('Trang Live')),
        // Thông báo
        // Thông báo
Container(
  color: Colors.grey.shade100,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
        child: Row(
          children: [
            Icon(Icons.notifications_active, color: Colors.blue.shade700, size: 28),
            const SizedBox(width: 10),
            const Text(
              'Thông báo',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: _notifications.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_off, size: 60, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    const Text(
                      'Không có thông báo nào',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  return Dismissible(
                    key: ValueKey(notification['title'] + notification['time']),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      color: Colors.redAccent,
                      child: const Icon(Icons.delete, color: Colors.white, size: 28),
                    ),
                    onDismissed: (_) {
                      setState(() {
                        _notifications.removeAt(index);
                      });
                    },
                    child: Card(
                      elevation: notification['read'] ? 1 : 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      color: notification['read'] ? Colors.white : Colors.blue.shade50,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: notification['read'] ? Colors.grey.shade300 : Colors.blue,
                          child: Icon(
                            notification['read'] ? Icons.notifications_none : Icons.notifications,
                            color: notification['read'] ? Colors.grey : Colors.white,
                          ),
                        ),
                        title: Text(
                          notification['title'],
                          style: TextStyle(
                            fontWeight: notification['read'] ? FontWeight.normal : FontWeight.bold,
                            color: notification['read'] ? Colors.black54 : Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          notification['content'],
                          style: TextStyle(
                            color: notification['read'] ? Colors.grey : Colors.black87,
                          ),
                        ),
                        trailing: Text(
                          notification['time'],
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        onTap: () {
                          setState(() {
                            _notifications[index]['read'] = true;
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
    ],
  ),
),
        // Tôi
        const Center(child: Text('Trang Cá nhân')),
      ],
    ),
    if (_showBanner && _selectedIndex == 0)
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
