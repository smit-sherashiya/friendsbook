import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/friend.dart';


class DatabaseHelper {

  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {

    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('friends_book.db');

    return _database!;
  }

  Future<Database> _initDB(String fileName) async {

    final dbPath = await getDatabasesPath();

    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }


  Future _createDB(Database db, int version) async {

    await db.execute('''
  CREATE TABLE friend_master(

    id INTEGER PRIMARY KEY AUTOINCREMENT,

    full_name TEXT NOT NULL,

    gender TEXT NOT NULL,

    age INTEGER NOT NULL,

    city TEXT NOT NULL,

    marital_status TEXT NOT NULL,

    mobile TEXT NOT NULL,

    email TEXT NOT NULL

  )
  ''');
  }

  Future<int> insertFriend(Friend friend) async {
    final db = await instance.database;

    return await db.insert(
      'friend_master',
      friend.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Friend>> getAllFriends() async {
    final db = await instance.database;

    final result = await db.query(
      'friend_master',
      orderBy: 'full_name ASC',
    );

    return result.map((e) => Friend.fromMap(e)).toList();
  }

  Future<int> updateFriend(Friend friend) async {
    final db = await instance.database;

    return await db.update(
      'friend_master',
      friend.toMap(),
      where: 'id = ?',
      whereArgs: [friend.id],
    );
  }

  Future<int> deleteFriend(int id) async {
    final db = await instance.database;

    return await db.delete(
      'friend_master',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Friend>> searchFriends(String keyword) async {
    final db = await instance.database;

    final result = await db.query(
      'friend_master',
      where: 'full_name LIKE ?',
      whereArgs: ['%$keyword%'],
    );

    return result.map((e) => Friend.fromMap(e)).toList();
  }
}