import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/presentation/providers/auth_provider.dart';
import '../../presentation/providers/favorites_provider.dart';


// This notifier will expose the 'toggleFavorite' method
final favoritesNotifierProvider =
    StateNotifierProvider<FavoritesNotifier, List<String>>((ref) {
  // Listen to the stream provider and pass its value to the notifier
  final favorites = ref.watch(favoritesProvider).value ?? [];
  return FavoritesNotifier(ref, favorites);
});

class FavoritesNotifier extends StateNotifier<List<String>> {
  final Ref _ref;
  FavoritesNotifier(this._ref, List<String> initialState) : super(initialState);

  Future<void> toggleFavorite(String restaurantId) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return; // Not logged in

    final firestore = _ref.read(firestoreProvider);
    final userDocRef = firestore.collection('users').doc(user.uid);

    // Use FieldValue.arrayUnion/arrayRemove for atomic updates
    if (state.contains(restaurantId)) {
      // Remove from favorites
      await userDocRef.update({
        'favoriteRestaurantIds': FieldValue.arrayRemove([restaurantId])
      });
      // Optimistically update local state
      state = [
        for (final id in state)
          if (id != restaurantId) id
      ];
    } else {
      // Add to favorites
      await userDocRef.update({
        'favoriteRestaurantIds': FieldValue.arrayUnion([restaurantId])
      });
      // Optimistically update local state
      state = [...state, restaurantId];
    }
  }
}