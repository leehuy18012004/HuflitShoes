class Product {
  final String id;
  final String brand;
  final String name;
  final int price;
  final String image;
  final String description;
  final String gender;
  final String category;
  final String color;

  Product({
    required this.id,
    required this.brand,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
    required this.gender,
    required this.category,
    required this.color,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      brand: json['brand'],
      name: json['name'],
      price: json['price'],
      image: json['image'],
      description: json['description'],
      gender: json['gender'],
      category: json['category'],
      color: json['color'],
    );
  }
}
