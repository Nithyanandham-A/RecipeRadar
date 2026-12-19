
import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final RecipeApi _recipeApi = RecipeApi();
  final TextEditingController _searchController =
      TextEditingController();

  late Future<List<Recipe>> _recipesFuture;

  String _searchQuery = 'chicken';

  final Set<String> _favoriteIds = <String>{};
  final Map<String, Recipe> _savedRecipes = {};

  List<Recipe> get _favoriteRecipes =>
      _savedRecipes.values.toList();

  @override
  void initState() {
    super.initState();

    _searchController.text = 'chicken';

    // Fetch real recipes when the app launches.
    _recipesFuture = _recipeApi.searchRecipes('chicken');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchRecipes(String query) {
    final search = query.trim().isEmpty ? 'chicken' : query.trim();

    setState(() {
      _searchQuery = search;
      _recipesFuture = _recipeApi.searchRecipes(search);
    });
  }

  void _toggleFavorite(Recipe recipe) {
    setState(() {
      if (_favoriteIds.contains(recipe.id)) {
        _favoriteIds.remove(recipe.id);
        _savedRecipes.remove(recipe.id);
      } else {
        _favoriteIds.add(recipe.id);
        _savedRecipes[recipe.id] = recipe;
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

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHome = _selectedIndex == 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isHome ? 'RecipeRadar' : 'Your favourites',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Color(0xFFE2EFE7),
              child: Icon(
                Icons.restaurant_menu,
                color: Color(0xFF287A58),
              ),
            ),
          ),
        ],
      ),
      body: isHome
          ? _buildHomeContent()
          : _buildRecipeGrid(
              _favoriteRecipes,
              emptyMessage: 'No favourites yet',
              emptySubtitle:
                  'Tap the heart on a recipe to save it here.',
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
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

  Widget _buildHomeContent() {
    return CustomScrollView(
      keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find your next\nfavourite meal.',
                  style: TextStyle(
                    fontSize: 29,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Simple ideas, delicious results.',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 18),

                // API search field
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _searchRecipes,
                  decoration: InputDecoration(
                    hintText: 'Search recipes...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Search',
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: () =>
                          _searchRecipes(_searchController.text),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'Popular recipes',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Search results for "$_searchQuery"',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Fetch and display API results.
        FutureBuilder<List<Recipe>>(
          future: _recipesFuture,
          builder: (context, snapshot) {
            // Loading state
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            // Error state
            if (snapshot.hasError) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wifi_off,
                          size: 55,
                          color: Color(0xFF8BA998),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Something went wrong',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please check your internet connection '
                          'and try again.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: () =>
                              _searchRecipes(_searchQuery),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final recipes = snapshot.data ?? [];

            // Empty state
            if (recipes.isEmpty) {
              return _recipeGridSliver(
                [],
                emptyMessage: 'No recipes found',
                emptySubtitle:
                    'Try searching for another dish.',
              );
            }

            // Successful API response
            return _recipeGridSliver(
              recipes,
              emptyMessage: 'No recipes found',
              emptySubtitle: 'Try another search.',
            );
          },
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
              '${recipes.length} saved '
              '${recipes.length == 1 ? 'recipe' : 'recipes'}',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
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
                const Icon(
                  Icons.menu_book_outlined,
                  size: 54,
                  color: Color(0xFF8BA998),
                ),
                const SizedBox(height: 14),
                Text(
                  emptyMessage,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  emptySubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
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
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
      ),
    );
  }
}
