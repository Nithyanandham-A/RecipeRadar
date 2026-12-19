
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';

class RecipeApi {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<Recipe>> searchRecipes(String query) async {
    final url = Uri.parse(
      '$baseUrl/search.php?s=${Uri.encodeComponent(query)}',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body);

        final meals = data['meals'];

        if (meals == null) {
          return [];
        }

        final List<Recipe> recipes = (meals as List)
            .map((meal) => Recipe.fromJson(
                  meal as Map<String, dynamic>,
                ))
            .toList();

        print('Fetched ${recipes.length} recipes');

        return recipes;
      } else {
        throw Exception(
          'Failed to load recipes. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Recipe API Error: $e');
      rethrow;
    }
  }
}
