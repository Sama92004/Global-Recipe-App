import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/auth_provider.dart';
import '../providers/recipe_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/state_widgets.dart';

class DetailsScreen extends StatefulWidget {
  final String recipeId;
  const DetailsScreen({super.key, required this.recipeId});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().loadRecipeDetails(widget.recipeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();

    if (provider.isDetailsLoading) {
      return Scaffold(body: LoadingView(message: AppStrings.get(context, 'loading_recipe')));
    }

    final recipe = provider.selectedRecipe;
    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: AppStrings.get(context, 'failed_load_recipe'),
          onRetry: () =>
              context.read<RecipeProvider>().loadRecipeDetails(widget.recipeId),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.primary,
            actions: [
              IconButton(
                icon: Icon(
                  provider.isFavorite(widget.recipeId)
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: provider.isFavorite(widget.recipeId) ? Colors.amber : Colors.white,
                ),
                onPressed: () {
                  final uid = context.read<AuthProvider>().user?.uid;
                  if (uid != null) {
                    context.read<RecipeProvider>().toggleFavorite(uid, widget.recipeId);
                  }
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: CachedNetworkImage(
                imageUrl: recipe.thumbnail,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const ColoredBox(color: AppColors.divider),
                errorWidget: (context, url, error) => const ColoredBox(
                  color: AppColors.divider,
                  child: Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 8,
                    children: [
                      if (recipe.category.isNotEmpty)
                        Chip(
                          label: Text(recipe.category),
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          labelStyle: const TextStyle(color: AppColors.primary),
                        ),
                      if (recipe.area.isNotEmpty)
                        Chip(
                          label: Text(recipe.area),
                          backgroundColor: AppColors.secondary.withOpacity(0.1),
                          labelStyle: const TextStyle(color: AppColors.secondary),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Text(
                    AppStrings.get(context, 'ingredients'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...recipe.ingredients.map(
                    (ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.circle,
                              size: 8, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ingredient.name,
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                          Text(
                            ingredient.measure,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    AppStrings.get(context, 'instructions'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    recipe.instructions.isEmpty
                        ? AppStrings.get(context, 'no_instructions')
                        : recipe.instructions,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.7,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
