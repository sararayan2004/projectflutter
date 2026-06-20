import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'transaction.dart';

class SQLiteService {
  static Database? _db;

  static Future<void> initDB() async {
    final path = join(await getDatabasesPath(), 'expense.db');

    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            firebaseId TEXT,
            title TEXT,
            amount REAL,
            type TEXT,
            category TEXT,
            date TEXT,
            synced INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  // ➕ INSERT
  static Future<int> insert(TransactionModel t) async {
    return await _db!.insert(
      'transactions',
      t.toMap(),
    );
  }

  // 📥 GET ALL
  static Future<List<TransactionModel>> getAll() async {
    final data = await _db!.query(
      'transactions',
      orderBy: 'id DESC',
    );

    return data.map((e) => TransactionModel.fromMap(e)).toList();
  }

  // 📤 GET UNSYNCED
  static Future<List<TransactionModel>> getUnsyncedTransactions() async {
    final data = await _db!.query(
      'transactions',
      where: 'synced = ?',
      whereArgs: [0],
    );

    return data.map((e) => TransactionModel.fromMap(e)).toList();
  }

  // ✅ MARK AS SYNCED
  static Future<void> markAsSynced(
      int localId,
      String firebaseId,
      ) async {
    await _db!.update(
      'transactions',
      {
        'synced': 1,
        'firebaseId': firebaseId,
      },
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  // ✏️ UPDATE
  static Future<int> update(TransactionModel t) async {
    t.synced = 0; // يحتاج إعادة مزامنة

    return await _db!.update(
      'transactions',
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  // 🗑 DELETE
  static Future<int> delete(int id) async {
    return await _db!.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 🔍 GET BY ID
  static Future<TransactionModel?> getById(int id) async {
    final data = await _db!.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (data.isEmpty) return null;

    return TransactionModel.fromMap(data.first);
  }
}