import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_widgets.dart';
import 'details_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final recipeProvider = context.read<RecipeProvider>();
      recipeProvider.searchRecipes('chicken');
      recipeProvider.loadCategories();
      final uid = context.read<AuthProvider>().user?.uid;
      if (uid != null) recipeProvider.loadFavorites(uid);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipeProvider = context.watch<RecipeProvider>();
    final languageProvider = context.watch<LanguageProvider>();
    final isRtl = languageProvider.locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          AppStrings.get(context, 'app_name'),
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
            IconButton(
              tooltip: AppStrings.get(context, 'favorites'),
              icon: const Icon(Icons.star_rounded, color: AppColors.primary),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                );
              },
            ),
            IconButton(
              tooltip: AppStrings.get(context, 'profile'),
              icon: const Icon(Icons.person_outline_rounded, color: AppColors.textPrimary),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
            IconButton(
            tooltip: AppStrings.get(context, 'logout'),
            icon: const Icon(Icons.logout_rounded, color: AppColors.textPrimary),
            onPressed: _handleLogout,
            )
        ]
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) =>
                    context.read<RecipeProvider>().searchRecipes(value),
                decoration: InputDecoration(
                  hintText: AppStrings.get(context, 'search_hint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppColors.cardBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            if (recipeProvider.categories.isNotEmpty)
              SizedBox(
                height: 40,
                child: ListView.builder(
                  reverse: isRtl,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: recipeProvider.categories.length,
                  itemBuilder: (context, index) {
                    final category = recipeProvider.categories[index];
                    final isSelected =
                        recipeProvider.selectedCategory == category.name;
                    return CategoryChip(
                      label: category.name,
                      isSelected: isSelected,
                      onTap: () {
                        if (isSelected) {
                          recipeProvider.clearFilter();
                        } else {
                          recipeProvider.filterByCategory(category.name);
                        }
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),

            Expanded(child: _buildBody(recipeProvider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(RecipeProvider provider) {
    switch (provider.state) {
      case ViewState.loading:
      case ViewState.initial:
        return LoadingView(message: AppStrings.get(context, 'loading_recipes'));

      case ViewState.error:
        return ErrorView(
          message: provider.errorMessage ?? AppStrings.get(context, 'error_occurred'),
          onRetry: () => provider.searchRecipes(_searchController.text),
        );

      case ViewState.empty:
        return EmptyView(message: AppStrings.get(context, 'no_results'));

      case ViewState.loaded:
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.72,
          ),
          itemCount: provider.recipes.length,
          itemBuilder: (context, index) {
            final recipe = provider.recipes[index];
            final uid = context.read<AuthProvider>().user?.uid;
            return RecipeCard(
              recipe: recipe,
              isFavorite: provider.isFavorite(recipe.id),
              onFavoriteTap: uid == null
                  ? null
                  : () => provider.toggleFavorite(uid, recipe.id),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DetailsScreen(recipeId: recipe.id),
                  ),
                );
              },
            );
          },
        );
    }
  }
}
