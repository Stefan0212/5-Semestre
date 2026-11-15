import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  static Database? _database;

  factory DbHelper() => _instance;

  DbHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'abastece_mais.db');

    return await openDatabase(
      path,
      version: 1,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  // Habilita as chaves estrangeiras no SQLite
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabela do Veículo (limite de 1 será tratado no repositório/controller)
    await db.execute('''
      CREATE TABLE veiculo (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tipo TEXT NOT NULL,
        marca TEXT NOT NULL,
        modelo TEXT NOT NULL,
        ano TEXT NOT NULL,
        cilindrada TEXT NOT NULL
      )
    ''');

    // Tabela de Abastecimentos com ON DELETE CASCADE
    await db.execute('''
      CREATE TABLE abastecimento (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        veiculo_id INTEGER NOT NULL,
        tipo_combustivel TEXT NOT NULL,
        preco_litro REAL NOT NULL,
        quantidade_litros REAL NOT NULL,
        quilometragem REAL NOT NULL,
        data_hora TEXT NOT NULL,
        FOREIGN KEY (veiculo_id) REFERENCES veiculo (id) ON DELETE CASCADE
      )
    ''');
  }
}