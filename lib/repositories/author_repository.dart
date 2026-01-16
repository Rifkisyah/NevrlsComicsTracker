import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/author_model.dart';
import '../core/constants/firestore_collections.dart';
import '../core/utils/error_handler.dart';

class AuthorRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  CollectionReference get _authorsCollection =>
      _firestore.collection(FirestoreCollections.authors);

  Future<List<AuthorModel>> getAuthors(String userId) async {
    try {
      final snapshot = await _authorsCollection
          .where('userId', isEqualTo: userId)
          .get();

      final authors = snapshot.docs
          .map((doc) => AuthorModel.fromFirestore(doc))
          .toList();

      authors.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

      return authors;
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Stream<List<AuthorModel>> getAuthorsStream(String userId) {
    return _authorsCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final authors = snapshot.docs
              .map((doc) => AuthorModel.fromFirestore(doc))
              .toList();

          authors.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );

          return authors;
        });
  }

  Future<AuthorModel?> getAuthorById(String id) async {
    try {
      final doc = await _authorsCollection.doc(id).get();

      if (!doc.exists) return null;

      return AuthorModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<AuthorModel> addAuthor(AuthorModel author) async {
    try {
      final id = _uuid.v4();
      final newAuthor = author.copyWith(id: id);

      await _authorsCollection.doc(id).set(newAuthor.toFirestore());

      return newAuthor;
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<void> updateAuthor(AuthorModel author) async {
    try {
      await _authorsCollection.doc(author.id).update(author.toFirestore());
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<void> deleteAuthor(String id) async {
    try {
      await _authorsCollection.doc(id).delete();
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }
}
