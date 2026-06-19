import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/habit.dart';
import '../models/appointment.dart';
import '../models/medicine.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Ouvrir ou créer la base de données
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('healthylife.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // Création des tables (aligné sur les modèles améliorés)
  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    // Table Users
    await db.execute('''
      CREATE TABLE users (
        id $idType,
        email $textType UNIQUE,
        password $textType,
        name $textType,
        avatar_url TEXT,
        created_at $textType,
        last_login_at TEXT
      )
    ''');

    // Table Habits (avec système de progression)
    await db.execute('''
      CREATE TABLE habits (
        id $idType,
        name $textType,
        description TEXT,
        icon $textType,
        target_value $intType,
        current_value $intType DEFAULT 0,
        unit $textType,
        date $textType,
        user_id $intType,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Table Appointments (avec infos complètes)
    await db.execute('''
      CREATE TABLE appointments (
        id $idType,
        doctorName $textType,
        speciality TEXT,
        date $textType,
        notes TEXT,
        diseaseType TEXT,
        is_completed INTEGER DEFAULT 0,
        reminder_enabled INTEGER DEFAULT 1,
        reminder_minutes_before $intType DEFAULT 60,
        user_id $intType,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Table Medicines (avec système de planning)
    await db.execute('''
      CREATE TABLE medicines (
        id $idType,
        name $textType,
        dosage $textType,
        frequency $textType,
        time_slots $textType,
        start_date $textType,
        end_date TEXT,
        notes TEXT,
        is_active INTEGER DEFAULT 1,
        user_id $intType,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Table Medicine Logs (historique des prises)
    await db.execute('''
      CREATE TABLE medicine_logs (
        id $idType,
        medicine_id $intType,
        scheduled_time $textType,
        taken_time TEXT,
        is_taken INTEGER DEFAULT 0,
        user_id $intType,
        FOREIGN KEY (medicine_id) REFERENCES medicines (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  // Gestion des upgrades
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Futures migrations
    }
  }

  // ===================== USER OPERATIONS =====================
  Future<User> createUser(User user) async {
    try {
      final db = await database;
      final id = await db.insert('users', user.toMap());
      return user.copyWith(id: id);
    } catch (e) {
      print('Erreur création utilisateur: $e');
      rethrow;
    }
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }
  /// Met à jour le nom et/ou l'avatar d'un utilisateur par son email
  Future<int> updateUserProfile({
    required String email,
    String? name,
    String? avatarUrl,
  }) async {
    final db = await database;

    // Préparer les champs à mettre à jour
    final Map<String, dynamic> data = {};
    if (name != null && name.isNotEmpty) data['name'] = name;
    if (avatarUrl != null && avatarUrl.isNotEmpty) data['avatar_url'] = avatarUrl;

    if (data.isEmpty) return 0; // rien à mettre à jour

    return await db.update(
      'users',
      data,
      where: 'email = ?',
      whereArgs: [email],
    );
  }


  // ===================== HABIT OPERATIONS =====================
  Future<Habit> createHabit(Habit habit) async {
    try {
      final db = await database;
      final id = await db.insert('habits', habit.toMap());
      return habit.copyWith(id: id);
    } catch (e) {
      print('Erreur création habitude: $e');
      rethrow;
    }
  }

  // Récupérer les habitudes pour une date spécifique
  Future<List<Habit>> getHabitsForDate(int userId, DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final maps = await db.query(
      'habits',
      where: 'user_id = ? AND date >= ? AND date < ?',
      whereArgs: [
        userId,
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
      orderBy: 'name ASC',
    );
    return maps.map((map) => Habit.fromMap(map)).toList();
  }

  // Récupérer toutes les habitudes d'un utilisateur
  Future<List<Habit>> getAllHabits(int userId) async {
    final db = await database;
    final maps = await db.query(
      'habits',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC, name ASC',
    );
    return maps.map((map) => Habit.fromMap(map)).toList();
  }

  Future<int> updateHabit(Habit habit) async {
    final db = await database;
    return await db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  Future<int> deleteHabit(int id) async {
    final db = await database;
    return await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  // Statistiques habitudes
  Future<Map<String, int>> getHabitsStats(int userId, DateTime date) async {
    final habits = await getHabitsForDate(userId, date);
    final total = habits.length;
    final completed = habits.where((h) => h.isCompleted).length;

    return {
      'total': total,
      'completed': completed,
      'pending': total - completed,
    };
  }

  // ===================== APPOINTMENT OPERATIONS =====================
  Future<Appointment> createAppointment(Appointment appointment) async {
    try {
      final db = await database;
      final id = await db.insert('appointments', appointment.toMap());
      return appointment.copyWith(id: id);
    } catch (e) {
      print('Erreur création rendez-vous: $e');
      rethrow;
    }
  }

  Future<List<Appointment>> getAppointments(int userId, {bool upcomingOnly = false}) async {
    final db = await database;

    String? where = 'user_id = ?';
    List<dynamic> whereArgs = [userId];

    if (upcomingOnly) {
      where = 'user_id = ? AND date >= ? AND is_completed = 0';
      whereArgs = [userId, DateTime.now().toIso8601String()];
    }

    final maps = await db.query(
      'appointments',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'date ASC',
    );
    return maps.map((map) => Appointment.fromMap(map)).toList();
  }

  Future<List<Appointment>> getTodayAppointments(int userId) async {
    final db = await database;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final maps = await db.query(
      'appointments',
      where: 'user_id = ? AND date >= ? AND date < ?',
      whereArgs: [
        userId,
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
      orderBy: 'date ASC',
    );
    return maps.map((map) => Appointment.fromMap(map)).toList();
  }

  Future<int> updateAppointment(Appointment appointment) async {
    final db = await database;
    return await db.update(
      'appointments',
      appointment.toMap(),
      where: 'id = ?',
      whereArgs: [appointment.id],
    );
  }

  Future<int> deleteAppointment(int id) async {
    final db = await database;
    return await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  // Supprimer tous les rendez-vous
  Future<int> deleteAllAppointments() async {
    final db = await database;
    return await db.delete('appointments');
  }

  // ===================== MEDICINE OPERATIONS =====================
  Future<Medicine> createMedicine(Medicine medicine) async {
    try {
      final db = await database;
      final id = await db.insert('medicines', medicine.toMap());
      return medicine.copyWith(id: id);
    } catch (e) {
      print('Erreur création médicament: $e');
      rethrow;
    }
  }

  Future<List<Medicine>> getMedicines(int userId, {bool activeOnly = true}) async {
    final db = await database;

    String? where = 'user_id = ?';
    List<dynamic> whereArgs = [userId];

    if (activeOnly) {
      where = 'user_id = ? AND is_active = 1';
    }

    final maps = await db.query(
      'medicines',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );
    return maps.map((map) => Medicine.fromMap(map)).toList();
  }

  Future<List<Medicine>> getTodayMedicines(int userId) async {
    final medicines = await getMedicines(userId);
    return medicines.where((m) => m.shouldTakeToday()).toList();
  }

  Future<int> updateMedicine(Medicine medicine) async {
    final db = await database;
    return await db.update(
      'medicines',
      medicine.toMap(),
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  Future<int> deleteMedicine(int id) async {
    final db = await database;
    return await db.delete('medicines', where: 'id = ?', whereArgs: [id]);
  }

  // ===================== MEDICINE LOG OPERATIONS =====================
  Future<int> logMedicineTaken(int medicineId, int userId, DateTime scheduledTime, {DateTime? takenTime}) async {
    final db = await database;
    return await db.insert('medicine_logs', {
      'medicine_id': medicineId,
      'user_id': userId,
      'scheduled_time': scheduledTime.toIso8601String(),
      'taken_time': (takenTime ?? DateTime.now()).toIso8601String(),
      'is_taken': 1,
    });
  }

  Future<bool> isMedicineTakenToday(int medicineId, String timeSlot) async {
    final db = await database;
    final now = DateTime.now();
    final parts = timeSlot.split(':');
    final scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );

    final maps = await db.query(
      'medicine_logs',
      where: 'medicine_id = ? AND scheduled_time = ? AND is_taken = 1',
      whereArgs: [medicineId, scheduledTime.toIso8601String()],
    );
    return maps.isNotEmpty;
  }

  // ===================== UTILITY =====================
  Future<void> deleteAllData() async {
    final db = await database;
    await db.delete('users');
    await db.delete('habits');
    await db.delete('appointments');
    await db.delete('medicines');
    await db.delete('medicine_logs');
  }

  Future close() async {
    final db = await database;
    _database = null;
    await db.close();
  }
}
