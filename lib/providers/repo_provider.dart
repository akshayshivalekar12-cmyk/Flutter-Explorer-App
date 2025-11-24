import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../models/repo.dart';
import '../services/database_service.dart';
import '../services/github_api.dart';

class RepoProvider with ChangeNotifier{
  final GitHubApi _api = GitHubApi();

  Repo repo = Repo();
  bool isLoading = false;
  bool isLoadingMore = false;
  String? error;

  int _currentPage = 1;
  String _currentQuery = '';
  final int _perPage = 30;

  Future<void> searchRepo(String query, {int page = 1, int perPage = 30}) async {
    if (query.isEmpty) return;

    _currentQuery = query;
    _currentPage = 1;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await _api.searchRepo(query, page: 1, perPage: _perPage);

      final rawJson = jsonEncode(response.toJson());
      await DatabaseService.instance.cacheRepoResult(rawJson);

      repo = response;
    } catch (e) {
      final cached = await DatabaseService.instance.getCachedRepoResult();

      if (cached != null) {
        repo = Repo.fromJson(jsonDecode(cached));
        error = "Loaded offline cached data";
      } else {
        error = "Failed to load data";
      }
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (isLoadingMore || _currentQuery.isEmpty) return;

    isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;

      final response = await _api.searchRepo(
        _currentQuery,
        page: _currentPage,
        perPage: _perPage,
      );

      repo.items?.addAll(response.items ?? []);
    } catch (e) {
      error = "Failed to load more data";
      _currentPage--;
    }

    isLoadingMore = false;
    notifyListeners();
  }
}