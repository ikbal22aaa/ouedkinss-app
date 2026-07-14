import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/alert.dart';
import '../models/listing.dart';
import '../models/webhook.dart';
import '../models/telegram_config.dart';

class DatabaseService {
  static Database? _database;
  static final DatabaseService instance = DatabaseService._init();

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ouedkniss_notifier.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom_complet TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        telephone TEXT,
        sexe TEXT NOT NULL,
        date_inscription TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user'
      )
    ''');

    await db.execute('''
      CREATE TABLE alertes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT NOT NULL,
        mot_cle TEXT NOT NULL,
        categorie TEXT,
        wilaya TEXT,
        prix_min REAL,
        prix_max REAL,
        etat TEXT,
        actif INTEGER DEFAULT 1,
        date_creation TEXT NOT NULL,
        utilisateur_id INTEGER,
        FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE annonces (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT NOT NULL,
        prix REAL NOT NULL,
        description TEXT,
        categorie TEXT NOT NULL,
        wilaya TEXT,
        commune TEXT,
        etat TEXT,
        image_url TEXT,
        source_url TEXT NOT NULL,
        date_annonce TEXT NOT NULL,
        alerte_id INTEGER,
        vu INTEGER DEFAULT 0,
        FOREIGN KEY (alerte_id) REFERENCES alertes(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE webhooks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        url TEXT NOT NULL,
        method TEXT DEFAULT 'POST',
        en_tetes TEXT,
        actif INTEGER DEFAULT 1,
        date_creation TEXT NOT NULL,
        utilisateur_id INTEGER,
        FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE telegram_config (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bot_token TEXT NOT NULL,
        chat_id TEXT NOT NULL,
        notifications_activees INTEGER DEFAULT 1,
        filtre_categories TEXT,
        date_creation TEXT NOT NULL,
        utilisateur_id INTEGER,
        FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE scan_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        alerte_id INTEGER,
        status TEXT NOT NULL,
        nouvelles_annonces INTEGER DEFAULT 0,
        message TEXT,
        date_scan TEXT NOT NULL,
        FOREIGN KEY (alerte_id) REFERENCES alertes(id) ON DELETE CASCADE
      )
    ''');

    await _seedData(db);
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> _seedData(Database db) async {
    final now = DateTime.now().toIso8601String();
    final hashedPassword = _hashPassword('password');

    await db.insert('utilisateurs', {
      'nom_complet': 'Admin',
      'email': 'admin@ouedkniss-notifier.com',
      'password': hashedPassword,
      'telephone': '0555123456',
      'sexe': 'homme',
      'date_inscription': now,
      'role': 'admin',
    });
    await db.insert('utilisateurs', {
      'nom_complet': 'Karim Boudiaf',
      'email': 'karim@test.com',
      'password': hashedPassword,
      'telephone': '0555123457',
      'sexe': 'homme',
      'date_inscription': now,
      'role': 'user',
    });

    final alerts = [
      {'titre': 'iPhone pas cher', 'mot_cle': 'iPhone', 'categorie': 'Électronique', 'wilaya': 'Alger', 'prix_min': 10000, 'prix_max': 50000, 'etat': 'Bon état', 'actif': 1, 'date_creation': now, 'utilisateur_id': 2},
      {'titre': 'Appartement Alger', 'mot_cle': 'appartement', 'categorie': 'Immobilier', 'wilaya': 'Alger', 'prix_min': 5000000, 'prix_max': 15000000, 'actif': 1, 'date_creation': now, 'utilisateur_id': 2},
      {'titre': 'Voiture pas chère', 'mot_cle': 'voiture', 'categorie': 'Véhicules', 'prix_min': 200000, 'prix_max': 1500000, 'etat': 'Très bon état', 'actif': 1, 'date_creation': now, 'utilisateur_id': 2},
      {'titre': 'PS5 occasion', 'mot_cle': 'PlayStation 5', 'categorie': 'Jeux vidéo', 'prix_min': 20000, 'prix_max': 60000, 'actif': 1, 'date_creation': now, 'utilisateur_id': 2},
    ];
    for (var a in alerts) {
      await db.insert('alertes', a);
    }

    final listings = [
      {'titre': 'iPhone 14 Pro Max 256GB', 'prix': 45000, 'description': 'iPhone en très bon état, vendu avec chargeur et coque', 'categorie': 'Électronique', 'wilaya': 'Alger', 'commune': 'Hydra', 'etat': 'Bon état', 'image_url': 'https://picsum.photos/seed/iphone/400/300', 'source_url': 'https://ouedkniss.com/iphone-14-pro-max', 'date_annonce': now, 'alerte_id': 1, 'vu': 0},
      {'titre': 'iPhone 13 128GB Rose', 'prix': 32000, 'description': 'iPhone 13 comme neuf, utilisé 3 mois', 'categorie': 'Électronique', 'wilaya': 'Oran', 'etat': 'Très bon état', 'image_url': 'https://picsum.photos/seed/iphone13/400/300', 'source_url': 'https://ouedkniss.com/iphone-13', 'date_annonce': now, 'alerte_id': 1, 'vu': 0},
      {'titre': 'Appartement F3 Bab Ezzouar', 'prix': 8500000, 'description': 'Appartement 3 pièces, 80m², 3ème étage avec ascenseur', 'categorie': 'Immobilier', 'wilaya': 'Alger', 'commune': 'Bab Ezzouar', 'image_url': 'https://picsum.photos/seed/appart/400/300', 'source_url': 'https://ouedkniss.com/appartement-bab-ezzouar', 'date_annonce': now, 'alerte_id': 2, 'vu': 0},
      {'titre': 'Renault Clio 4 2016', 'prix': 800000, 'description': 'Clio 4 essence, 90000km, bien entretenue', 'categorie': 'Véhicules', 'wilaya': 'Blida', 'etat': 'Très bon état', 'image_url': 'https://picsum.photos/seed/clio/400/300', 'source_url': 'https://ouedkniss.com/clio-4', 'date_annonce': now, 'alerte_id': 3, 'vu': 0},
      {'titre': 'PlayStation 5 Digital + Manettes', 'prix': 45000, 'description': 'PS5 digitale avec 2 manettes et 3 jeux', 'categorie': 'Jeux vidéo', 'wilaya': 'Alger', 'commune': 'Kouba', 'etat': 'Comme neuf', 'image_url': 'https://picsum.photos/seed/ps5/400/300', 'source_url': 'https://ouedkniss.com/ps5', 'date_annonce': now, 'alerte_id': 4, 'vu': 0},
      {'titre': 'Samsung Galaxy S23 Ultra', 'prix': 52000, 'description': 'Samsung S23 Ultra 512GB, neuf sous blister', 'categorie': 'Électronique', 'wilaya': 'Constantine', 'etat': 'Neuf', 'image_url': 'https://picsum.photos/seed/samsung/400/300', 'source_url': 'https://ouedkniss.com/samsung-s23', 'date_annonce': now, 'alerte_id': 1, 'vu': 0},
    ];
    for (var l in listings) {
      await db.insert('annonces', l);
    }

    await db.insert('webhooks', {
      'nom': 'Discord Alertes',
      'url': 'https://discord.com/api/webhooks/votre_webhook_id',
      'method': 'POST',
      'actif': 1,
      'date_creation': now,
      'utilisateur_id': 2,
    });

    await db.insert('telegram_config', {
      'bot_token': '8818887417:AAHHq3dMFpNacjhhtl6rXZ1DiyGiqogLFSo',
      'chat_id': '6664397710',
      'notifications_activees': 1,
      'date_creation': now,
      'utilisateur_id': 2,
    });
  }

  // ─── AUTH ───────────────────────────────────────────────────

  Future<User?> login(String email, String password) async {
    final db = await database;
    final hashedPassword = _hashPassword(password);
    final results = await db.query(
      'utilisateurs',
      where: 'email = ? AND password = ?',
      whereArgs: [email, hashedPassword],
    );
    if (results.isNotEmpty) {
      return User.fromMap(results.first);
    }
    return null;
  }

  Future<int> register(User user) async {
    final db = await database;
    final userData = user.toMap();
    userData['password'] = _hashPassword(userData['password']);
    userData.remove('id');
    return await db.insert('utilisateurs', userData);
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final results = await db.query(
      'utilisateurs',
      where: 'email = ?',
      whereArgs: [email],
    );
    return results.isNotEmpty;
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final results = await db.query(
      'utilisateurs',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isNotEmpty) {
      return User.fromMap(results.first);
    }
    return null;
  }

  // ─── ALERTS ─────────────────────────────────────────────────

  Future<List<Alert>> getAlerts({int? userId, String? categorie, bool? actif}) async {
    final db = await database;
    String sql = 'SELECT * FROM alertes WHERE 1=1';
    List<dynamic> args = [];

    if (userId != null) {
      sql += ' AND utilisateur_id = ?';
      args.add(userId);
    }
    if (categorie != null && categorie.isNotEmpty) {
      sql += ' AND categorie = ?';
      args.add(categorie);
    }
    if (actif != null) {
      sql += ' AND actif = ?';
      args.add(actif ? 1 : 0);
    }
    sql += ' ORDER BY date_creation DESC';

    final results = await db.rawQuery(sql, args);
    return results.map((m) => Alert.fromMap(m)).toList();
  }

  Future<int> createAlert(Alert alert) async {
    final db = await database;
    final alertMap = alert.toMap();
    alertMap.remove('id');
    return await db.insert('alertes', alertMap);
  }

  Future<int> updateAlert(Alert alert) async {
    final db = await database;
    final alertMap = alert.toMap();
    alertMap.remove('id');
    return await db.update(
      'alertes',
      alertMap,
      where: 'id = ?',
      whereArgs: [alert.id],
    );
  }

  Future<int> toggleAlert(int alertId, bool actif) async {
    final db = await database;
    return await db.update(
      'alertes',
      {'actif': actif ? 1 : 0},
      where: 'id = ?',
      whereArgs: [alertId],
    );
  }

  Future<int> deleteAlert(int alertId) async {
    final db = await database;
    return await db.delete('alertes', where: 'id = ?', whereArgs: [alertId]);
  }

  Future<int> getAlertCount({int? userId}) async {
    final db = await database;
    String sql = 'SELECT COUNT(*) as count FROM alertes WHERE actif = 1';
    List<dynamic> args = [];
    if (userId != null) {
      sql += ' AND utilisateur_id = ?';
      args.add(userId);
    }
    final result = await db.rawQuery(sql, args);
    return result.first['count'] as int;
  }

  // ─── LISTINGS ───────────────────────────────────────────────

  Future<List<Listing>> getListings({int? alerteId, String? categorie, String? wilaya, bool? seulementNonVus}) async {
    final db = await database;
    String sql = 'SELECT * FROM annonces WHERE 1=1';
    List<dynamic> args = [];

    if (alerteId != null) {
      sql += ' AND alerte_id = ?';
      args.add(alerteId);
    }
    if (categorie != null && categorie.isNotEmpty) {
      sql += ' AND categorie = ?';
      args.add(categorie);
    }
    if (wilaya != null && wilaya.isNotEmpty) {
      sql += ' AND wilaya LIKE ?';
      args.add('%$wilaya%');
    }
    if (seulementNonVus == true) {
      sql += ' AND vu = 0';
    }
    sql += ' ORDER BY date_annonce DESC';

    final results = await db.rawQuery(sql, args);
    return results.map((m) => Listing.fromMap(m)).toList();
  }

  Future<int> addListing(Listing listing) async {
    final db = await database;
    final listingMap = listing.toMap();
    listingMap.remove('id');
    return await db.insert('annonces', listingMap);
  }

  Future<int> markListingAsRead(int listingId) async {
    final db = await database;
    return await db.update(
      'annonces',
      {'vu': 1},
      where: 'id = ?',
      whereArgs: [listingId],
    );
  }

  Future<int> getUnreadListingCount({int? alerteId}) async {
    final db = await database;
    String sql = 'SELECT COUNT(*) as count FROM annonces WHERE vu = 0';
    List<dynamic> args = [];
    if (alerteId != null) {
      sql += ' AND alerte_id = ?';
      args.add(alerteId);
    }
    final result = await db.rawQuery(sql, args);
    return result.first['count'] as int;
  }

  Future<int> getTotalListingCount({int? alerteId}) async {
    final db = await database;
    String sql = 'SELECT COUNT(*) as count FROM annonces';
    List<dynamic> args = [];
    if (alerteId != null) {
      sql += ' WHERE alerte_id = ?';
      args.add(alerteId);
    }
    final result = await db.rawQuery(sql, args);
    return result.first['count'] as int;
  }

  // ─── WEBHOOKS ──────────────────────────────────────────────

  Future<List<Webhook>> getWebhooks({int? userId}) async {
    final db = await database;
    String sql = 'SELECT * FROM webhooks WHERE 1=1';
    List<dynamic> args = [];
    if (userId != null) {
      sql += ' AND utilisateur_id = ?';
      args.add(userId);
    }
    sql += ' ORDER BY date_creation DESC';
    final results = await db.rawQuery(sql, args);
    return results.map((m) => Webhook.fromMap(m)).toList();
  }

  Future<int> createWebhook(Webhook webhook) async {
    final db = await database;
    final map = webhook.toMap();
    map.remove('id');
    return await db.insert('webhooks', map);
  }

  Future<int> deleteWebhook(int webhookId) async {
    final db = await database;
    return await db.delete('webhooks', where: 'id = ?', whereArgs: [webhookId]);
  }

  // ─── TELEGRAM ──────────────────────────────────────────────

  Future<TelegramConfig?> getTelegramConfig({int? userId}) async {
    final db = await database;
    String sql = 'SELECT * FROM telegram_config WHERE 1=1';
    List<dynamic> args = [];
    if (userId != null) {
      sql += ' AND utilisateur_id = ?';
      args.add(userId);
    }
    final results = await db.rawQuery(sql, args);
    if (results.isNotEmpty) {
      return TelegramConfig.fromMap(results.first);
    }
    return null;
  }

  Future<int> saveTelegramConfig(TelegramConfig config) async {
    final db = await database;
    final map = config.toMap();
    map.remove('id');

      final existing = await getTelegramConfig(userId: config.utilisateurId);
    if (existing != null) {
      return await db.update('telegram_config', map,
          where: 'utilisateur_id = ?', whereArgs: [config.utilisateurId]);
    }
    return await db.insert('telegram_config', map);
  }

  Future<int> deleteTelegramConfig(int userId) async {
    final db = await database;
    return await db.delete('telegram_config',
        where: 'utilisateur_id = ?', whereArgs: [userId]);
  }

  // ─── SCAN LOGS ─────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getScanLogs({int? alerteId, int limit = 20}) async {
    final db = await database;
    String sql = 'SELECT * FROM scan_logs WHERE 1=1';
    List<dynamic> args = [];
    if (alerteId != null) {
      sql += ' AND alerte_id = ?';
      args.add(alerteId);
    }
    sql += ' ORDER BY date_scan DESC LIMIT ?';
    args.add(limit);
    return await db.rawQuery(sql, args);
  }
}
