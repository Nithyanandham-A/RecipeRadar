import 'package:flutter/material.dart';

import '../data/recipe_data.dart';
import '../models/recipe.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _searchQuery = '';
  final Set<String> _favoriteIds = <String>{};

  List<Recipe> get _filteredRecipes {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return sampleRecipes;
    return sampleRecipes.where((recipe) {
      return recipe.name.toLowerCase().contains(query) ||
          recipe.category.toLowerCase().contains(query) ||
          recipe.area.toLowerCase().contains(query);
    }).toList();
  }

  List<Recipe> get _favoriteRecipes => sampleRecipes
      .where((recipe) => _favoriteIds.contains(recipe.id))
      .toList();

  void _toggleFavorite(Recipe recipe) {
    setState(() {
      if (!_favoriteIds.add(recipe.id)) {
        _favoriteIds.remove(recipe.id);
      }
    });
  }

  Future<void> _openRecipe(Recipe recipe) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(
          recipe: recipe,
          isFavorite: _favoriteIds.contains(recipe.id),
          onFavoriteTap: () => _toggleFavorite(recipe),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isHome = _selectedIndex == 0;
    final recipes = isHome ? _filteredRecipes : _favoriteRecipes;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isHome ? 'RecipeRadar' : 'Your favourites',
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Color(0xFFE2EFE7),
              child: Icon(Icons.restaurant_menu, color: Color(0xFF287A58)),
            ),
          ),
        ],
      ),
      body: isHome
          ? _buildHomeContent(recipes)
          : _buildRecipeGrid(recipes, emptyMessage: 'No favourites yet',
              emptySubtitle: 'Tap the heart on a recipe to save it here.'),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
            if (index == 1) _searchQuery = '';
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favourites',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(List<Recipe> recipes) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find your next\nfavourite meal.',
                  style: TextStyle(fontSize: 29, height: 1.15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Simple ideas, delicious results.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
                const SizedBox(height: 18),
                TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search recipes...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() => _searchQuery = ''),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text('Popular recipes',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  '${recipes.length} ${recipes.length == 1 ? 'recipe' : 'recipes'} found',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        _recipeGridSliver(
          recipes,
          emptyMessage: 'No recipes found',
          emptySubtitle: 'Try another recipe name or category.',
        ),
      ],
    );
  }

  Widget _buildRecipeGrid(
    List<Recipe> recipes, {
    required String emptyMessage,
    required String emptySubtitle,
  }) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
            child: Text(
              '${recipes.length} saved ${recipes.length == 1 ? 'recipe' : 'recipes'}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
        ),
        _recipeGridSliver(
          recipes,
          emptyMessage: emptyMessage,
          emptySubtitle: emptySubtitle,
        ),
      ],
    );
  }

  Widget _recipeGridSliver(
    List<Recipe> recipes, {
    required String emptyMessage,
    required String emptySubtitle,
  }) {
    if (recipes.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.menu_book_outlined, size: 54, color: Color(0xFF8BA998)),
                const SizedBox(height: 14),
                Text(emptyMessage,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(emptySubtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final recipe = recipes[index];
            return RecipeCard(
              recipe: recipe,
              isFavorite: _favoriteIds.contains(recipe.id),
              onTap: () => _openRecipe(recipe),
              onFavoriteTap: () => _toggleFavorite(recipe),
            );
          },
          childCount: recipes.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
      ),
    );
  }
}
