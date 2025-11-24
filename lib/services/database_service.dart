import 'package:github_explorer_app/models/repo.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService{
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> getDatabase() async{
    if(_database != null) return _database!;

    _database = await _initDB('favourites.db');
    return _database!;
  }


  Future<Database> _initDB(String filePath) async{
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async{
    await  db.execute('''
    CREATE TABLE favourites(
    id INTEGER PRIMARY KEY,
    name TEXT,
    description TEXT,
    avatarUrl TEXT,
    login TEXT,
    stargazersCount INTEGER,
    forksCount INTEGER,
    language TEXT
    );
    ''');

    await db.execute('''
    CREATE TABLE cached_repos(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      json TEXT
    );
  ''');
  }


  Future<void> insertFavourite(Map<String,dynamic> favourites) async{
    final db = await instance.getDatabase();
    await db.insert('favourites',
        favourites,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteFavourite(int id) async{
    final db = await instance.getDatabase();

    await db.delete('favourites', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Items>> getFavourites() async{
    final db = await instance.getDatabase();
    final res = await db.query('favourites');
    return res.map((e) => Items.fromDb(e)).toList();
  }

  Future<bool> isFavourite(int id) async{
    final db = await instance.getDatabase();
    final res = await db.query('favourites', where: 'id = ?', whereArgs: [id]);
    return res.isNotEmpty;
  }


  //for cached repos
  Future<void> clearCache() async {
    final db = await instance.getDatabase();
    await db.delete('cached_repos');
  }

  // SAVE LATEST SEARCH RESULT
  Future<void> cacheRepoResult(String json) async {
    final db = await instance.getDatabase();
    await clearCache(); // keep only last result

    await db.insert('cached_repos', {'json': json});
  }

  // LOAD CACHED SEARCH RESULT
  Future<String?> getCachedRepoResult() async {
    final db = await instance.getDatabase();
    final res = await db.query('cached_repos', limit: 1);

    if (res.isEmpty) return null;
    return res.first['json'] as String;
  }


}