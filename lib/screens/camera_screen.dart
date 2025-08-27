import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker_web/image_picker_web.dart';
import '../data/model/productmodel.dart';
import '../data/service/productservice.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  Uint8List? _imageBytes;
  String? _imageFileName;
  Product? matchedProduct;
  List<Product> allProducts = [];
  String _resultMessage = '';

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    allProducts = await ProductService().loadProducts();
  }

  Future<void> pickImageWeb() async {
    final mediaData = await ImagePickerWeb.getImageInfo;
    if (mediaData != null && mediaData.data != null) {
      setState(() {
        _imageBytes = mediaData.data;
        _imageFileName = mediaData.fileName?.toLowerCase();
        _resultMessage = "Đang kiểm tra...";
      });
      await checkForMatch();
    }
  }

  /// Chuyển từ mã hex sang tên màu tiếng Việt
  String getColorNameFromHex(String hex) {
    final colorMap = {
      '#ff0000': 'Đỏ',
      '#00ff00': 'Xanh lá',
      '#0000ff': 'Xanh dương',
      '#ffff00': 'Vàng',
      '#ffa500': 'Cam',
      '#800080': 'Tím',
      '#ffffff': 'Trắng',
      '#000000': 'Đen',
      '#808080': 'Xám',
      '#a52a2a': 'Nâu',
    };

    String cleanHex = hex.trim().toLowerCase();
    if (!cleanHex.startsWith('#')) cleanHex = '#$cleanHex';

    if (colorMap.containsKey(cleanHex)) return colorMap[cleanHex]!;

    return _findNearestColor(cleanHex, colorMap);
  }

  /// Tìm màu gần nhất nếu hex không khớp 100%
  String _findNearestColor(String hex, Map<String, String> colorMap) {
    int r1 = int.parse(hex.substring(1, 3), radix: 16);
    int g1 = int.parse(hex.substring(3, 5), radix: 16);
    int b1 = int.parse(hex.substring(5, 7), radix: 16);

    String nearestColorName = hex;
    double minDistance = double.infinity;

    colorMap.forEach((mapHex, name) {
      int r2 = int.parse(mapHex.substring(1, 3), radix: 16);
      int g2 = int.parse(mapHex.substring(3, 5), radix: 16);
      int b2 = int.parse(mapHex.substring(5, 7), radix: 16);

      double distance = sqrt(
        pow(r1 - r2, 2) + pow(g1 - g2, 2) + pow(b1 - b2, 2),
      );

      if (distance < minDistance) {
        minDistance = distance;
        nearestColorName = name;
      }
    });

    return nearestColorName;
  }

  Future<void> checkForMatch() async {
    if (_imageFileName == null) return;

    for (var product in allProducts) {
      final imageNameInJson = product.image.toLowerCase();
      if (imageNameInJson.contains(_imageFileName!)) {
        setState(() {
          matchedProduct = product;
          _resultMessage = "✅ Sản phẩm có trong cửa hàng.";
        });
        return;
      }
    }

    setState(() {
      matchedProduct = null;
      _resultMessage = "❌ Sản phẩm này hiện chưa có trong cửa hàng.";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        title: const Text(
          'Chọn ảnh sản phẩm',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: pickImageWeb,
                child: const Text("Tải ảnh lên"),
              ),
              const SizedBox(height: 20),
              if (_imageBytes != null) Image.memory(_imageBytes!, height: 200),
              const SizedBox(height: 20),
              if (_resultMessage.isNotEmpty)
                Text(
                  _resultMessage,
                  style: TextStyle(
                    fontSize: 16,
                    color:
                        _resultMessage.contains("✅")
                            ? Colors.green
                            : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (matchedProduct != null) ...[
                const SizedBox(height: 10),
                Image.asset(matchedProduct!.image, height: 120),
                const SizedBox(height: 8),
                Text("Tên sản phẩm: ${matchedProduct!.name}"),
                Text("Hãng: ${matchedProduct!.brand}"),
                Text(
                  "Màu: ${getColorNameFromHex(matchedProduct!.color)} (${matchedProduct!.color})",
                ),
                Text("Giá: ${matchedProduct!.price} đ"),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
