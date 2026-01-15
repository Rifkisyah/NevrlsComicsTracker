import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/author_model.dart';
import '../repositories/author_repository.dart';
import 'auth_viewmodel.dart';

class AuthorsState {
  final List<AuthorModel> authors;
  final bool isLoading;
  final String? errorMessage;

  const AuthorsState({
    this.authors = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  AuthorsState copyWith({
    List<AuthorModel>? authors,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthorsState(
      authors: authors ?? this.authors,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthorsNotifier extends StateNotifier<AuthorsState> {
  final AuthorRepository _authorRepository;
  final String? _userId;

  AuthorsNotifier(this._authorRepository, this._userId)
    : super(const AuthorsState());

  Future<void> loadAuthors() async {
    if (_userId == null) return;

    state = state.copyWith(isLoading: true);

    try {
      final authors = await _authorRepository.getAuthors(_userId);
      state = state.copyWith(authors: authors, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> addAuthor(AuthorModel author) async {
    try {
      final newAuthor = await _authorRepository.addAuthor(author);
      state = state.copyWith(authors: [...state.authors, newAuthor]);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> updateAuthor(AuthorModel author) async {
    try {
      await _authorRepository.updateAuthor(author);
      final updatedAuthors = state.authors
          .map((a) => a.id == author.id ? author : a)
          .toList();
      state = state.copyWith(authors: updatedAuthors);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> deleteAuthor(String id) async {
    try {
      await _authorRepository.deleteAuthor(id);
      final updatedAuthors = state.authors.where((a) => a.id != id).toList();
      state = state.copyWith(authors: updatedAuthors);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final authorRepositoryProvider = Provider<AuthorRepository>((ref) {
  return AuthorRepository();
});

final authorsProvider = StateNotifierProvider<AuthorsNotifier, AuthorsState>((
  ref,
) {
  final userId = ref.watch(currentUserProvider)?.uid;
  return AuthorsNotifier(ref.watch(authorRepositoryProvider), userId);
});
