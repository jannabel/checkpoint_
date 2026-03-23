// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';
// import 'package:employee_checkpoint/shared/models/employee.dart';
// import 'package:employee_checkpoint/shared/models/employee_punch.dart';
// import 'package:logger/logger.dart';

// class DatabaseHelper {
//   static final DatabaseHelper _instance = DatabaseHelper._internal();
//   static Database? _database;
//   final _logger = Logger();

//   factory DatabaseHelper() => _instance;

//   DatabaseHelper._internal();

//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDatabase();
//     return _database!;
//   }

//   Future<Database> _initDatabase() async {
//     final path = join(await getDatabasesPath(), 'employee_checkpoint.db');
//     _logger.i('Initializing database at: $path');
//     return await openDatabase(
//       path,
//       version: 1,
//       onCreate: _createDb,
//     );
//   }

//   Future<void> _createDb(Database db, int version) async {
//     _logger.i('Creating database tables...');
//     // Create employees table
//     await db.execute('''
//       CREATE TABLE employees(
//         code TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         department TEXT NOT NULL,
//         isAdmin INTEGER NOT NULL DEFAULT 0
//       )
//     ''');

//     // Create punches table
//     await db.execute('''
//       CREATE TABLE punches(
//         id INTEGER PRIMARY KEY,
//         employeeCode TEXT NOT NULL,
//         timestamp TEXT NOT NULL,
//         status TEXT NOT NULL,
//         FOREIGN KEY (employeeCode) REFERENCES employees (code)
//       )
//     ''');

//     _logger.i('Inserting sample employees...');
//     // Insert sample employees
//     for (final employee in sampleEmployees) {
//       await db.insert(
//         'employees',
//         {
//           'code': employee.code,
//           'name': employee.fullName,
//           'department': employee.department,
//           // 'isAdmin': employee.isAdmin ? 1 : 0,
//         },
//         conflictAlgorithm: ConflictAlgorithm.replace,
//       );
//     }
//     _logger.i('Database initialization complete');
//   }

//   // Employee operations
//   Future<List<Employee>> getEmployees() async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query('Employees');
//     _logger.d('Retrieved ${maps.length} employees from database');
//     return List.generate(maps.length, (i) {
//       return Employee(
//         id: maps[i]['id'] as int,
//         code: maps[i]['code'] as String,
//         fullName: maps[i]['name'] as String,
//         department: maps[i]['department'] as String,
//         // isAdmin: maps[i]['isAdmin'] == 1,
//       );
//     });
//   }

//   Future<Employee?> getEmployeeByCode(String code) async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'Employees',
//       where: 'code = ?',
//       whereArgs: [code],
//     );
//     _logger.d('Retrieved employee by code: $code, found: ${maps.isNotEmpty}');
//     if (maps.isEmpty) return null;
//     return Employee(
//       id: maps[0]['id'] as int,
//       code: maps[0]['code'] as String,
//       fullName: maps[0]['name'] as String,
//       department: maps[0]['department'] as String,
//       // isAdmin: maps[0]['isAdmin'] == 1,
//     );
//   }

//   // Punch operations
//   Future<void> recordPunch(EmployeePunch punch) async {
//     final db = await database;
//     _logger.i('Recording punch: ${punch.toJson()}');
//     await db.insert(
//       'punches',
//       {
//         'id': punch.id,
//         'employeeCode': punch.employeeCode,
//         'timestamp': punch.timestamp.toIso8601String(),
//         'status': punch.status,
//       },
//       conflictAlgorithm: ConflictAlgorithm.replace,
//     );
//     _logger.i('Punch recorded successfully');
//   }

//   Future<List<EmployeePunch>> getEmployeePunches(String employeeCode) async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'punches',
//       where: 'employeeCode = ?',
//       whereArgs: [employeeCode],
//       orderBy: 'timestamp DESC',
//     );
//     _logger.d('Retrieved ${maps.length} punches for employee: $employeeCode');
//     return List.generate(maps.length, (i) {
//       return EmployeePunch(
//         id: maps[i]['id'] as int,
//         employeeCode: maps[i]['employeeCode'] as String,
//         timestamp: DateTime.parse(maps[i]['timestamp'] as String),
//         status: maps[i]['status'] as String,
//       );
//     });
//   }

//   Future<List<EmployeePunch>> getPunchesByDateRange(
//     DateTime start,
//     DateTime end,
//   ) async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'punches',
//       where: 'timestamp BETWEEN ? AND ?',
//       whereArgs: [start.toIso8601String(), end.toIso8601String()],
//       orderBy: 'timestamp DESC',
//     );
//     _logger.d('Retrieved ${maps.length} punches between $start and $end');
//     return List.generate(maps.length, (i) {
//       return EmployeePunch(
//         id: maps[i]['id'] as int,
//         employeeCode: maps[i]['employeeCode'] as String,
//         timestamp: DateTime.parse(maps[i]['timestamp'] as String),
//         status: maps[i]['status'] as String,
//       );
//     });
//   }
// }
