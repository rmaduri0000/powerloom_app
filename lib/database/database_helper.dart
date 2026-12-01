import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _database;
  Future<Database> get database async => _database ??= await _initDatabase();

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'powerloom.db');
    final db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
    );
    await _insertDemoData(db);
    return db;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE textile_companies(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        textile_number TEXT NOT NULL UNIQUE,
        location TEXT NOT NULL,
        subdivision TEXT NOT NULL,
        owner TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE beams(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        beam_name TEXT NOT NULL,
        beam_number TEXT NOT NULL UNIQUE,
        page_count INTEGER NOT NULL,
        fiscal_year TEXT NOT NULL,
        rate REAL NOT NULL,
        beam_type TEXT NOT NULL,
        textile_company_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY(textile_company_id) REFERENCES textile_companies(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE employees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_number TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        mobile TEXT NOT NULL,
        aadhaar TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE daily_entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        employee_id INTEGER NOT NULL,
        beam_id INTEGER NOT NULL,
        page_count INTEGER NOT NULL,
        beam_type TEXT NOT NULL,
        textile_company_id INTEGER NOT NULL,
        subdivision TEXT NOT NULL,
        textile_amount REAL NOT NULL,
        employee_amount REAL NOT NULL,
        total_daily_count INTEGER NOT NULL,
        total_wage REAL NOT NULL,
        given_wage REAL NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY(employee_id) REFERENCES employees(id),
        FOREIGN KEY(beam_id) REFERENCES beams(id),
        FOREIGN KEY(textile_company_id) REFERENCES textile_companies(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE rate_master(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        beam_type TEXT NOT NULL,
        page_count_from INTEGER NOT NULL,
        page_count_to INTEGER NOT NULL,
        textile_rate REAL NOT NULL,
        employee_rate REAL NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _insertDemoData(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM textile_companies'),
    );
    if (count != null && count > 0) return;
    final now = DateTime.now().toIso8601String();
    final companyId = await db.insert('textile_companies', {
      'name': 'Demo Textile',
      'textile_number': 'T001',
      'location': 'Demo Location',
      'subdivision': 'A',
      'owner': 'Demo Owner',
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('employees', {
      'employee_number': 'E001',
      'name': 'Demo Employee',
      'mobile': '9999999999',
      'aadhaar': '',
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('beams', {
      'beam_name': 'Demo Beam',
      'beam_number': 'B001',
      'page_count': 3000,
      'fiscal_year': '2026-27',
      'rate': 0,
      'beam_type': 'Main',
      'textile_company_id': companyId,
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) =>
      database.then((db) => db.query(
            table,
            where: where,
            whereArgs: whereArgs,
            orderBy: orderBy,
          ));

  Future<int> insert(String table, Map<String, dynamic> values) async {
    final now = DateTime.now().toIso8601String();
    values['created_at'] = now;
    values['updated_at'] = now;
    return (await database).insert(table, values);
  }

  Future<int> update(String table, int id, Map<String, dynamic> values) async {
    values['updated_at'] = DateTime.now().toIso8601String();
    return (await database).update(table, values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(String table, int id) =>
      database.then((db) => db.delete(table, where: 'id = ?', whereArgs: [id]));

  Future<int> count(String table) async =>
      Sqflite.firstIntValue(await (await database)
          .rawQuery('SELECT COUNT(*) FROM $table')) ??
      0;

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<Object?>? args,
  ]) =>
      database.then((db) => db.rawQuery(sql, args));

  Future<void> clearAndInsert(
    String table,
    List<Map<String, dynamic>> rows,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(table);
      for (final row in rows) {
        await txn.insert(table, row);
      }
    });
  }
}
