
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/favourites_provider.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final favouritesProvider = FavouritesProvider();
  await favouritesProvider.loadFavourites();

  runApp(
    ChangeNotifierProvider.value(
      value: favouritesProvider,
      child: const RecipeRadarApp(),
    ),
  );
}

class RecipeRadarApp extends StatelessWidget {
  const RecipeRadarApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF287A58);

    return MaterialApp(
      title: 'RecipeRadar',
      debugShowCheckedModeBanner: false,

      themeMode: ThemeMode.system,

      // Light theme
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8F5),
          surfaceTintColor: Colors.transparent,
        ),
      ),

      // Dark theme
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF121A16),
        useMaterial3: true,
      ),

      home: const HomeScreen(),
    );
  }
}
