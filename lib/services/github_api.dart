import 'dart:convert';

import 'package:github_explorer_app/models/repo.dart';
import 'package:http/http.dart' as http;

class GitHubApi {
  Future<Repo> searchRepo(String query, {int page = 1, int perPage = 30}) async{
    final url = Uri.parse('https://api.github.com/search/repositories?q=$query&page=$page&per_page=$perPage');

    final res = await http.get(url);

    if(res.statusCode != 200){
      throw Exception("Failed to fetch data");
    }

    final data = jsonDecode(res.body);
    return Repo.fromJson(data);
  }
}