// In offers_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/data/models/offer_model.dart';
import 'package:makla_easy/presentation/providers/restaurant_providers.dart'; // Your model

final offersProvider = StreamProvider.autoDispose.family<List<Offer>, String>((ref, restaurantId) {
  final firestore = ref.watch(firestoreProvider);
  
  // Query the 'offers' collection where 'restaurantId' matches
  final stream = firestore
      .collection('offers')
      .where('restaurantId', isEqualTo: restaurantId)
      .snapshots();

  // Map the documents to your Offer model
  return stream.map((snapshot) {
    return snapshot.docs.map((doc) {
      final map = doc.data();
      map['id'] = doc.id;
      return Offer.fromMap(map);
    }).toList();
  });
});