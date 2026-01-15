import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../models/comic_model.dart';
import '../../models/author_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/comic_viewmodel.dart';
import '../../viewmodels/author_viewmodel.dart';
import '../../widgets/global/app_button.dart';
import '../../widgets/global/app_text_field.dart';

class ComicFormScreen extends ConsumerStatefulWidget {
  final ComicModel? comic;

  const ComicFormScreen({super.key, this.comic});

  @override
  ConsumerState<ComicFormScreen> createState() => _ComicFormScreenState();
}

class _ComicFormScreenState extends ConsumerState<ComicFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _coverUrlController;
  late final TextEditingController _synopsisController;
  late final TextEditingController _genreController;
  late final TextEditingController _readingUrlController;
  late final TextEditingController _currentChapterController;
  late final TextEditingController _latestChapterController;
  late final TextEditingController _ratingController;

  String _category = 'manga';
  String _status = 'ongoing';
  String? _selectedAuthorId;
  String? _selectedAuthorName;
  bool _isLoading = false;

  bool get _isEditing => widget.comic != null;

  @override
  void initState() {
    super.initState();
    final comic = widget.comic;
    _titleController = TextEditingController(text: comic?.title ?? '');
    _coverUrlController = TextEditingController(text: comic?.coverUrl ?? '');
    _synopsisController = TextEditingController(text: comic?.synopsis ?? '');
    _genreController = TextEditingController(text: comic?.genre ?? '');
    _readingUrlController = TextEditingController(
      text: comic?.readingUrl ?? '',
    );
    _currentChapterController = TextEditingController(
      text: comic?.currentChapter.toString() ?? '0',
    );
    _latestChapterController = TextEditingController(
      text: comic?.latestChapter?.toString() ?? '',
    );
    _ratingController = TextEditingController(
      text: comic?.rating?.toString() ?? '',
    );

    if (comic != null) {
      _category = comic.category;
      _status = comic.status;
      _selectedAuthorId = comic.authorId;
      _selectedAuthorName = comic.authorName;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authorsProvider.notifier).loadAuthors();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _coverUrlController.dispose();
    _synopsisController.dispose();
    _genreController.dispose();
    _readingUrlController.dispose();
    _currentChapterController.dispose();
    _latestChapterController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserProvider)?.uid;
      if (userId == null) return;

      final comic = ComicModel(
        id: widget.comic?.id ?? '',
        userId: userId,
        title: _titleController.text.trim(),
        coverUrl: _coverUrlController.text.trim().isEmpty
            ? null
            : _coverUrlController.text.trim(),
        synopsis: _synopsisController.text.trim().isEmpty
            ? null
            : _synopsisController.text.trim(),
        category: _category,
        genre: _genreController.text.trim().isEmpty
            ? null
            : _genreController.text.trim(),
        authorId: _selectedAuthorId,
        authorName: _selectedAuthorName,
        readingUrl: _readingUrlController.text.trim().isEmpty
            ? null
            : _readingUrlController.text.trim(),
        currentChapter: int.tryParse(_currentChapterController.text) ?? 0,
        totalReadChapters: int.tryParse(_currentChapterController.text) ?? 0,
        createdAt: widget.comic?.createdAt ?? DateTime.now(),
        lastReadAt: DateTime.now(),
        latestChapter: int.tryParse(_latestChapterController.text),
        status: _status,
        rating: double.tryParse(_ratingController.text),
      );

      if (_isEditing) {
        await ref.read(comicsProvider.notifier).updateComic(comic);
      } else {
        await ref.read(comicsProvider.notifier).addComic(comic);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;
    final authorsState = ref.watch(authorsProvider);

    return Container(
      height: screenHeight * 0.9,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isEditing ? 'Edit Comic' : 'Add New Comic',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppTextField(
                    controller: _titleController,
                    label: 'Title',
                    hint: 'Enter comic title',
                    validator: (v) => Validators.required(v, 'Title'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _coverUrlController,
                    label: 'Cover Image URL',
                    hint: 'https://example.com/cover.jpg',
                    validator: Validators.url,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppDropdown<String>(
                          value: _category,
                          items: AppConstants.categories,
                          label: 'Category',
                          itemLabel: (s) => s.toUpperCase(),
                          onChanged: (v) => setState(() => _category = v!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppDropdown<String>(
                          value: _status,
                          items: AppConstants.statuses,
                          label: 'Status',
                          itemLabel: (s) => s,
                          onChanged: (v) => setState(() => _status = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppDropdown<AuthorModel?>(
                    value: authorsState.authors
                        .where((a) => a.id == _selectedAuthorId)
                        .firstOrNull,
                    items: [null, ...authorsState.authors],
                    label: 'Author (Optional)',
                    hint: 'Select author',
                    itemLabel: (a) => a?.name ?? 'None',
                    onChanged: (v) {
                      setState(() {
                        _selectedAuthorId = v?.id;
                        _selectedAuthorName = v?.name;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _genreController,
                    label: 'Genre',
                    hint: 'Action, Fantasy, Romance',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _currentChapterController,
                          label: 'Current Chapter',
                          hint: '0',
                          keyboardType: TextInputType.number,
                          validator: (v) => Validators.number(v, 'Chapter'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _latestChapterController,
                          label: 'Latest Chapter',
                          hint: '100',
                          keyboardType: TextInputType.number,
                          validator: (v) => Validators.number(v, 'Chapter'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _ratingController,
                    label: 'Rating (0-5)',
                    hint: '4.5',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: Validators.rating,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _readingUrlController,
                    label: 'Reading URL',
                    hint: 'https://mangasite.com/comic-title',
                    validator: Validators.url,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _synopsisController,
                    label: 'Synopsis',
                    hint: 'Enter synopsis...',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    text: _isEditing ? 'Update Comic' : 'Add Comic',
                    onPressed: _handleSubmit,
                    isLoading: _isLoading,
                    width: double.infinity,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
