import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/order_model.dart';
import 'auth_provider.dart';

// Stream provider to watch user's orders
final ordersProvider = StreamProvider<List<Order>>((ref) {
  final firestore = FirebaseFirestore.instance;
  final user = ref.watch(authStateProvider).value;

  if (user == null) {
    return Stream.value([]);
  }

  return firestore
      .collection('orders')
      .where('userId', isEqualTo: user.uid)
      .snapshots()
      .map((snapshot) {
    final list = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return Order.fromMap(data);
    }).toList();
    
    // Sort locally to avoid needing a Firestore composite index (userId + createdAt)
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  });
});

// Notifier for creating orders
class OrdersNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  OrdersNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> placeOrder({
    required List<OrderItem> items,
    required double subtotal,
    required double deliveryFee,
    String? deliveryAddress,
    String paymentMethod = 'Cash on Delivery',
  }) async {
    state = const AsyncValue.loading();

    try {
      final user = _ref.read(authStateProvider).value;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final firestore = FirebaseFirestore.instance;
      final orderRef = firestore.collection('orders').doc();

      final order = Order(
        id: orderRef.id,
        userId: user.uid,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: subtotal + deliveryFee,
        status: 'pending',
        createdAt: DateTime.now(),
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
      );

      await orderRef.set(order.toMap());
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> cancelOrder(String orderId) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(authStateProvider).value;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final firestore = FirebaseFirestore.instance;
      // You can either delete() or update status: 'cancelled'
      // The user requested to delete the order so it disappears.
      await firestore.collection('orders').doc(orderId).delete();
      
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

final ordersNotifierProvider =
    StateNotifierProvider<OrdersNotifier, AsyncValue<void>>(
  (ref) => OrdersNotifier(ref),
);
