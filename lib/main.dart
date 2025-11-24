import 'package:flutter/material.dart';
import 'package:github_explorer_app/providers/favourites_provider.dart';
import 'package:github_explorer_app/providers/repo_provider.dart';
import 'package:github_explorer_app/screens/search_screen.dart';
import 'package:github_explorer_app/providers/theme_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(providers: [
      ChangeNotifierProvider(create: (context) => RepoProvider()),
      ChangeNotifierProvider(create: (context) => FavouritesProvider(),),
      ChangeNotifierProvider(create: (context) => ThemeProvider(),),
    ],
    child: const MyApp(),)
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return MaterialApp(
      title: 'GitHub Explorer App',
      debugShowCheckedModeBanner: false,
      themeMode: Provider.of<ThemeProvider>(context).themeMode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const SearchScreen(),

    );
  }
}
