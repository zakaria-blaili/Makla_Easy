import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/app_notification.dart';
import 'auth_provider.dart';

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final user = ref.watch(authStateProvider).value;

  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((doc) {
    if (!doc.exists || doc.data() == null) {
      return [];
    }
    final data = doc.data()!;
    // Trying both lowercase and exact match based on prompt 'list Notifications'
    final list = data['Notifications'] ?? data['notifications'] ?? [];
    
    final notifications = (list as List<dynamic>).map((item) {
      final map = Map<String, dynamic>.from(item);
      return AppNotification.fromMap(map['id']?.toString() ?? '', map);
    }).toList();
    
    notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notifications;
  });
});
