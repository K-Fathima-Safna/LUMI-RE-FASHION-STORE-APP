
// Models — Phase 1 (static mock data, no Firebase)


class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final double? originalPrice;
  final double rating;
  final int reviewCount;
  final List<String> sizes;
  final List<String> colors;
  final bool isNewArrival;
  final bool isFeatured;
  final String imageUrl; // This must NOT be nullable

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.originalPrice,
    this.rating = 0,
    this.reviewCount = 0,
    this.sizes = const [],
    this.colors = const [],
    this.isNewArrival = false,
    this.isFeatured = false,
    required this.imageUrl, // Every product MUST have this
  });

  factory Product.fromJson(Map<String, dynamic> json, String documentId) {
    return Product(
      id: documentId,
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      originalPrice: json['originalPrice'] != null ? (json['originalPrice']).toDouble() : null,
      rating: (json['rating'] ?? 0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      sizes: List<String>.from(json['sizes'] ?? []),
      colors: List<String>.from(json['colors'] ?? []),
      isNewArrival: json['isNewArrival'] ?? false,
      isFeatured: json['isFeatured'] ?? false,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'rating': rating,
      'reviewCount': reviewCount,
      'sizes': sizes,
      'colors': colors,
      'isNewArrival': isNewArrival,
      'isFeatured': isFeatured,
      'imageUrl': imageUrl,
    };
  }

  bool get isOnSale => originalPrice != null && originalPrice! > price;
  int get discountPercent => isOnSale
      ? (((originalPrice! - price) / originalPrice!) * 100).round()
      : 0;
}

class CartItem {
  final Product product;
  final String selectedSize;
  int quantity;

  CartItem({required this.product, required this.selectedSize, this.quantity = 1});

  double get totalPrice => product.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'productName': product.name,
      'price': product.price,
      'selectedSize': selectedSize,
      'quantity': quantity,
      'totalPrice': totalPrice,
    };
  }
}

class OrderModel {
  final String? id;
  final String name;
  final String phone;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String postalCode;
  final String paymentMethod;
  final List<CartItem> items;
  final double totalAmount;
  final DateTime? createdAt;

  OrderModel({
    this.id,
    required this.name,
    required this.phone,
    required this.addressLine1,
    this.addressLine2 = '',
    required this.city,
    required this.postalCode,
    required this.paymentMethod,
    required this.items,
    required this.totalAmount,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'postalCode': postalCode,
      'paymentMethod': paymentMethod,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}

class UserProfile {
  final String name;
  final String email;
  final String phone;

  const UserProfile({required this.name, required this.email, required this.phone});

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }
}

class MockData {
  MockData._();

  static const List<String> categories = [
    'All', 'Women', 'Men', 'Kids', 'Bags', 'Shoes', 'Accessories'
  ];
}

class WishlistManager {
  static final List<Product> _wishlist = [];

  static List<Product> get items => List.unmodifiable(_wishlist);

  static bool isWishlisted(Product p) => _wishlist.any((item) => item.id == p.id);

  static void toggle(Product p) {
    final index = _wishlist.indexWhere((item) => item.id == p.id);
    if (index >= 0) {
      _wishlist.removeAt(index);
    } else {
      _wishlist.add(p);
    }
  }

  static void add(Product p) {
    if (!isWishlisted(p)) {
      _wishlist.add(p);
    }
  }

  static void remove(Product p) {
    _wishlist.removeWhere((item) => item.id == p.id);
  }
}