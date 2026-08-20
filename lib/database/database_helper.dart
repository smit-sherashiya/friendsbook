import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/friend.dart';
import '../models/user.dart';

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
      version: 6,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE friend_master(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        full_name TEXT NOT NULL,
        close_friend INTEGER NOT NULL DEFAULT 0,
        gender TEXT NOT NULL,
        age INTEGER NOT NULL,
        city TEXT NOT NULL,
        marital_status TEXT NOT NULL,
        mobile TEXT NOT NULL,
        email TEXT NOT NULL,
        instagram TEXT,
        facebook TEXT,
        linkedin TEXT,
        twitter TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE user_master(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    // Version 1 -> Version 2
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE user_master(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          full_name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          password TEXT NOT NULL
        )
      ''');
    }

    // Version 2 -> Version 3
    if (oldVersion < 3) {
      await db.execute('''
        ALTER TABLE friend_master
        ADD COLUMN user_id INTEGER NOT NULL DEFAULT 0
      ''');
    }

    // Version 3 -> Version 4
    if (oldVersion < 4) {
      await db.execute('''
        ALTER TABLE friend_master
        ADD COLUMN instagram TEXT
      ''');

      await db.execute('''
        ALTER TABLE friend_master
        ADD COLUMN facebook TEXT
      ''');

      await db.execute('''
        ALTER TABLE friend_master
        ADD COLUMN linkedin TEXT
      ''');
    }

    // Version 4 -> Version 5
    if (oldVersion < 5) {
      await db.execute('''
        ALTER TABLE friend_master
        ADD COLUMN twitter TEXT
      ''');
    }

    if (oldVersion < 6) {
      await db.execute('''
        ALTER TABLE friend_master
        ADD COLUMN close_friend INTEGER NOT NULL DEFAULT 0
      ''');
    }
  }

  // ============================================================
  // INSERT FRIEND
  // ============================================================

  Future<int> insertFriend(Friend friend) async {
    final db = await instance.database;

    return await db.insert(
      'friend_master',
      friend.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ============================================================
  // INSERT USER
  // ============================================================

  Future<int> insertUser(User user) async {
    final db = await instance.database;

    return await db.insert(
      'user_master',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // ============================================================
  // CHECK EMAIL
  // ============================================================

  Future<bool> emailExists(String email) async {
    final db = await instance.database;

    final result = await db.query(
      'user_master',
      where: 'email = ?',
      whereArgs: [email],
    );

    return result.isNotEmpty;
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<User?> checkLogin(
      String email,
      String password,
      ) async {
    final db = await instance.database;

    final result = await db.query(
      'user_master',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }

    return null;
  }

  // ============================================================
  // GET FRIENDS
  // ============================================================

  Future<List<Friend>> getAllFriends(int userId) async {
    final db = await instance.database;

    final result = await db.query(
      'friend_master',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'full_name ASC',
    );

    return result.map((e) => Friend.fromMap(e)).toList();
  }

  // ============================================================
  // UPDATE FRIEND
  // ============================================================

  Future<int> updateFriend(Friend friend) async {
    final db = await instance.database;

    return await db.update(
      'friend_master',
      friend.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [friend.id, friend.userId],
    );
  }

  // ============================================================
  // DELETE FRIEND
  // ============================================================

  Future<int> deleteFriend(int id) async {
    final db = await instance.database;

    return await db.delete(
      'friend_master',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}