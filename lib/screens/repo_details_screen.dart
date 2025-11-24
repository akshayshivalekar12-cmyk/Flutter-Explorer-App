import 'package:flutter/material.dart';
import 'package:github_explorer_app/models/repo.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class RepoDetailsScreen extends StatefulWidget {
  final Items item;
  const RepoDetailsScreen({super.key, required this.item});

  @override
  State<RepoDetailsScreen> createState() => _RepoDetailsScreenState();
}


class _RepoDetailsScreenState extends State<RepoDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.blue,title: Text(item.name ?? '',  style: TextStyle(color: Colors.white),),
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: NetworkImage(item.owner?.avatarUrl ?? ''),
                ),
                const SizedBox(width: 12),
                Text(
                  item.owner?.login ?? '',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              item.name ?? '',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              item.description ?? '',
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Icon(Icons.star, color: Colors.amber.shade700),
                const SizedBox(width: 6),
                Text('${item.stargazersCount ?? 0}'),

                const SizedBox(width: 20),

                Icon(Icons.call_split, color: Colors.blue.shade700),
                const SizedBox(width: 6),
                Text('${item.forksCount ?? 0}'),
              ],
            ),

            const SizedBox(height: 15),

            Text(
              "Language: ${item.language ?? 'Unknown'}",
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
