// restaurant_providers.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/restaurant_model.dart';
import 'package:makla_easy/presentation/providers/location_provider.dart';

// Firestore instance provider
final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);

// StreamProvider to fetch ALL restaurants from Firestore (single source of truth)
final allRestaurantsProvider = StreamProvider<List<Restaurant>>((ref) {
  final firestore = ref.watch(firestoreProvider);

  return firestore.collection('restaurants').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) {
      final map = doc.data();
      map['id'] = doc.id;
      return Restaurant.fromMap(map);
    }).toList();
  });
});

// ── Search & Filter state ─────────────────────────────────────────────────────

/// Live text query typed in the search bar. Empty string = no filter.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// The currently selected category chip label. Null = show all categories.
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

/// Derived provider: applies search query + category filter + city filter
/// on top of the Firestore stream. Recomputes reactively whenever inputs change.
final filteredRestaurantsProvider = Provider<AsyncValue<List<Restaurant>>>((ref) {
  final all = ref.watch(allRestaurantsProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryProvider);
  
  // Extract user's current exact location components
  final locationString = ref.watch(locationProvider).toLowerCase();
  
  // Split the location into parts to capture both SubLocality (El Harrach) and Locality (Algiers)
  // We ignore the country (Algeria) so we don't accidentally match every restaurant in the country.
  final locationParts = locationString
      .split(',')
      .map((s) => s.trim())
      .where((s) => 
          s.isNotEmpty && 
          s != 'algeria' && 
          s != 'الجزائر' && 
          s != 'unknown' && 
          !s.contains('fetching') && 
          !s.contains('unavailable'))
      .toList();

  return all.whenData((restaurants) {
    return restaurants.where((r) {
      // Text match: name or location contains the query
      final matchesQuery = query.isEmpty ||
          r.name.toLowerCase().contains(query) ||
          r.location.toLowerCase().contains(query);

      // Category match: if a category is selected, the restaurant name or
      // type must loosely match
      final matchesCategory = category == null ||
          r.name.toLowerCase().contains(category.toLowerCase()) ||
          r.location.toLowerCase().contains(category.toLowerCase());
          
      // Region match: Only show restaurants located in the user's broader city or neighborhood.
      bool matchesRegion = locationParts.isEmpty; // fallback to show all if location is unknown
      
      if (!matchesRegion) {
        String rLoc = r.location.toLowerCase();
        // Handle common cross-language API mismatches for Algiers
        if (rLoc.contains('algiers')) rLoc += ' alger';
        if (rLoc.contains('alger')) rLoc += ' algiers';

        for (String part in locationParts) {
          if (part == 'algiers') part = 'alger';
          if (rLoc.contains(part)) {
            matchesRegion = true;
            break; // found a match (e.g., both share "Algiers"), stop checking
          }
        }
      }

      return matchesQuery && matchesCategory && matchesRegion;
    }).toList();
  });
});

// ── Local favorites notifier (legacy — kept for backward compat) ──────────────
class FavoritesNotifier extends StateNotifier<List<String>> {
  FavoritesNotifier() : super([]);

  void toggleFavorite(String id) {
    if (state.contains(id)) {
      state = state.where((favId) => favId != id).toList();
    } else {
      state = [...state, id];
    }
  }

  bool isFavorite(String id) => state.contains(id);
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, List<String>>(
  (ref) => FavoritesNotifier(),
);
