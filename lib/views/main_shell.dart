import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../views/home/home_screen.dart';
import '../views/home/search_screen.dart';
import '../views/author/author_list_screen.dart';
import '../views/profile/profile_screen.dart';
import '../views/comic/comic_form_screen.dart';
import '../widgets/navigation/app_bottom_nav.dart';
import '../core/theme/app_colors.dart';

final navIndexProvider = StateProvider<int>((ref) => 0);

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navIndexProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> screens = const [
      HomeScreen(),
      SearchScreen(),
      AuthorListScreen(),
      ProfileScreen(),
    ];

    void onNavTap(int index) {
      ref.read(navIndexProvider.notifier).state = index;
    }

    void openAddComicForm() {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const ComicFormScreen(),
      );
    }

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: screens),
      floatingActionButton: currentIndex == 0
          ? FloatingActionButton(
              onPressed: openAddComicForm,
              backgroundColor: isDark
                  ? AppColors.primaryDark
                  : AppColors.primaryLight,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentIndex,
        onTap: onNavTap,
      ),
    );
  }
}
