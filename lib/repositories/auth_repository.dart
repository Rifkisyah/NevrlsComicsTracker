import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../core/constants/firestore_collections.dart';
import '../core/utils/error_handler.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw AppException('Failed to sign in');
      }

      final userDoc = await _firestore
          .collection(FirestoreCollections.users)
          .doc(credential.user!.uid)
          .get();

      if (!userDoc.exists) {
        throw AppException('User profile not found');
      }

      return UserModel.fromFirestore(userDoc);
    } on FirebaseAuthException catch (e) {
      throw AppException(ErrorHandler.getFirebaseAuthErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw AppException('Failed to create account');
      }

      final user = UserModel(
        uid: credential.user!.uid,
        username: username,
        email: email,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(FirestoreCollections.users)
          .doc(user.uid)
          .set(user.toFirestore());

      await credential.user!.updateDisplayName(username);

      return user;
    } on FirebaseAuthException catch (e) {
      throw AppException(ErrorHandler.getFirebaseAuthErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<UserModel?> getCurrentUserProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore
          .collection(FirestoreCollections.users)
          .doc(user.uid)
          .get();

      if (!userDoc.exists) return null;

      return UserModel.fromFirestore(userDoc);
    } catch (e) {
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<void> updateProfile({
    required String username,
    String? newPassword,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw AppException('User not authenticated');
      }

      await _firestore
          .collection(FirestoreCollections.users)
          .doc(user.uid)
          .update({'username': username});

      await user.updateDisplayName(username);

      if (newPassword != null && newPassword.isNotEmpty) {
        await user.updatePassword(newPassword);
      }
    } on FirebaseAuthException catch (e) {
      throw AppException(ErrorHandler.getFirebaseAuthErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }
}
