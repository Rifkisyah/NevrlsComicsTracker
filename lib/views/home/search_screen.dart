import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../viewmodels/comic_viewmodel.dart';
import '../../models/comic_model.dart';
import '../../widgets/global/app_scaffold.dart';
import '../../widgets/global/app_loading.dart';
import '../../widgets/comic/comic_card.dart';
import '../comic/comic_detail_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategory;
  String? _selectedStatus;
  String? _selectedGenre;
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    ref.read(comicsProvider.notifier).search(query);
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _selectedStatus = null;
      _selectedGenre = null;
      _searchController.clear();
    });
    ref.read(comicsProvider.notifier).clearFilters();
  }

  void _openComicDetail(ComicModel comic) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ComicDetailScreen(comic: comic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comicsState = ref.watch(comicsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearch,
                        decoration: InputDecoration(
                          hintText: 'Search comics...',
                          prefixIcon: const Icon(Icons.search),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearch('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: _showFilters
                          ? (isDark
                                ? AppColors.primaryDark
                                : AppColors.primaryLight)
                          : (isDark ? AppColors.cardDark : Colors.white),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.tune,
                        color: _showFilters ? Colors.white : null,
                      ),
                      onPressed: () =>
                          setState(() => _showFilters = !_showFilters),
                    ),
                  ),
                ],
              ),
            ),
            if (_showFilters)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          GenreChip(
                            genre: 'All',
                            isSelected: _selectedCategory == null,
                            onTap: () {
                              setState(() => _selectedCategory = null);
                              ref
                                  .read(comicsProvider.notifier)
                                  .filterByCategory(null);
                            },
                          ),
                          const SizedBox(width: 8),
                          ...AppConstants.categories.map((category) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GenreChip(
                                genre: category.toUpperCase(),
                                isSelected: _selectedCategory == category,
                                onTap: () {
                                  setState(() => _selectedCategory = category);
                                  ref
                                      .read(comicsProvider.notifier)
                                      .filterByCategory(category);
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          GenreChip(
                            genre: 'All Genres',
                            isSelected: _selectedGenre == null,
                            onTap: () {
                              setState(() => _selectedGenre = null);
                              ref
                                  .read(comicsProvider.notifier)
                                  .filterByGenre(null);
                            },
                          ),
                          const SizedBox(width: 8),
                          ...AppConstants.genres.map((genre) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GenreChip(
                                genre: genre,
                                isSelected: _selectedGenre == genre,
                                onTap: () {
                                  setState(() => _selectedGenre = genre);
                                  ref
                                      .read(comicsProvider.notifier)
                                      .filterByGenre(genre);
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          GenreChip(
                            genre: 'All Status',
                            isSelected: _selectedStatus == null,
                            onTap: () {
                              setState(() => _selectedStatus = null);
                              ref
                                  .read(comicsProvider.notifier)
                                  .filterByStatus(null);
                            },
                          ),
                          const SizedBox(width: 8),
                          ...AppConstants.statuses.map((status) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GenreChip(
                                genre: status,
                                isSelected: _selectedStatus == status,
                                onTap: () {
                                  setState(() => _selectedStatus = status);
                                  ref
                                      .read(comicsProvider.notifier)
                                      .filterByStatus(status);
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${comicsState.filteredComics.length} results found',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  if (_selectedCategory != null ||
                      _selectedStatus != null ||
                      _selectedGenre != null ||
                      _searchController.text.isNotEmpty)
                    TextButton(
                      onPressed: _clearFilters,
                      child: const Text('Clear filters'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: comicsState.isLoading
                  ? const AppLoading()
                  : comicsState.filteredComics.isEmpty
                  ? EmptyState(
                      message: 'No comics found',
                      subtitle: 'Try adjusting your search or filters',
                      icon: Icons.search_off,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: comicsState.filteredComics.length,
                      itemBuilder: (context, index) {
                        final comic = comicsState.filteredComics[index];
                        return ComicCard(
                          comic: comic,
                          onTap: () => _openComicDetail(comic),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
