import 'dart:async';

import 'package:flutter/material.dart';
import 'package:github_explorer_app/providers/favourites_provider.dart';
import 'package:github_explorer_app/screens/repo_details_screen.dart';
import 'package:provider/provider.dart';

import '../providers/repo_provider.dart';
import '../providers/theme_provider.dart';
import 'favourites_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      final repoProvider = Provider.of<RepoProvider>(context, listen: false);

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !repoProvider.isLoadingMore) {
        repoProvider.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repoProvider = Provider.of<RepoProvider>(context);
    final favouritesProvider = Provider.of<FavouritesProvider>(context);


    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.blue, title: Text('GitHub Explorer App',  style: TextStyle(color: Colors.white),
      ),
      actions: [
       IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => FavouritesScreen()),),
       icon: Icon(Icons.favorite_border)),
        IconButton(
          icon: Icon(
            Provider.of<ThemeProvider>(context).isDark
                ? Icons.dark_mode
                : Icons.light_mode,
          ),
          onPressed: () {
            Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
          },
        ),],
        iconTheme: IconThemeData(
          color: Colors.white,
        ),),
      body: Padding(padding: EdgeInsets.all(12),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: "Search Repositories",
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => repoProvider.searchRepo(_controller.text),
              ),
            ),
            onChanged: (value) {
              if (_debounce?.isActive ?? false) _debounce!.cancel();

              _debounce = Timer(const Duration(milliseconds: 500), () {
                repoProvider.searchRepo(value);
              });
            },
          ),
          const SizedBox(height: 20),

          if (repoProvider.isLoading) const CircularProgressIndicator(color: Colors.blue,),

          if (repoProvider.error != null)
            Text(repoProvider.error!, style: const TextStyle(color: Colors.red)),

          Expanded(
              child: ListView.builder(
                controller: _scrollController,
            itemCount: repoProvider.repo.items?.length ?? 0,
            itemBuilder: (context, index) {
              final repo = repoProvider.repo.items![index];
              final isFav = favouritesProvider.isFavourite(repo);

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(repo.owner?.avatarUrl ?? ''),
                ),
                title: Text(
                  repo.name ?? '',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: 
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(repo.owner?.login ?? ''),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text('${repo.stargazersCount ?? 0}'),
                      ],
                    ),
                  ],
                ),

                trailing: IconButton(
                  onPressed: () => favouritesProvider.toggleFavourites(repo),
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : null,
                  ),
                ),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RepoDetailsScreen(item: repo),
                    ),
                  );
                },
              );
            }
          )),
          if (repoProvider.isLoadingMore)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CircularProgressIndicator(color: Colors.blue,),
            ),
        ],
      ),),
    );
  }
}
