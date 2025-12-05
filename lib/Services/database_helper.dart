// lib/Services/database_helper.dart
import 'dart:convert';
import 'package:mobile2025/Entites/User.dart'; // Assurez-vous que ce chemin est correct
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // --- Singleton ---
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // --- Configuration ---
  static const String _dbName = 'mobile2025.db';
  static const int _dbVersion = 3; // Version d'Islem (la plus récente)

  // --- Noms des Tables ---
  static const String tableContents = 'contents'; // Module 1: Gestion Contenu
  static const String tableUsers = 'users'; // Module 3: Utilisateur
  static const String tableFavorites = 'favorites'; // Module 2: Favoris
  static const String tableReviews = 'reviews'; // Module 4: Avis
  static const String tableEvents = 'events'; // Module 5: Événements
  static const String tableHistory = 'history'; // Module 3: Historique

  // --- Accès à la base ---
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // --- Initialisation ---
  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), _dbName);
    // await deleteDatabase(path); // Décommentez pour forcer la recréation
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // --- Création des tables (une par module) ---
  Future<void> _onCreate(Database db, int version) async {
    // Table Contenu (Module 1: Amine)
    await db.execute('''
      CREATE TABLE $tableContents (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL CHECK (type IN ('audio', 'video', 'podcast')),
        title TEXT NOT NULL,
        artist TEXT,
        duration INTEGER,
        url TEXT,
        coverUrl TEXT,
        genre TEXT,
        tags TEXT, -- JSON: ["pop", "dance"]
        uploadedBy TEXT,
        uploadDate TEXT,
        views INTEGER DEFAULT 0,
        likes INTEGER DEFAULT 0,
        isPublic INTEGER DEFAULT 1 -- BOOLEAN
      )
    ''');

    // Table Utilisateurs (Module 3: Islem)
    await db.execute('''
      CREATE TABLE $tableUsers (
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        avatar TEXT,
        bio TEXT,
        favoriteGenres TEXT, -- JSON: ["Pop", "Dance"]
        isPremium INTEGER DEFAULT 0
      )
    ''');

    // Table Favoris (Module 2: Yosser)
    await db.execute('''
      CREATE TABLE $tableFavorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        contentId TEXT NOT NULL,
        playlist TEXT,
        addedAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES $tableUsers(id) ON DELETE CASCADE,
        FOREIGN KEY (contentId) REFERENCES $tableContents(id) ON DELETE CASCADE,
        UNIQUE(userId, contentId, playlist)
      )
    ''');

    // Table Avis (Module 4: Ranim)
    await db.execute('''
      CREATE TABLE $tableReviews (
        id TEXT PRIMARY KEY,
        contentId TEXT NOT NULL,
        userId TEXT NOT NULL,
        rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
        comment TEXT,
        date TEXT NOT NULL,
        isApproved INTEGER DEFAULT 1,
        FOREIGN KEY (contentId) REFERENCES $tableContents(id) ON DELETE CASCADE,
        FOREIGN KEY (userId) REFERENCES $tableUsers(id) ON DELETE CASCADE
      )
    ''');

    // Table Événements (Module 5: Rahme)
    await db.execute('''
      CREATE TABLE $tableEvents (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT,
        location TEXT,
        link TEXT,
        image TEXT,
        contentId TEXT,
        description TEXT,
        registeredUsers TEXT, -- JSON: ["u1", "u3"]
        FOREIGN KEY (contentId) REFERENCES $tableContents(id) ON DELETE SET NULL
      )
    ''');

    // Table Historique (Module 3: Islem)
    await db.execute('''
      CREATE TABLE $tableHistory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        contentId TEXT NOT NULL,
        listenedAt TEXT NOT NULL,
        duration INTEGER,
        FOREIGN KEY (userId) REFERENCES $tableUsers(id) ON DELETE CASCADE,
        FOREIGN KEY (contentId) REFERENCES $tableContents(id) ON DELETE CASCADE
      )
    ''');

    // Insérer données mock pour tests
    await _insertMockData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Logique de migration si _dbVersion change
  }

  // --- Données mock (basées sur le doc) ---
  Future<void> _insertMockData(Database db) async {
    // ... (Votre fonction _insertMockData complète va ici) ...
    // (J'utilise la version de votre deuxième fichier qui est la plus complète)
    await db.insert(tableUsers, {
      'id': 'u1', 'username': 'alice_bob', 'name': 'Alice',
      'email': 'alice@example.com', 'password': 'alice123',
      'avatar': 'lib/assets/images/avatar1.png', 'bio': 'Fan de musique',
      'favoriteGenres': jsonEncode(['Pop', 'Dance']), 'isPremium': 1,
    });
    await db.insert(tableContents, {
      'id': 'c1', 'type': 'audio', 'title': 'Shape of You', 'artist': 'Ed Sheeran',
      'duration': 235, 'url': 'https://example.com/audio.mp3',
      'coverUrl': 'https://example.com/cover.jpg', 'genre': 'Pop',
      'tags': jsonEncode(['pop', 'hit']), 'uploadedBy': 'admin',
      'uploadDate': '2025-01-01', 'views': 1000, 'likes': 500, 'isPublic': 1,
    });
    // ... (insertion des c2, c3, c4, history, favorites, reviews, events) ...
  }

  // --- Méthodes spécifiques par module (basé sur doc) ---

  // ###################################
  // Module 1: Gestion Contenu (Amine)
  // ###################################
  Future<List<Map<String, dynamic>>> getPublicContents() async {
    final db = await database;
    return db.query(tableContents, where: 'isPublic = ?', whereArgs: [1]);
  }

  Future<void> addContent(Map<String, dynamic> data) async {
    await insert(tableContents, data);
  }

  // --- MÉTHODES INTÉGRÉES DEPUIS VOTRE PREMIER FICHIER ---
  Future<void> updateContent(String id, Map<String, dynamic> data) async {
    await update(tableContents, data, id);
  }

  Future<void> deleteContent(String id) async {
    await delete(tableContents, id);
  }

  Future<void> incrementViews(String id) async {
    final db = await database;
    await db.rawUpdate('UPDATE $tableContents SET views = views + 1 WHERE id = ?', [id]);
  }

  Future<void> toggleLike(String id, bool add) async {
    final db = await database;
    await db.rawUpdate('UPDATE $tableContents SET likes = likes ${add ? '+' : '-'} 1 WHERE id = ?', [id]);
  }
  // --- FIN DE L'INTÉGRATION ---

  // ###################################
  // 2. Module Favoris (Yosser)
  // ###################################
  Future<List<Map<String, dynamic>>> getUserFavorites(String userId) async {
    final db = await database;
    return db.query(tableFavorites, where: 'userId = ?', whereArgs: [userId]);
  }

  Future<bool> toggleFavorite(String userId, String contentId, String? playlist) async {
    final db = await database;
    final exists = await db.query(
      tableFavorites,
      where: 'userId = ? AND contentId = ? AND playlist = ?',
      whereArgs: [userId, contentId, playlist ?? 'Mes Favoris']
    );

    if (exists.isNotEmpty) {
      await db.delete(
        tableFavorites,
        where: 'userId = ? AND contentId = ? AND playlist = ?',
        whereArgs: [userId, contentId, playlist ?? 'Mes Favoris']
      );
      return false; // Retiré
    } else {
      await insert(tableFavorites, {
        'userId': userId,
        'contentId': contentId,
        'playlist': playlist ?? 'Mes Favoris',
        'addedAt': DateTime.now().toIso8601String()
      });
      return true; // Ajouté
    }
  }

  Future<bool> isFavorite(String userId, String contentId, {String? playlist}) async {
    final db = await database;
    if (playlist != null) {
      final res = await db.query(
        tableFavorites,
        columns: ['id'],
        where: 'userId = ? AND contentId = ? AND playlist = ?',
        whereArgs: [userId, contentId, playlist],
        limit: 1,
      );
      return res.isNotEmpty;
    } else {
      final res = await db.query(
        tableFavorites,
        columns: ['id'],
        where: 'userId = ? AND contentId = ?',
        whereArgs: [userId, contentId],
        limit: 1,
      );
      return res.isNotEmpty;
    }
  }


  Future<List<Map<String, dynamic>>> getUserFavoritesDetails(String userId) async {
    final db = await database;
    return db.rawQuery(''' SELECT t1.*, t2.playlist, t2.addedAt FROM $tableContents t1 INNER JOIN $tableFavorites t2 ON t1.id = t2.contentId WHERE t2.userId = ? ORDER BY t2.addedAt DESC ''', [userId]);
  }

  Future<List<String>> getUserPlaylists(String userId) async {
    final db = await database;
    final result = await db.query( tableFavorites, columns: ['DISTINCT playlist'], where: 'userId = ?', whereArgs: [userId] );
    return result.map((row) => row['playlist'] as String).toList();
  }


  // --- Collections intelligentes (favoris) ---
  Future<List<Map<String, dynamic>>> getFavoriteGenreCounts(String userId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT c.genre AS genre, COUNT(*) AS total
      FROM $tableContents c
      JOIN $tableFavorites f ON c.id = f.contentId
      WHERE f.userId = ? AND c.genre IS NOT NULL AND c.genre != ''
      GROUP BY c.genre
      ORDER BY total DESC
      ''',
      [userId],
    );
  }

  Future<List<Map<String, dynamic>>> getFavoriteArtistCounts(String userId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT c.artist AS artist, COUNT(*) AS total
      FROM $tableContents c
      JOIN $tableFavorites f ON c.id = f.contentId
      WHERE f.userId = ? AND c.artist IS NOT NULL AND c.artist != ''
      GROUP BY c.artist
      ORDER BY total DESC
      ''',
      [userId],
    );
  }

  Future<List<Map<String, dynamic>>> getFavoriteDurationBuckets(String userId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT
        CASE
          WHEN c.duration IS NULL THEN 'Inconnue'
          WHEN c.duration < 180 THEN 'Courts (<3min)'
          WHEN c.duration <= 300 THEN 'Moyens (3-5min)'
          ELSE 'Longs (>5min)'
        END as bucket,
        COUNT(*) as total
      FROM $tableContents c
      JOIN $tableFavorites f ON c.id = f.contentId
      WHERE f.userId = ?
      GROUP BY bucket
      ORDER BY total DESC
      ''',
      [userId],
    );
  }

  // --- Recommandation rapide lors d'un ajout aux favoris ---
  Future<Map<String, dynamic>?> getQuickRecommendation(String contentId, String userId) async {
    final db = await database;

    // 1) Détails du morceau courant
    final current = await db.query(tableContents, where: 'id = ?', whereArgs: [contentId]);
    if (current.isEmpty) return null;
    final artist = current.first['artist'] as String?;
    final genre = current.first['genre'] as String?;

    // 2) Même artiste, non écouté
    if (artist != null && artist.isNotEmpty) {
      final sameArtist = await db.rawQuery('''
        SELECT * FROM $tableContents
        WHERE artist = ? AND id != ?
          AND id NOT IN (
            SELECT contentId FROM $tableHistory WHERE userId = ?
          )
        ORDER BY likes DESC
        LIMIT 1
      ''', [artist, contentId, userId]);
      if (sameArtist.isNotEmpty) return sameArtist.first;
    }

    // 3) Même genre, non écouté
    if (genre != null && genre.isNotEmpty) {
      final sameGenre = await db.rawQuery('''
        SELECT * FROM $tableContents
        WHERE genre = ? AND id != ?
          AND id NOT IN (
            SELECT contentId FROM $tableHistory WHERE userId = ?
          )
        ORDER BY likes DESC
        LIMIT 1
      ''', [genre, contentId, userId]);
      if (sameGenre.isNotEmpty) return sameGenre.first;
    }

    // 4) Fallback: Top global non écouté (populaire)
    final topGlobal = await db.rawQuery('''
      SELECT * FROM $tableContents
      WHERE id != ? AND id NOT IN (
        SELECT contentId FROM $tableHistory WHERE userId = ?
      )
      ORDER BY likes DESC
      LIMIT 1
    ''', [contentId, userId]);
    if (topGlobal.isNotEmpty) return topGlobal.first;

    return null;
  }


  // ###################################
  // Module 3: Utilisateur (Islem)
  // ###################################
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      tableUsers,
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    final db = await database;
    final result = await db.query(
      tableUsers,
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<User?> registerUser({
    required String username,
    required String name,
    required String email,
    required String password,
    String? avatar,
  }) async {
    final db = await database;
    final emailExists = await getUserByEmail(email);
    final usernameExists = await getUserByUsername(username);
    if (emailExists != null || usernameExists != null) return null;

    final id = 'u${DateTime.now().millisecondsSinceEpoch}';

    await insert(tableUsers, {
      'id': id,
      'username': username,
      'name': name,
      'email': email,
      'password': password,
      'avatar': avatar,
      'bio': null,
      'favoriteGenres': jsonEncode([]),
      'isPremium': 0,
    });

    return User.fromMap(
      await db
          .query(tableUsers, where: 'id = ?', whereArgs: [id])
          .then((v) => v.first),
    );
  }

  Future<User?> signInByUsername(String username, String password) async {
    final db = await database;
    final result = await db.query(
      tableUsers,
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  Future<bool> updateAvatar(String userId, String avatarPath) async {
    final db = await database;
    final rows = await db.update(
      tableUsers,
      {'avatar': avatarPath},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return rows > 0;
  }

  // --- Méthodes Historique (Islem) ---
  Future<void> addListenHistory(
    String userId,
    String contentId,
    int duration,
  ) async {
    final db = await database;
    await db.insert(tableHistory, {
      'userId': userId,
      'contentId': contentId,
      'listenedAt': DateTime.now().toIso8601String(),
      'duration': duration,
    });
  }

  Future<int> getTotalListeningTime(String userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(duration) as total FROM $tableHistory WHERE userId = ?',
      [userId],
    );
    return (result.first['total'] as int?) ?? 0;
  }

  Future<String?> getTopGenre(String userId) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT c.genre, SUM(h.duration) as total
      FROM $tableHistory h
      JOIN $tableContents c ON h.contentId = c.id
      WHERE h.userId = ?
      GROUP BY c.genre
      ORDER BY total DESC
      LIMIT 1
      ''',
      [userId],
    );
    return result.isNotEmpty ? result.first['genre'] as String? : null;
  }

  Future<List<Map<String, dynamic>>> getListeningHistory(String userId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT h.*, c.title, c.artist, c.coverUrl
      FROM $tableHistory h
      JOIN $tableContents c ON h.contentId = c.id
      WHERE h.userId = ?
      ORDER BY h.listenedAt DESC
      LIMIT 10
      ''',
      [userId],
    );
  }

  Future<List<Map<String, dynamic>>> getGenreStats(String userId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT c.genre, SUM(h.duration) as total
      FROM $tableHistory h
      JOIN $tableContents c ON h.contentId = c.id
      WHERE h.userId = ? AND c.genre IS NOT NULL
      GROUP BY c.genre
      ORDER BY total DESC
      ''',
      [userId],
    );
  }

  Future<List<Map<String, dynamic>>> getListeningHistoryWithUsername(
    String userId,
  ) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT
        h.id, h.contentId, h.listenedAt, h.duration,
        c.title, c.artist, c.coverUrl,
        u.username
      FROM $tableHistory h
      JOIN $tableContents c ON h.contentId = c.id
      JOIN $tableUsers u ON h.userId = u.id
      WHERE h.userId = ?
      ORDER BY h.listenedAt DESC
      LIMIT 20
      ''',
      [userId],
    );
  }

  // ###################################
  // Module 4: Avis (Ranim)
  // ###################################
  Future<List<Map<String, dynamic>>> getContentReviews(String contentId) async {
    final db = await database;
    return db.query(
      tableReviews,
      where: 'contentId = ? AND isApproved = ?',
      whereArgs: [contentId, 1],
    );
  }

  Future<double> getAverageRating(String contentId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT AVG(rating) as avg FROM $tableReviews WHERE contentId = ?',
      [contentId],
    );
    return result.first['avg'] as double? ?? 0.0;
  }


  // --- Réactions (émotions) basées sur reviews ---
  Future<int?> getUserReaction(String userId, String contentId) async {
    final db = await database;
    final rows = await db.query(
      tableReviews,
      columns: ['id', 'rating'],
      where: 'userId = ? AND contentId = ?',
      whereArgs: [userId, contentId],
      orderBy: 'date DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['rating'] as int?;
  }

  Future<Map<String, int>> getUserReactions(String userId) async {
    final db = await database;
    final rows = await db.query(
      tableReviews,
      columns: ['contentId', 'rating', 'date'],
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    final map = <String, int>{};
    for (final r in rows) {
      final cid = r['contentId'] as String?;
      final rating = r['rating'] as int?;
      if (cid != null && rating != null) {
        // garde la plus récente par contentId
        map.putIfAbsent(cid, () => rating);
      }
    }
    return map;
  }

  Future<void> setReaction(String userId, String contentId, int rating, {String? comment}) async {
    final db = await database;
    final rows = await db.query(
      tableReviews,
      columns: ['id'],
      where: 'userId = ? AND contentId = ?',
      whereArgs: [userId, contentId],
      limit: 1,
    );
    final now = DateTime.now().toIso8601String();
    if (rows.isNotEmpty) {
      final id = rows.first['id'] as String;
      await update(tableReviews, {
        'rating': rating,
        'comment': comment,
        'date': now,
        'isApproved': 1,
      }, id);
    } else {
      final id = 'r${DateTime.now().millisecondsSinceEpoch}';
      await insert(tableReviews, {
        'id': id,
        'contentId': contentId,
        'userId': userId,
        'rating': rating,
        'comment': comment,
        'date': now,
        'isApproved': 1,
      });
    }
  }

  // ###################################
  // Module 5: Événements (Rahme)
  // ###################################
  Future<List<Map<String, dynamic>>> getUpcomingEvents() async {
    final db = await database;
    final today = DateTime.now().toIso8601String().split('T')[0];
    return db.query(
      tableEvents,
      where: 'date >= ?',
      whereArgs: [today],
      orderBy: 'date ASC',
    );
  }

  Future<void> registerUserToEvent(String eventId, String userId) async {
    final db = await database;
    final event = await db.query(
      tableEvents,
      where: 'id = ?',
      whereArgs: [eventId],
    );
    if (event.isNotEmpty) {
      List<String> users = jsonDecode(event.first['registeredUsers'] as String);
      if (!users.contains(userId)) {
        users.add(userId);
        await update(tableEvents, {
          'registeredUsers': jsonEncode(users),
        }, eventId);
      }
    }
  }

  // --- Méthodes génériques ---
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await database;
    return db.query(table);
  }

  Future<int> update(String table, Map<String, dynamic> data, String id) async {
    final db = await database;
    return db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(String table, String id) async {
    final db = await database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}