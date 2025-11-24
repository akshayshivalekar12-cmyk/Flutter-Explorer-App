import 'package:flutter/cupertino.dart';
import 'package:github_explorer_app/models/repo.dart';
import 'package:github_explorer_app/services/database_service.dart';

class FavouritesProvider with ChangeNotifier{
  List<Items> favourites = [];

  FavouritesProvider(){
    loadFavourites();
  }

  Future<void> loadFavourites() async{
    favourites = await DatabaseService.instance.getFavourites();
    notifyListeners();
  }

  Future<void> toggleFavourites(Items item) async{
    final isFav = await DatabaseService.instance.isFavourite(item.id as int);

    if(isFav){
      await DatabaseService.instance.deleteFavourite(item.id as int);
    }else{
      final Map<String,dynamic> favourites = {
        'id': item.id,
        'name': item.name,
        'description': item.description,
        'avatarUrl': item.owner?.avatarUrl ?? '',
        'login': item.owner?.login ?? '',
        'stargazersCount': item.stargazersCount as int? ?? 0,
        'forksCount': item.forksCount as int? ?? 0,
        'language': item.language ?? '',
      };
      await DatabaseService.instance.insertFavourite(favourites);
    }
    await loadFavourites();
  }

  bool isFavourite(Items item){
    return favourites.any((element) => element.id == item.id,);
  }


}