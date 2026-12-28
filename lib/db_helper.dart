import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart' as sql;

class DBHelper {
  static Future<void> createTables(sql.Database database) async {
    await database.execute("""CREATE TABLE items(
        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        title TEXT,
        description TEXT,
        createdAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
      """);
  }

  static Future<sql.Database> db() async {
    return sql.openDatabase(
      'database_name.db',
      version: 1,
      onCreate: (sql.Database database, int version) async {
        await createTables(database);
      },
    );
  }

  // CREATE
  static Future<int> createItem(String title, String? description) async {
    final db = await DBHelper.db();
    final data = {'title': title, 'description': description};
    return await db.insert(
      'items',
      data,
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  // READ semua data (terbaru di atas)
  static Future<List<Map<String, dynamic>>> getItems() async {
    final db = await DBHelper.db();
    return db.query('items', orderBy: "id DESC");
  }

  // READ satu data berdasarkan id
  static Future<List<Map<String, dynamic>>> getItemById(int id) async {
    final db = await DBHelper.db();
    return db.query('items', where: "id = ?", whereArgs: [id], limit: 1);
  }

  // UPDATE: mengubah data yang sudah tersimpan
  static Future<int> updateItem(
    int id,
    String title,
    String? description,
  ) async {
    final db = await DBHelper.db();
    final data = {
      'title': title,
      'description': description,
      'createdAt': DateTime.now().toString(),
    };
    return await db.update('items', data, where: "id = ?", whereArgs: [id]);
  }

  // DELETE: menghapus data berdasarkan id
  static Future<void> deleteItem(int id) async {
    final db = await DBHelper.db();
    try {
      await db.delete('items', where: "id = ?", whereArgs: [id]);
    } catch (err) {
      debugPrint("Error menghapus item: $err");
    }
  }
}
