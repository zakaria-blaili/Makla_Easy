import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String title;
  final String time;
  final int discount;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.time,
    required this.discount,
    required this.createdAt,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      title: map['title'] ?? '',
      time: map['time'] ?? '',
      discount: map['discount'] ?? 0,

      // 🔥 FIX HERE
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}
