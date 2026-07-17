import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';

class StorageService {
  // Singleton yapısı: Uygulama boyunca tek bir instance (kopya) kullanılmasını sağlar.
  static final StorageService instance = StorageService._init();
  static Database? _database;

  StorageService._init();

  // Veritabanını getirir. Yoksa önce oluşturur.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expenses.db');
    return _database!;
  }

  // Veritabanı dosyasının cihazda oluşturulması
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Tablo oluşturma komutu (SQL)
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // --- CRUD (Oluştur, Oku, Güncelle, Sil) İŞLEMLERİ ---

  // 1. Yeni harcama ekleme
  Future<Expense> insertExpense(Expense expense) async {
    final db = await instance.database;
    // toMap() kullanarak Dart objesini veritabanına uygun hale getiriyoruz
    final id = await db.insert('expenses', expense.toMap());
    expense.id = id;
    return expense;
  }

  // 2. Tüm harcamaları okuma (Tarihe göre en yeniden en eskiye sıralı)
  Future<List<Expense>> getAllExpenses() async {
    final db = await instance.database;
    
    // date sütununa göre azalan (DESC) sırada getir
    final result = await db.query('expenses', orderBy: 'date DESC');

    // Gelen Map listesini Expense nesnelerine dönüştür
    return result.map((json) => Expense.fromMap(json)).toList();
  }

  // (Opsiyonel) Harcama silme özelliği eklemek isterseniz:
  Future<int> deleteExpense(int id) async {
    final db = await instance.database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}