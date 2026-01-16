import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/comic_viewmodel.dart';
import '../../models/comic_model.dart';
import '../../widgets/global/app_scaffold.dart';
import '../../widgets/global/app_card.dart';
import '../../widgets/global/app_loading.dart';
import '../../widgets/comic/comic_card.dart';
import '../comic/comic_detail_screen.dart';
import '../main_shell.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(comicsProvider.notifier).loadComics();
    });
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
    final user = ref.watch(currentUserProvider);
    final comicsState = ref.watch(comicsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientBackground(
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(comicsProvider.notifier).loadComics(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          ref.read(navIndexProvider.notifier).state =
                              3; // Profile Tab Index
                        },
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: isDark
                              ? AppColors.cardDark
                              : Colors.white,
                          child: Icon(
                            Icons.person,
                            color: isDark
                                ? AppColors.primaryDark
                                : AppColors.primaryLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back,',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                            ),
                            Text(
                              user?.username ?? 'Reader',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          icon: Icons.bar_chart_rounded,
                          value: '${comicsState.stats['totalComics'] ?? 0}',
                          label: 'Total Comics',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          icon: Icons.menu_book_rounded,
                          value: '${comicsState.stats['inProgress'] ?? 0}',
                          label: 'In Progress',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SectionHeader(title: 'Continue Reading'),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 280,
                  child: comicsState.isLoading
                      ? const AppLoading()
                      : comicsState.continueReading.isEmpty
                      ? Center(
                          child: Text(
                            'No comics in progress',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: comicsState.continueReading.length,
                          itemBuilder: (context, index) {
                            final comic = comicsState.continueReading[index];
                            return ComicCarouselCard(
                              comic: comic,
                              onTap: () => _openComicDetail(comic),
                            );
                          },
                        ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SectionHeader(title: 'Longest Series'),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 280,
                  child: comicsState.isLoading
                      ? const AppLoading()
                      : comicsState.longestSeries.isEmpty
                      ? Center(
                          child: Text(
                            'No series yet',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: comicsState.longestSeries.length,
                          itemBuilder: (context, index) {
                            final comic = comicsState.longestSeries[index];
                            return ComicCarouselCard(
                              comic: comic,
                              onTap: () => _openComicDetail(comic),
                            );
                          },
                        ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }
}
