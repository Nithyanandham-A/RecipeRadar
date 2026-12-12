# RecipeRadar – Week 2

RecipeRadar is a Flutter recipe browsing app built for the SkillMe internship.

## Week 2 features

- Navigate from a recipe card to its recipe details using `Navigator.push`.
- Pass the selected `Recipe` object to the detail screen.
- Search recipes live by name, category, or cuisine/area (case-insensitive).
- Show an empty state when a search has no matches.
- Add or remove recipes from favourites using the heart button.
- View saved recipes on a separate Favourites tab.
- Switch between Home and Favourites using the bottom navigation bar.

## Run the project

```bash
flutter pub get
flutter run
```

For a web build:

```bash
flutter build web
```

## Project structure

- `lib/models/recipe.dart` – Recipe data model
- `lib/data/recipe_data.dart` – Sample recipe data
- `lib/screens/home_screen.dart` – Home, search, favourites and bottom navigation
- `lib/screens/recipe_detail_screen.dart` – Recipe details
- `lib/widgets/recipe_card.dart` – Reusable recipe card
