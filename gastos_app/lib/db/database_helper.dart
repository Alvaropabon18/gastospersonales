import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/gasto.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'gastos.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE gastos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        monto REAL NOT NULL,
        categoria TEXT NOT NULL,
        fecha TEXT NOT NULL,
        descripcion TEXT
      )
    ''');
  }

  Future<int> insertarGasto(Gasto gasto) async {
    final db = await database;
    return await db.insert(
      'gastos',
      gasto.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Gasto>> obtenerGastos() async {
    final db = await database;
    final maps = await db.query('gastos', orderBy: 'fecha DESC');
    return maps.map((map) => Gasto.fromMap(map)).toList();
  }

  Future<List<Gasto>> obtenerGastosPorCategoria(String categoria) async {
    final db = await database;
    final maps = await db.query(
      'gastos',
      where: 'categoria = ?',
      whereArgs: [categoria],
      orderBy: 'fecha DESC',
    );
    return maps.map((map) => Gasto.fromMap(map)).toList();
  }

  Future<double> obtenerTotal() async {
    final db = await database;
    final result = await db.rawQuery('SELECT SUM(monto) as total FROM gastos');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<int> actualizarGasto(Gasto gasto) async {
    final db = await database;
    return await db.update(
      'gastos',
      gasto.toMap(),
      where: 'id = ?',
      whereArgs: [gasto.id],
    );
  }

  Future<int> eliminarGasto(int id) async {
    final db = await database;
    return await db.delete(
      'gastos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
