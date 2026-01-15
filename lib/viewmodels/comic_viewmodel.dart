import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/comic_model.dart';
import '../repositories/comic_repository.dart';
import 'auth_viewmodel.dart';

class ComicsState {
  final List<ComicModel> comics;
  final List<ComicModel> filteredComics;
  final List<ComicModel> continueReading;
  final List<ComicModel> longestSeries;
  final Map<String, int> stats;
  final bool isLoading;
  final String? errorMessage;
  final String? selectedCategory;
  final String? selectedStatus;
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
    this.searchQuery = '',
  });

  ComicsState copyWith({
    List<ComicModel>? comics,
    List<ComicModel>? filteredComics,
    List<ComicModel>? continueReading,
    List<ComicModel>? longestSeries,
    Map<String, int>? stats,
    bool? isLoading,
    String? errorMessage,
    String? selectedCategory,
    String? selectedStatus,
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
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ComicsNotifier extends StateNotifier<ComicsState> {
  final ComicRepository _comicRepository;
  final String? _userId;

  ComicsNotifier(this._comicRepository, this._userId)
    : super(const ComicsState());

  Future<void> loadComics() async {
    if (_userId == null) return;

    state = state.copyWith(isLoading: true);

    try {
      final comics = await _comicRepository.getComics(userId: _userId);
      final continueReading = await _comicRepository.getContinueReading(
        userId: _userId,
      );
      final longestSeries = await _comicRepository.getLongestSeries(
        userId: _userId,
      );
      final stats = await _comicRepository.getComicStats(_userId);

      state = state.copyWith(
        comics: comics,
        filteredComics: comics,
        continueReading: continueReading,
        longestSeries: longestSeries,
        stats: stats,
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

  void search(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFilters();
  }

  void _applyFilters() {
    List<ComicModel> filtered = List.from(state.comics);

    if (state.selectedCategory != null && state.selectedCategory!.isNotEmpty) {
      filtered = filtered
          .where((c) => c.category == state.selectedCategory)
          .toList();
    }

    if (state.selectedStatus != null && state.selectedStatus!.isNotEmpty) {
      filtered = filtered
          .where((c) => c.status == state.selectedStatus)
          .toList();
    }

    if (state.searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (c) =>
                c.title.toLowerCase().contains(
                  state.searchQuery.toLowerCase(),
                ) ||
                (c.authorName?.toLowerCase().contains(
                      state.searchQuery.toLowerCase(),
                    ) ??
                    false),
          )
          .toList();
    }

    state = state.copyWith(filteredComics: filtered);
  }

  void clearFilters() {
    state = state.copyWith(
      selectedCategory: null,
      selectedStatus: null,
      searchQuery: '',
      filteredComics: state.comics,
    );
  }

  Future<void> addComic(ComicModel comic) async {
    try {
      final newComic = await _comicRepository.addComic(comic);
      state = state.copyWith(
        comics: [...state.comics, newComic],
        filteredComics: [...state.filteredComics, newComic],
      );
      await loadComics();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> updateComic(ComicModel comic) async {
    try {
      await _comicRepository.updateComic(comic);
      final updatedComics = state.comics
          .map((c) => c.id == comic.id ? comic : c)
          .toList();
      state = state.copyWith(comics: updatedComics);
      _applyFilters();
      await _refreshStats();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> deleteComic(String id) async {
    try {
      await _comicRepository.deleteComic(id);
      final updatedComics = state.comics.where((c) => c.id != id).toList();
      state = state.copyWith(comics: updatedComics);
      _applyFilters();
      await _refreshStats();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> _refreshStats() async {
    if (_userId == null) return;
    try {
      final stats = await _comicRepository.getComicStats(_userId);
      state = state.copyWith(stats: stats);
    } catch (_) {}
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
