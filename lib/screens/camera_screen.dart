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
  Product? matchedProduct;
  List<Product> allProducts = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    allProducts = await ProductService().loadProducts();
  }

  Future<void> pickImageWeb() async {
    final bytes = await ImagePickerWeb.getImageAsBytes();
    if (bytes != null) {
      setState(() {
        _imageBytes = bytes;
      });
      checkForMatch(bytes);
    }
  }

  void checkForMatch(Uint8List imageBytes) {
    // So sánh ảnh bằng tên tệp hoặc logic nhận diện tùy bạn mở rộng
    for (var product in allProducts) {
      if (product.image.contains("logo") ||
          product.image.toLowerCase().endsWith(".png")) {
        // Tạm thời kiểm tra theo tên file
        if (product.name.toLowerCase().contains("huflit shoes")) {
          setState(() {
            matchedProduct = product;
          });
          return;
        }
      }
    }
    // Nếu không tìm thấy
    setState(() {
      matchedProduct = null;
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: pickImageWeb,
                child: const Text("Tải ảnh lên"),
              ),
              const SizedBox(height: 20),
              if (_imageBytes != null) Image.memory(_imageBytes!, height: 200),
              const SizedBox(height: 20),
              if (matchedProduct != null)
                Column(
                  children: [
                    Image.asset(matchedProduct!.image, height: 100),
                    const SizedBox(height: 8),
                    Text("Tên sản phẩm: ${matchedProduct!.name}"),
                    Text("Giá: ${matchedProduct!.price} đ"),
                  ],
                )
              else if (_imageBytes != null)
                const Text("Sản phẩm này hiện chưa có trong cửa hàng."),
            ],
          ),
        ),
      ),
    );
  }
}
