
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

class FavouritesProvider extends ChangeNotifier {
  static const String _storageKey = 'favourite_recipes';

  final Map<String, Recipe> _favourites = {};

  bool _isLoaded = false;

  List<Recipe> get favouriteRecipes =>
      _favourites.values.toList();

  bool get isLoaded => _isLoaded;

  bool isFavourite(String id) {
    return _favourites.containsKey(id);
  }

  Future<void> loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_storageKey);

    if (savedData != null) {
      final List<dynamic> decoded = jsonDecode(savedData);

      _favourites.clear();

      for (final item in decoded) {
        final data = Map<String, dynamic>.from(item);

        final recipe = Recipe(
          id: data['id'] ?? '',
          name: data['name'] ?? '',
          category: '',
          area: '',
          imageUrl: data['image'] ?? '',
          ingredients: [],
          instructions: '',
        );

        _favourites[recipe.id] = recipe;
      }
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggle(Recipe recipe) async {
    if (_favourites.containsKey(recipe.id)) {
      _favourites.remove(recipe.id);
    } else {
      _favourites[recipe.id] = recipe;
    }

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    final savedData = _favourites.values.map((recipe) {
      return {
        'id': recipe.id,
        'name': recipe.name,
        'image': recipe.imageUrl,
      };
    }).toList();

    await prefs.setString(
      _storageKey,
      jsonEncode(savedData),
    );
  }
}
