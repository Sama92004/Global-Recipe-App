import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/recipe_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_widgets.dart';
import 'details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.uid;
      if (uid != null) {
        context.read<RecipeProvider>().loadFavoriteRecipesDetails(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final uid = context.read<AuthProvider>().user?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.get(context, 'favorites'), style: const TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: provider.isFavoritesLoading
            ? LoadingView(message: AppStrings.get(context, 'loading_favorites'))
            : provider.favoriteRecipesList.isEmpty
            ? EmptyView(message: AppStrings.get(context, 'no_favorites'))
            : GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.72,
          ),
          itemCount: provider.favoriteRecipesList.length,
          itemBuilder: (context, index) {
            final recipe = provider.favoriteRecipesList[index];
            return RecipeCard(
              recipe: recipe,
              isFavorite: true,
              onFavoriteTap: uid == null
                  ? null
                  : () {
                provider.toggleFavorite(uid, recipe.id);
                provider.loadFavoriteRecipesDetails(uid);
              },
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DetailsScreen(recipeId: recipe.id),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
