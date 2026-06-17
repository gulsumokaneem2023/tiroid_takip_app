import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:typed_data';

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

    // ZORUNLU SIFIRLAMA: Eski kilitli/boş kalıntı varsa dosyayı tamamen siliyoruz
    if (await databaseExists(path)) {
      await deleteDatabase(path);
    }

    try {
      await Directory(dirname(path)).create(recursive: true);
    } catch (_) {}

    // Assets klasöründeki gerçek veritabanını kopyalıyoruz
    ByteData data = await rootBundle.load(join("assets", "tiroid_proje.db"));
    List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    
    await File(path).writeAsBytes(bytes, flush: true);

    return await openDatabase(path, version: 2);
  }

  Future<List<Map<String, dynamic>>> getHastalar() async {
    Database db = await database;
    return await db.query('hastalar');
  }
}