import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../models/author_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/author_viewmodel.dart';
import '../../widgets/global/app_button.dart';
import '../../widgets/global/app_text_field.dart';

class AuthorFormScreen extends ConsumerStatefulWidget {
  final AuthorModel? author;

  const AuthorFormScreen({super.key, this.author});

  @override
  ConsumerState<AuthorFormScreen> createState() => _AuthorFormScreenState();
}

class _AuthorFormScreenState extends ConsumerState<AuthorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _photoUrlController;
  late final TextEditingController _countryController;
  late final TextEditingController _siteUrlController;
  late final TextEditingController _bioController;

  bool _isLoading = false;
  bool get _isEditing => widget.author != null;

  @override
  void initState() {
    super.initState();
    final author = widget.author;
    _nameController = TextEditingController(text: author?.name ?? '');
    _photoUrlController = TextEditingController(text: author?.photoUrl ?? '');
    _countryController = TextEditingController(text: author?.country ?? '');
    _siteUrlController = TextEditingController(text: author?.siteUrl ?? '');
    _bioController = TextEditingController(text: author?.bio ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _photoUrlController.dispose();
    _countryController.dispose();
    _siteUrlController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserProvider)?.uid;
      if (userId == null) return;

      final author = AuthorModel(
        id: widget.author?.id ?? '',
        userId: userId,
        name: _nameController.text.trim(),
        photoUrl: _photoUrlController.text.trim().isEmpty
            ? null
            : _photoUrlController.text.trim(),
        country: _countryController.text.trim().isEmpty
            ? null
            : _countryController.text.trim(),
        siteUrl: _siteUrlController.text.trim().isEmpty
            ? null
            : _siteUrlController.text.trim(),
        bio: _bioController.text.trim().isEmpty
            ? null
            : _bioController.text.trim(),
        createdAt: widget.author?.createdAt ?? DateTime.now(),
      );

      if (_isEditing) {
        await ref.read(authorsProvider.notifier).updateAuthor(author);
      } else {
        await ref.read(authorsProvider.notifier).addAuthor(author);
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

    return Container(
      height: screenHeight * 0.75,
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
                  _isEditing ? 'Edit Author' : 'Add New Author',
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
                    controller: _nameController,
                    label: 'Name',
                    hint: 'Enter author name',
                    validator: (v) => Validators.required(v, 'Name'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _photoUrlController,
                    label: 'Photo URL',
                    hint: 'https://example.com/photo.jpg',
                    validator: Validators.url,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _countryController,
                    label: 'Country',
                    hint: 'Japan, Korea, China, etc.',
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _siteUrlController,
                    label: 'Website',
                    hint: 'https://author-website.com',
                    validator: Validators.url,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _bioController,
                    label: 'Bio',
                    hint: 'Brief biography...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    text: _isEditing ? 'Update Author' : 'Add Author',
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
