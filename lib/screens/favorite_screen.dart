import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/model/productmodel.dart';
import '../data/service/productservice.dart';
import '../data/provider/cart_provider.dart';
import '../data/provider/favorite_provider.dart';
import 'home_screen.dart'; // <-- QUAN TRỌNG: import HomeScreen để điều hướng

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  late Future<List<Product>> _products;

  @override
  void initState() {
    super.initState();
    _products = ProductService().loadProducts();
  }

  Future<void> _showSizePicker(Product product) async {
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
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: Colors.blue,
                    backgroundColor: Colors.grey.shade200,
                    onSelected: (_) => setState(() => tempSize = size),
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
    final favProvider = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách yêu thích'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Quay lại HomeScreen và reset stack
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
            );
          },
        ),
      ),
      body: FutureBuilder<List<Product>>(
        future: _products,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final favoriteProducts =
              snapshot.data!
                  .where((p) => favProvider.favoriteIds.contains(p.id))
                  .toList();

          if (favoriteProducts.isEmpty) {
            return const Center(
              child: Text('Bạn chưa yêu thích sản phẩm nào.'),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favoriteProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.65, // Giảm tỷ lệ này xuống để ô cao hơn
            ),
            itemBuilder: (context, index) {
              final product = favoriteProducts[index];
              final isFav = favProvider.isFavorite(product.id);

              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade200),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            product.image,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) => const Center(
                                  child: Icon(Icons.broken_image),
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${product.price}đ',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => favProvider.toggleFavorite(product.id),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : Colors.grey,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showSizePicker(product),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.lightBlueAccent,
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
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
