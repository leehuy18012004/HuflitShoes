import 'package:http/http.dart' as http;
import '../service/mock_api.dart';
import '../model/productmodel.dart';

class ProductService {
  Future<List<Product>> loadProducts() async {
    return MockApi().loadProducts();
  }
}
