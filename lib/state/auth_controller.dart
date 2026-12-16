import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_hub/data/models/user_model.dart';
import 'package:shop_hub/data/services/auth_service.dart';
import 'package:shop_hub/data/services/firestore_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final firestoreServiceProvider = Provider<FirestoreService>(
  (ref) => FirestoreService(),
);

/// Live Firebase Auth state (signed in / signed out).
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

/// Live Firestore profile of the signed-in user, including their role.
final currentUserProfileProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream<UserModel?>.value(null);
  return ref.watch(authServiceProvider).streamUserProfile(user.uid);
});
