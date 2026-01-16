import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/comic_model.dart';
import '../repositories/comic_repository.dart';
import 'auth_viewmodel.dart';

class ComicsState {
  final List<ComicModel> comics;
  final List<ComicModel> filteredComics;
  final List<ComicModel> continueReading;
  final List<ComicModel> longestSeries;
  final Map<String, dynamic> stats;
  final bool isLoading;
  final String? errorMessage;
  final String? selectedCategory;
  final String? selectedStatus;
  final String? selectedGenre;
  final String searchQuery;

  const ComicsState({
    this.comics = const [],
    this.filteredComics = const [],
    this.continueReading = const [],
    this.longestSeries = const [],
    this.stats = const {},
    this.isLoading = false,
    this.errorMessage,
    this.selectedCategory,
    this.selectedStatus,
    this.selectedGenre,
    this.searchQuery = '',
  });

  ComicsState copyWith({
    List<ComicModel>? comics,
    List<ComicModel>? filteredComics,
    List<ComicModel>? continueReading,
    List<ComicModel>? longestSeries,
    Map<String, dynamic>? stats,
    bool? isLoading,
    String? errorMessage,
    String? selectedCategory,
    String? selectedStatus,
    String? selectedGenre,
    String? searchQuery,
  }) {
    return ComicsState(
      comics: comics ?? this.comics,
      filteredComics: filteredComics ?? this.filteredComics,
      continueReading: continueReading ?? this.continueReading,
      longestSeries: longestSeries ?? this.longestSeries,
      stats: stats ?? this.stats,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedGenre: selectedGenre ?? this.selectedGenre,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ComicsNotifier extends StateNotifier<ComicsState> {
  final ComicRepository _comicRepository;
  final String? _userId;

  StreamSubscription<List<ComicModel>>? _comicsSubscription;

  ComicsNotifier(this._comicRepository, this._userId)
    : super(const ComicsState()) {
    _init();
  }

  void _init() {
    if (_userId != null) {
      loadComics(); // Initial load for other lists
      _subscribeToComics();
    }
  }

  @override
  void dispose() {
    _comicsSubscription?.cancel();
    super.dispose();
  }

  void _subscribeToComics() {
    _comicsSubscription?.cancel();
    _comicsSubscription = _comicRepository
        .getComicsStream(userId: _userId!)
        .listen(
          (comics) {
            final stats = _comicRepository.calculateStats(comics);
            state = state.copyWith(
              comics: comics,
              stats: stats,
              isLoading: false,
            );
            _applyFilters();
          },
          onError: (e) {
            state = state.copyWith(
              errorMessage: e.toString(),
              isLoading: false,
            );
          },
        );
  }

  Future<void> loadComics() async {
    if (_userId == null) return;

    // Only set loading if we don't have data yet
    if (state.comics.isEmpty) {
      state = state.copyWith(isLoading: true);
    }

    try {
      final results = await Future.wait<List<ComicModel>>([
        _comicRepository.getContinueReading(userId: _userId),
        _comicRepository.getLongestSeries(userId: _userId),
      ]);

      final continueReading = results[0];
      final longestSeries = results[1];

      state = state.copyWith(
        continueReading: continueReading,
        longestSeries: longestSeries,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> loadComicsByCategory(String category) async {
    if (_userId == null) return;

    state = state.copyWith(isLoading: true, selectedCategory: category);

    try {
      final comics = await _comicRepository.getComicsByCategory(
        userId: _userId,
        category: category,
      );

      state = state.copyWith(filteredComics: comics, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void filterByCategory(String? category) {
    state = state.copyWith(selectedCategory: category);
    _applyFilters();
  }

  void filterByStatus(String? status) {
    state = state.copyWith(selectedStatus: status);
    _applyFilters();
  }

  void filterByGenre(String? genre) {
    state = state.copyWith(selectedGenre: genre);
    _applyFilters();
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = state.comics;

    if (state.selectedCategory != null) {
      filtered = filtered
          .where((c) => c.category == state.selectedCategory)
          .toList();
    }

    if (state.selectedStatus != null) {
      filtered = filtered
          .where((c) => c.status == state.selectedStatus)
          .toList();
    }

    if (state.selectedGenre != null) {
      filtered = filtered.where((c) {
        if (c.genre == null) return false;
        final genres = c.genre!
            .split(',')
            .map((g) => g.trim().toLowerCase())
            .toList();
        return genres.contains(state.selectedGenre!.toLowerCase());
      }).toList();
    }

    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      filtered = filtered.where((c) {
        return c.title.toLowerCase().contains(query) ||
            (c.authorName?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    state = state.copyWith(filteredComics: filtered);
  }

  void clearFilters() {
    state = state.copyWith(
      selectedCategory: null,
      selectedStatus: null,
      selectedGenre: null,
      searchQuery: '',
    );
    _applyFilters();
  }

  Future<void> addComic(ComicModel comic) async {
    final tempId = const Uuid().v4();
    final newComic = comic.copyWith(id: tempId);

    // Capture state for rollback
    final previousComics = state.comics;

    try {
      // 1. Optimistic Update (Immediate)
      final updatedComics = [...state.comics, newComic];
      state = state.copyWith(comics: updatedComics);
      _applyFilters();
      _recalculateStats();

      // 2. Background Sync (Fire & Forget)
      _comicRepository.addComic(newComic).catchError((e) {
        // Rollback on failure
        state = state.copyWith(
          comics: previousComics,
          errorMessage: e.toString(),
        );
        _applyFilters();
        _recalculateStats();
      });
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> updateComic(ComicModel comic) async {
    // Capture state for rollback
    final previousComics = state.comics;

    try {
      // 1. Optimistic Update (Immediate)
      final updatedComics = state.comics
          .map((c) => c.id == comic.id ? comic : c)
          .toList();
      state = state.copyWith(comics: updatedComics);
      _applyFilters();
      _recalculateStats();

      // 2. Background Sync (Fire & Forget)
      _comicRepository.updateComic(comic).catchError((e) {
        // Rollback on failure
        state = state.copyWith(
          comics: previousComics,
          errorMessage: e.toString(),
        );
        _applyFilters();
        _recalculateStats();
      });
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> deleteComic(String id) async {
    // Capture state for rollback
    final previousComics = state.comics;

    try {
      // 1. Optimistic Update (Immediate)
      final updatedComics = state.comics.where((c) => c.id != id).toList();
      state = state.copyWith(comics: updatedComics);
      _applyFilters();
      _recalculateStats();

      // 2. Background Sync (Fire & Forget)
      _comicRepository.deleteComic(id).catchError((e) {
        // Rollback on failure
        state = state.copyWith(
          comics: previousComics,
          errorMessage: e.toString(),
        );
        _applyFilters();
        _recalculateStats();
      });
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  void _recalculateStats() {
    final stats = _comicRepository.calculateStats(state.comics);
    state = state.copyWith(stats: stats);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final comicRepositoryProvider = Provider<ComicRepository>((ref) {
  return ComicRepository();
});

final comicsProvider = StateNotifierProvider<ComicsNotifier, ComicsState>((
  ref,
) {
  final userId = ref.watch(currentUserProvider)?.uid;
  return ComicsNotifier(ref.watch(comicRepositoryProvider), userId);
});

final comicsByCategoryProvider = Provider.family<List<ComicModel>, String>((
  ref,
  category,
) {
  final comics = ref.watch(comicsProvider).comics;
  return comics.where((c) => c.category == category).toList();
});
