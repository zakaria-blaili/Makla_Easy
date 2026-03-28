import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/data/models/restaurant_model.dart'; // Your model
import 'auth_provider.dart'; // The file we just defined above

// Central provider for the Firestore instance
final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);

// --- This was my "3.a" ---
/// Streams the list of favorite restaurant *IDs* for the current user.
final favoritesProvider = StreamProvider<List<String>>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final user = ref.watch(authStateProvider).value;

  if (user == null) {
    return Stream.value([]);
  }

  final docStream = firestore.collection('users').doc(user.uid).snapshots();

  return docStream.map((doc) {
    if (!doc.exists || doc.data() == null) {
      return [];
    }
    final data = doc.data()!;
    return List<String>.from(data['favoriteRestaurantIds'] ?? []);
  });
});

// --- This was my "3.b" ---
/// Uses the list of IDs from `favoritesProvider` to fetch the
/// actual Restaurant objects.
final favoriteRestaurantsProvider = StreamProvider<List<Restaurant>>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final favoriteIds = ref.watch(favoritesProvider).value;

  if (favoriteIds == null || favoriteIds.isEmpty) {
    return Stream.value([]);
  }

  final queryStream = firestore
      .collection('restaurants')
      .where(FieldPath.documentId, whereIn: favoriteIds)
      .snapshots();

  return queryStream.map((snapshot) {
    return snapshot.docs.map((doc) {
      final map = doc.data();
      map['id'] = doc.id;
      return Restaurant.fromMap(map);
    }).toList();
  });
});

// --- This is the Notifier to add/remove favorites ---
final favoritesNotifierProvider =
    StateNotifierProvider<FavoritesNotifier, List<String>>((ref) {
  final favorites = ref.watch(favoritesProvider).value ?? [];
  return FavoritesNotifier(ref, favorites);
});

class FavoritesNotifier extends StateNotifier<List<String>> {
  final Ref _ref;
  FavoritesNotifier(this._ref, List<String> initialState) : super(initialState);

  Future<void> toggleFavorite(String restaurantId) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final firestore = _ref.read(firestoreProvider);
    final userDocRef = firestore.collection('users').doc(user.uid);

    if (state.contains(restaurantId)) {
      await userDocRef.set({
        'favoriteRestaurantIds': FieldValue.arrayRemove([restaurantId])
      }, SetOptions(merge: true));
      state = [
        for (final id in state)
          if (id != restaurantId) id
      ];
    } else {
      await userDocRef.set({
        'favoriteRestaurantIds': FieldValue.arrayUnion([restaurantId])
      }, SetOptions(merge: true));
      state = [...state, restaurantId];
    }
  }
}