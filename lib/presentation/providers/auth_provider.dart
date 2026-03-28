import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider for the Firebase Auth instance
final authProvider = Provider((ref) => FirebaseAuth.instance);

// Provider to watch the user's authentication state
final authStateProvider = StreamProvider((ref) {
  return ref.watch(authProvider).authStateChanges();
});