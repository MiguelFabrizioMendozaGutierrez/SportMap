import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/court.dart';

class FavoritesService {
  Future<Database> get _db async => openDatabase(
    p.join(await getDatabasesPath(), 'sportmap.db'),
    version: 1,
    onCreate: (db, _) => db.execute(
      'CREATE TABLE favoritos (userId TEXT NOT NULL, courtId TEXT NOT NULL, name TEXT NOT NULL, sport TEXT NOT NULL, description TEXT NOT NULL, imageUrl TEXT NOT NULL, address TEXT NOT NULL, latitude REAL NOT NULL, longitude REAL NOT NULL, PRIMARY KEY(userId,courtId))',
    ),
  );
  Future<void> add(String userId, Court c) async {
    final db = await _db;
    await db.insert('favoritos', {
      'userId': userId,
      'courtId': c.id,
      'name': c.name,
      'sport': c.sport,
      'description': c.description,
      'imageUrl': c.imageUrl,
      'address': c.address,
      'latitude': c.latitude,
      'longitude': c.longitude,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> remove(String userId, String courtId) async {
    final db = await _db;
    await db.delete(
      'favoritos',
      where: 'userId = ? AND courtId = ?',
      whereArgs: [userId, courtId],
    );
  }

  Future<List<Map<String, Object?>>> list(String userId) async {
    final db = await _db;
    return db.query('favoritos', where: 'userId = ?', whereArgs: [userId]);
  }
}
