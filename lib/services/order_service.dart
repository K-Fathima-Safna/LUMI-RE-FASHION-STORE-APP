import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collectionPath = 'orders';

  Future<void> placeOrder(OrderModel order) async {
    await _db.collection(_collectionPath).add(order.toMap());
  }

  Stream<List<OrderModel>> getOrders() {
    return _db
        .collection(_collectionPath)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        
        return OrderModel(
          id: doc.id,
          name: data['name'] ?? '',
          phone: data['phone'] ?? '',
          addressLine1: data['addressLine1'] ?? '',
          addressLine2: data['addressLine2'] ?? '',
          city: data['city'] ?? '',
          postalCode: data['postalCode'] ?? '',
          paymentMethod: data['paymentMethod'] ?? '',
          items: (data['items'] as List<dynamic>?)?.map((item) {
                // Safely convert item back to CartItem or handle if needed
                // For simplicity, we just need minimal data or we can construct CartItem with dummy Product
                return CartItem(
                  product: Product(
                    id: item['productId'] ?? '',
                    name: item['productName'] ?? 'Product',
                    category: '',
                    description: '',
                    price: (item['price'] ?? 0).toDouble(),
                    imageUrl: '',
                  ),
                  selectedSize: item['selectedSize'] ?? '',
                  quantity: item['quantity'] ?? 1,
                );
              }).toList() ?? [],
          totalAmount: (data['totalAmount'] ?? 0).toDouble(),
          createdAt: data['createdAt'] != null ? DateTime.parse(data['createdAt']) : null,
        );
      }).toList();
    });
  }
}
