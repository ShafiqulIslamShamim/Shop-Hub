import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shop_hub/config/app_constants.dart';
import 'package:shop_hub/data/models/user_model.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Creates the Auth account and the matching `users` doc with role "user".
  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'unknown',
        message: 'Could not create the account.',
      );
    }

    await user.updateDisplayName(name.trim());
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set(
          UserModel(
            uid: user.uid,
            name: name.trim(),
            email: email.trim(),
            phone: '',
            role: AppConstants.roleUser,
            createdAt: null,
          ).toMap(),
        );
    return credential;
  }

  /// Starts the interactive Google flow on platforms that support it.
  /// On web the GIS-rendered button drives `authenticationEvents` instead.
  Future<GoogleSignInAccount> authenticateWithGoogle() {
    return GoogleSignIn.instance.authenticate();
  }

  /// Exchanges a Google account for a Firebase credential and makes sure the
  /// matching `users` document exists (the app's role gate depends on it).
  Future<UserCredential> signInWithGoogleAccount(
    GoogleSignInAccount account,
  ) async {
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'google-id-token-missing',
        message: 'Could not sign in with Google. Please try again.',
      );
    }

    final credential = await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    await _ensureGoogleProfile(credential.user, account);
    return credential;
  }

  /// Creates a profile for first-time Google users without ever overwriting an
  /// existing document (which would reset a promoted admin back to "user").
  Future<void> _ensureGoogleProfile(
    User? user,
    GoogleSignInAccount account,
  ) async {
    if (user == null) return;
    final doc = _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid);
    final snapshot = await doc.get();
    if (snapshot.exists) return;

    final displayName = account.displayName ?? user.displayName ?? '';
    final name = displayName.trim().isEmpty
        ? account.email.split('@').first
        : displayName.trim();

    await doc.set(
      UserModel(
        uid: user.uid,
        name: name,
        email: account.email,
        phone: '',
        role: AppConstants.roleUser,
        createdAt: null,
      ).toMap(),
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Google may not be initialized in some contexts (e.g. unit tests).
    }
  }

  Stream<UserModel?> streamUserProfile(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.exists ? UserModel.fromFirestore(snapshot) : null,
        );
  }

  Future<UserModel?> fetchUserProfile(String uid) async {
    final snapshot = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();
    return snapshot.exists ? UserModel.fromFirestore(snapshot) : null;
  }

  /// Human-readable messages for Firebase Auth errors.
  static String friendlyMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email or password is incorrect.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Please choose a stronger password.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled in Firebase.';
        case 'google-id-token-missing':
          return 'Could not sign in with Google. Please try again.';
        case 'account-exists-with-different-credential':
          return 'An account already exists with this email using a different sign-in method.';
        case 'network-request-failed':
          return 'No internet connection. Please try again.';
        default:
          return error.message ?? 'Something went wrong. Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
