import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/core/enums/payment_method.dart';
import '../../data/models/offer_model.dart';
import 'auth_provider.dart';

const int maxCartQuantity = 10;

class CartItem {
  final Offer offer;
  int quantity;
  CartItem({required this.offer, this.quantity = 1});

  Map<String, dynamic> toMap() {
    return {
      'offerId': offer.id,
      'offerData': offer.toMap(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      offer: Offer.fromMap(map['offerData']),
      quantity: map['quantity'] ?? 1,
    );
  }
}

// Stream provider to watch cart items from Firestore
final cartStreamProvider = StreamProvider<List<CartItem>>((ref) {
  final firestore = FirebaseFirestore.instance;
  final user = ref.watch(authStateProvider).value;

  if (user == null) {
    return Stream.value([]);
  }

  return firestore
      .collection('users')
      .doc(user.uid)
      .collection('cart')
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return CartItem.fromMap(doc.data());
    }).toList();
  });
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  final Ref _ref;

  CartNotifier(this._ref) : super([]) {
    _loadCart();
  }

  void _loadCart() {
    _ref.listen(cartStreamProvider, (previous, next) {
      next.whenData((cartItems) {
        state = cartItems;
      });
    });
  }

  Future<void> addToCart(Offer offer) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    final cartRef = firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(offer.id);

    final doc = await cartRef.get();
    if (doc.exists) {
      final currentQuantity = doc.data()?['quantity'] ?? 1;
      if (currentQuantity >= maxCartQuantity) return; // LIMIT

      await cartRef.update({'quantity': currentQuantity + 1});
    } else {
      final cartItem = CartItem(offer: offer);
      await cartRef.set(cartItem.toMap());
    }
  }

  Future<void> removeFromCart(String offerId) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    await firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(offerId)
        .delete();
  }

  Future<void> clearCart() async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();

    final cartDocs = await firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .get();

    for (var doc in cartDocs.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  Future<void> increaseQuantity(String offerId) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    final cartRef = firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(offerId);

    final doc = await cartRef.get();
    if (doc.exists) {
      final currentQuantity = doc.data()?['quantity'] ?? 1;
      if (currentQuantity >= maxCartQuantity) return; // LIMIT

      await cartRef.update({'quantity': currentQuantity + 1});
    }
  }

  Future<void> decreaseQuantity(String offerId) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    final cartRef = firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(offerId);

    final doc = await cartRef.get();
    if (doc.exists) {
      final currentQuantity = doc.data()?['quantity'] ?? 1;
      if (currentQuantity > 1) {
        await cartRef.update({'quantity': currentQuantity - 1});
      } else {
        await cartRef.delete();
      }
    }
  }

  double get totalPrice =>
      state.fold(0, (sum, item) => sum + (item.offer.price * item.quantity));
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
    (ref) => CartNotifier(ref));
