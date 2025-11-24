import 'package:flutter/material.dart';
import 'package:github_explorer_app/providers/favourites_provider.dart';
import 'package:github_explorer_app/screens/repo_details_screen.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {

  @override
  void initState() {
    super.initState();
    Provider.of<FavouritesProvider>(context, listen: false).loadFavourites();
  }

  @override
  Widget build(BuildContext context) {
    final favouritesProvider = Provider.of<FavouritesProvider>(context);

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.blue,title: Text('Favourites',  style: TextStyle(color: Colors.white),),
      actions: [
        IconButton(
          icon: Icon(
            Provider.of<ThemeProvider>(context).isDark
                ? Icons.dark_mode
                : Icons.light_mode,
          ),
          onPressed: () {
            Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
          },
        ),
      ], iconTheme: IconThemeData(
            color: Colors.white,
          )),
      body: favouritesProvider.favourites.isEmpty
        ? const Center(child: Text('No favourites yet'),)
    : ListView.builder(
        itemCount: favouritesProvider.favourites.length,
          itemBuilder: (context, index) {
            final favourite = favouritesProvider.favourites[index];
            return ListTile(
                title: Text(favourite.name ?? ''),
                subtitle: Text(favourite.description ?? ''),
                trailing: IconButton(
                  onPressed: () =>
                      favouritesProvider.toggleFavourites(favourite),
                  icon: Icon(Icons.delete),
                ),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) {
               return RepoDetailsScreen(item: favourite);
              },)),
            );
          }));
  }
}
