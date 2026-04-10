class Product {
  final String id;
  final String itemName;
  final int price;
  final String description;
  final String sellerEmail; // Access is granted only via verified emails 
  final String category; // e.g., Books, Electronics [cite: 10, 31]

  Product({
    required this.id,
    required this.itemName,
    required this.price,
    required this.description,
    required this.sellerEmail,
    required this.category,
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    return Product(
      id: id,
      itemName: data['itemName'] ?? '',
      price: data['price'] ?? 0,
      description: data['description'] ?? '',
      sellerEmail: data['sellerEmail'] ?? '',
      category: data['category'] ?? 'General',
    );
  }
}