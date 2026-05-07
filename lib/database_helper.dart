import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, "tiroid_proje.db");

    // Veritabanını assets'ten kopyalayalım
    var exists = await databaseExists(path);

    if (!exists) {
      try {
        await Directory(dirname(path)).create(recursive: true);
      } catch (_) {}

      // Assets'ten dosyayı oku (Yolun tam doğru olduğundan emin olalım)
      ByteData data = await rootBundle.load("assets/tiroid_proje.db");
      List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      
      // Telefonun hafızasına yaz
      await File(path).writeAsBytes(bytes, flush: true);
      print("Veritabanı başarıyla kopyalandı.");
    } else {
      print("Veritabanı zaten mevcut.");
    }

    return await openDatabase(path);
  }

  // Tüm hastaları getiren fonksiyon
  Future<List<Map<String, dynamic>>> getHastalar() async {
    Database db = await database;
    return await db.query('hastalar');
  }
}