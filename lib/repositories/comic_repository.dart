import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/comic_model.dart';
import '../core/constants/firestore_collections.dart';
import '../core/utils/error_handler.dart';

class ComicRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _comicsCollection =>
      _firestore.collection(FirestoreCollections.comics);

  Future<List<ComicModel>> getComics({
    required String userId,
    String? category,
    String? status,
    String? genre,
  }) async {
    try {
      Query query = _comicsCollection.where('userId', isEqualTo: userId);

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      if (status != null && status.isNotEmpty) {
        query = query.where('status', isEqualTo: status);
      }

      if (genre != null && genre.isNotEmpty) {
        query = query.where('genre', isEqualTo: genre);
      }

      final snapshot = await query
          .orderBy('lastReadAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ComicModel.fromFirestore(doc)).toList();
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Stream<List<ComicModel>> getComicsStream({required String userId}) {
    return _comicsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('lastReadAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ComicModel.fromFirestore(doc))
              .toList();
        });
  }

  Future<List<ComicModel>> getComicsByCategory({
    required String userId,
    required String category,
  }) async {
    try {
      final snapshot = await _comicsCollection
          .where('userId', isEqualTo: userId)
          .where('category', isEqualTo: category)
          .orderBy('lastReadAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ComicModel.fromFirestore(doc)).toList();
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<List<ComicModel>> searchComics({
    required String userId,
    required String query,
  }) async {
    try {
      final snapshot = await _comicsCollection
          .where('userId', isEqualTo: userId)
          .get();

      final comics = snapshot.docs
          .map((doc) => ComicModel.fromFirestore(doc))
          .where(
            (comic) =>
                comic.title.toLowerCase().contains(query.toLowerCase()) ||
                (comic.authorName?.toLowerCase().contains(
                      query.toLowerCase(),
                    ) ??
                    false),
          )
          .toList();

      return comics;
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<ComicModel?> getComicById(String id) async {
    try {
      final doc = await _comicsCollection.doc(id).get();

      if (!doc.exists) return null;

      return ComicModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<void> addComic(ComicModel comic) async {
    try {
      if (comic.id.isEmpty) {
        throw const AppException('Comic ID cannot be empty');
      }
      await _comicsCollection.doc(comic.id).set(comic.toFirestore());
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<void> updateComic(ComicModel comic) async {
    try {
      await _comicsCollection.doc(comic.id).update(comic.toFirestore());
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<void> deleteComic(String id) async {
    try {
      await _comicsCollection.doc(id).delete();
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<Map<String, int>> getComicStats(String userId) async {
    try {
      final snapshot = await _comicsCollection
          .where('userId', isEqualTo: userId)
          .get();

      final comics = snapshot.docs
          .map((doc) => ComicModel.fromFirestore(doc))
          .toList();

      return calculateStats(comics);
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Map<String, int> calculateStats(List<ComicModel> comics) {
    int totalComics = comics.length;
    int inProgress = comics.where((c) => c.status == 'ongoing').length;
    int totalChaptersRead = comics.fold(
      0,
      (sum, c) => sum + c.totalReadChapters,
    );
    int completed = comics.where((c) => c.isCompleted).length;

    double avgRating = 0;
    final ratedComics = comics.where((c) => c.rating != null && c.rating! > 0);
    if (ratedComics.isNotEmpty) {
      avgRating =
          ratedComics.map((c) => c.rating!).reduce((a, b) => a + b) /
          ratedComics.length;
    }

    return {
      'totalComics': totalComics,
      'inProgress': inProgress,
      'chaptersRead': totalChaptersRead,
      'completed': completed,
      'avgRating': (avgRating * 10).round(),
    };
  }

  Future<List<ComicModel>> getContinueReading({
    required String userId,
    int limit = 10,
  }) async {
    try {
      final snapshot = await _comicsCollection
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'ongoing')
          .orderBy('lastReadAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => ComicModel.fromFirestore(doc)).toList();
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }

  Future<List<ComicModel>> getLongestSeries({
    required String userId,
    int limit = 10,
  }) async {
    try {
      final snapshot = await _comicsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('totalReadChapters', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => ComicModel.fromFirestore(doc)).toList();
    } on FirebaseException catch (e) {
      throw AppException(ErrorHandler.getFirestoreErrorMessage(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getGeneralErrorMessage(e));
    }
  }
}
