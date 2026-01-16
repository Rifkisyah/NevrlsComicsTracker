import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../viewmodels/author_viewmodel.dart';
import '../../models/author_model.dart';
import '../../widgets/global/app_scaffold.dart';
import '../../widgets/global/app_card.dart';
import '../../widgets/global/app_loading.dart';
import '../../widgets/global/app_button.dart';
import 'author_form_screen.dart';
import 'author_detail_screen.dart';

class AuthorListScreen extends ConsumerStatefulWidget {
  const AuthorListScreen({super.key});

  @override
  ConsumerState<AuthorListScreen> createState() => _AuthorListScreenState();
}

class _AuthorListScreenState extends ConsumerState<AuthorListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authorsProvider.notifier).loadAuthors();
    });
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showDeleteDialog(AuthorModel author) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Author'),
        content: Text('Are you sure you want to delete "${author.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(authorsProvider.notifier).deleteAuthor(author.id);
              Navigator.pop(ctx);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  void _openAuthorForm([AuthorModel? author]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AuthorFormScreen(author: author),
    );
  }

  void _openAuthorDetail(AuthorModel author) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AuthorDetailScreen(author: author),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authorsState = ref.watch(authorsProvider);

    return GradientBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Authors',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  AppButton(
                    text: 'Add Author',
                    icon: Icons.add,
                    onPressed: () => _openAuthorForm(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: authorsState.isLoading
                  ? const AppLoading()
                  : authorsState.authors.isEmpty
                  ? EmptyState(
                      message: 'No authors yet',
                      subtitle: 'Add your first author to start',
                      icon: Icons.people_outline,
                      action: AppButton(
                        text: 'Add Author',
                        onPressed: () => _openAuthorForm(),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () =>
                          ref.read(authorsProvider.notifier).loadAuthors(),
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: authorsState.authors.length,
                        itemBuilder: (context, index) {
                          final author = authorsState.authors[index];
                          return GestureDetector(
                            onTap: () => _openAuthorDetail(author),
                            child: _AuthorCard(
                              author: author,
                              onEdit: () => _openAuthorForm(author),
                              onDelete: () => _showDeleteDialog(author),
                              onOpenSite: author.siteUrl != null
                                  ? () => _launchUrl(author.siteUrl!)
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthorCard extends StatelessWidget {
  final AuthorModel author;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onOpenSite;

  const _AuthorCard({
    required this.author,
    required this.onEdit,
    required this.onDelete,
    this.onOpenSite,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 60,
              height: 60,
              child: author.photoUrl != null && author.photoUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: author.photoUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.person, color: Colors.grey),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.person, color: Colors.grey),
                      ),
                    )
                  : Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  author.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (author.country != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    author.country!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
                if (author.bio != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    author.bio!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Column(
            children: [
              if (onOpenSite != null)
                IconButton(
                  icon: const Icon(Icons.link, size: 20),
                  onPressed: onOpenSite,
                  color: isDark
                      ? AppColors.primaryDark
                      : AppColors.primaryLight,
                ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: onEdit,
                    color: isDark
                        ? AppColors.primaryDark
                        : AppColors.primaryLight,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20),
                    onPressed: onDelete,
                    color: AppColors.errorColor,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
