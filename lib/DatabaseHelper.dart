import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const _databaseName = "vango_database.db";
  static const _databaseVersion = 1;

  // Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _database;

  DatabaseHelper._privateConstructor();

  Future<bool> authenticateCommuter(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'commuter',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  // Returns commuterId if credentials are correct, otherwise null
  Future<int?> getCommuterId(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'commuter',
      columns: ['commuterId'],
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    if (result.isNotEmpty) {
      return result.first['commuterId'] as int;
    }
    return null;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE manager (
        managerId INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        firstname TEXT NOT NULL,
        middlename TEXT,
        lastname TEXT NOT NULL,
        gender TEXT,
        terminalId INTEGER,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE fare (
        fareId INTEGER PRIMARY KEY AUTOINCREMENT,
        terminalId INTEGER,
        destination TEXT NOT NULL,
        category TEXT NOT NULL,
        fare double NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE dispatcher (
        dispatcherId INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        firstname TEXT NOT NULL,
        middlename TEXT,
        lastname TEXT NOT NULL,
        role TEXT NOT NULL,
        terminalId INTEGER,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE van (
        vanId INTEGER PRIMARY KEY AUTOINCREMENT,
        plateNum TEXT NOT NULL,
        ORNum TEXT NOT NULL,
        CRNum TEXT NOT NULL,
        cooperative TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        terminalId INTEGER,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cargo (
        cargoId INTEGER PRIMARY KEY AUTOINCREMENT,
        item TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        date date NOT NULL,
        sender TEXT NOT NULL,
        receiver TEXT NOT NULL,
        terminalId INTEGER,
        driverId INTEGER,
        vanId INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE terminal (
        terminalId INTEGER PRIMARY KEY AUTOINCREMENT,
        terminalName TEXT NOT NULL,
        address TEXT NOT NULL,
        businessPermitNum TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE dispatch (
        dispatchId INTEGER PRIMARY KEY AUTOINCREMENT,
        terminalId INTEGER,
        driverId INTEGER,
        vanId INTEGER,
        cooperativeId INTEGER,
        date date NOT NULL,
        destination TEXT NOT NULL,
        arrival time,
        departure time,
        maleQuantity INTEGER,
        femaleQuantity INTEGER,
        ticketNum TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE driver (
        driverId INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        firstname TEXT NOT NULL,
        middlename TEXT,
        lastname TEXT NOT NULL,
        role TEXT NOT NULL,
        licenseNumber TEXT NOT NULL,
        vanId INTEGER,
        cooperativeId INTEGER,
        membershipIDNumber TEXT NOT NULL,
        terminalId INTEGER,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE commuter (
        commuterId INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        firstname TEXT NOT NULL,
        middlename TEXT,
        lastname TEXT NOT NULL,
        gender TEXT,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE rental (
        rentalId INTEGER PRIMARY KEY AUTOINCREMENT,
        date date NOT NULL,
        commuterId INTEGER,
        customerContact TEXT NOT NULL,
        destination TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        dateNeed date NOT NULL,
        days INTEGER NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cooperative (
        cooperativeId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE terminal_requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        terminalName TEXT NOT NULL,
        address TEXT NOT NULL,
        businessPermitNum TEXT NOT NULL,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        firstname TEXT NOT NULL,
        middlename TEXT,
        lastname TEXT NOT NULL,
        gender TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE membership_requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        firstname TEXT NOT NULL,
        middlename TEXT,
        lastname TEXT NOT NULL,
        role TEXT NOT NULL,
        licenseNumber TEXT NOT NULL,
        plateNumber TEXT NOT NULL,
        orNumber TEXT NOT NULL,
        crNumber TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        cooperative TEXT NOT NULL,
        membershipIdNumber TEXT NOT NULL,
        terminalId INTEGER,
        status TEXT NOT NULL
      )
    ''');
  }
}