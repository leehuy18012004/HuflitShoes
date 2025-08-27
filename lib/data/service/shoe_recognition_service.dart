import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ShoeRecognitionService {
  final String apiKey = 'API_KEY_CỦA_BẠN';
  final String apiSecret = 'API_SECRET_CỦA_BẠN';

  Future<Map<String, dynamic>> identifyShoe(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    // Gọi API nhận diện nhãn (hãng giày)
    final tagResponse = await http.post(
      Uri.parse("https://api.imagga.com/v2/tags"),
      headers: {
        "Authorization":
            "Basic ${base64Encode(utf8.encode('$apiKey:$apiSecret'))}",
      },
      body: {"image_base64": base64Image},
    );

    if (tagResponse.statusCode != 200) {
      throw Exception('Tag API lỗi: ${tagResponse.statusCode}');
    }

    // Gọi API nhận diện màu sắc
    final colorResponse = await http.post(
      Uri.parse("https://api.imagga.com/v2/colors"),
      headers: {
        "Authorization":
            "Basic ${base64Encode(utf8.encode('$apiKey:$apiSecret'))}",
      },
      body: {"image_base64": base64Image},
    );

    if (colorResponse.statusCode != 200) {
      throw Exception('Color API lỗi: ${colorResponse.statusCode}');
    }

    final tagData = jsonDecode(tagResponse.body);
    final colorData = jsonDecode(colorResponse.body);

    return {
      "tags": tagData['result']['tags'],
      "colors": colorData['result']['colors']['image_colors'],
    };
  }
}
