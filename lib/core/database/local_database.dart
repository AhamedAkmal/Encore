import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static Database? _database;
  static const String _dbName = 'encore_local.db';
  static const int _schemaVersion = 3;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _schemaVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profile (
        id TEXT PRIMARY KEY,
        email TEXT NOT NULL UNIQUE,
        display_name TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Categories
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        icon_name TEXT,
        color_code TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (user_id) REFERENCES user_profile(id)
      )
    ''');
    await db.execute('CREATE INDEX idx_categories_user_id ON categories(user_id)');
    await db.execute('CREATE UNIQUE INDEX idx_categories_user_name ON categories(user_id, name) WHERE deleted_at IS NULL');

    await db.execute('''
      CREATE TABLE experiences (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        category_id TEXT,
        title TEXT NOT NULL,
        description TEXT,
        status TEXT NOT NULL DEFAULT 'planned',
        planned_date TEXT,
        is_favourite INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (user_id) REFERENCES user_profile(id),
        FOREIGN KEY (category_id) REFERENCES categories(id)
      )
    ''');
    await db.execute('CREATE INDEX idx_experiences_user_id ON experiences(user_id)');
    await db.execute('CREATE INDEX idx_experiences_category_id ON experiences(category_id)');
    await db.execute('CREATE INDEX idx_experiences_status ON experiences(status)');

    await db.execute('''
      CREATE TABLE session_logs (
        id TEXT PRIMARY KEY,
        experience_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        session_date TEXT NOT NULL,
        duration_minutes INTEGER,
        mood_rating INTEGER CHECK(mood_rating BETWEEN 1 AND 5),
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (experience_id) REFERENCES experiences(id),
        FOREIGN KEY (user_id) REFERENCES user_profile(id)
      )
    ''');
    await db.execute('CREATE INDEX idx_session_logs_experience_id ON session_logs(experience_id)');
    await db.execute('CREATE INDEX idx_session_logs_user_id ON session_logs(user_id)');
    await db.execute('CREATE INDEX idx_session_logs_date ON session_logs(session_date)');

    await db.execute('''
      CREATE TABLE reviews (
        id TEXT PRIMARY KEY,
        experience_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        rating INTEGER NOT NULL CHECK(rating BETWEEN 1 AND 5),
        comment TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (experience_id) REFERENCES experiences(id),
        FOREIGN KEY (user_id) REFERENCES user_profile(id)
      )
    ''');
    await db.execute('CREATE UNIQUE INDEX idx_reviews_user_experience ON reviews(user_id, experience_id) WHERE deleted_at IS NULL');

    // Sync queue with next_attempt_at for backoff scheduling
    await db.execute('''
      CREATE TABLE sync_queue (
        id TEXT PRIMARY KEY,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        operation TEXT NOT NULL,
        payload TEXT,
        status TEXT NOT NULL DEFAULT 'pending',
        attempts INTEGER NOT NULL DEFAULT 0,
        last_error TEXT,
        next_attempt_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_sync_queue_status ON sync_queue(status)');
    await db.execute("CREATE UNIQUE INDEX idx_sync_queue_entity ON sync_queue(entity_type, entity_id, operation) WHERE status IN ('pending', 'syncing')");

    await db.execute('''
      CREATE TABLE sync_metadata (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Conflict log (Module 10): records server-wins resolutions
    await db.execute('''
      CREATE TABLE conflict_log (
        id TEXT PRIMARY KEY,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        local_payload TEXT,
        server_payload TEXT,
        resolution TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE categories ADD COLUMN description TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE sync_queue ADD COLUMN next_attempt_at TEXT');
      await db.execute('''
        CREATE TABLE conflict_log (
          id TEXT PRIMARY KEY,
          entity_type TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          local_payload TEXT,
          server_payload TEXT,
          resolution TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
  }
}