import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/hadith.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'hadith_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE hadiths (
        number INTEGER PRIMARY KEY,
        hadith TEXT,
        hukm TEXT,
        rawi TEXT,
        mohaddith TEXT,
        source TEXT,
        pageOrNumber TEXT
      )
    ''');
  }

  Future<int> insertHadith(Hadith hadith) async {
    Database db = await database;
    return await db.insert(
      'hadiths',
      hadith.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Hadith>> getHadithsBySource(String source, {String? query}) async {
    Database db = await database;
    String whereClause = 'source = ?';
    List<dynamic> whereArgs = [source];
    
    if (query != null && query.isNotEmpty) {
      whereClause += ' AND (hadith LIKE ? OR rawi LIKE ?)';
      whereArgs.addAll(['%$query%', '%$query%']);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'hadiths',
      where: whereClause,
      whereArgs: whereArgs,
    );

    return List.generate(maps.length, (i) {
      return Hadith.fromMap(maps[i]);
    });
  }

  Future<List<String>> getAllSourcesExcept(List<String> excludedSources) async {
    Database db = await database;
    String whereClause = excludedSources.map((_) => 'source != ?').join(' AND ');
    final List<Map<String, dynamic>> maps = await db.query(
      'hadiths',
      columns: ['source'],
      distinct: true,
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: excludedSources.isNotEmpty ? excludedSources : null,
    );

    return maps.map((m) => m['source'] as String).toList();
  }

  Future<List<Hadith>> searchHadiths(String query) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'hadiths',
      where: 'hadith LIKE ? OR rawi LIKE ? OR source LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );

    return List.generate(maps.length, (i) {
      return Hadith.fromMap(maps[i]);
    });
  }
}
