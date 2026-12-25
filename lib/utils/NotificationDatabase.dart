import 'package:mpm/model/notification/NotificationDataModel.dart';
import 'package:mpm/utils/Session.dart';
import 'package:mpm/utils/notification_visibility.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class NotificationDatabase {
  static final NotificationDatabase instance = NotificationDatabase._init();
  static Database? _database;
  NotificationDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notifications.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);
      return await openDatabase(
        path,
        version: 5,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      print('Database init error: $e');
      rethrow;
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        body TEXT,
        image TEXT,
        timestamp TEXT,
        isRead INTEGER,
        type TEXT,
        actionUrl TEXT,
        serverId TEXT,
        eventOfferId TEXT,
        relatedEndDate TEXT,
        memberId TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_notifications_member ON notifications(memberId)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_notifications_member_server ON notifications(memberId, serverId)',
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE notifications ADD COLUMN type TEXT');
      await db.execute('ALTER TABLE notifications ADD COLUMN actionUrl TEXT');
      await db.execute('ALTER TABLE notifications ADD COLUMN serverId TEXT');
    }
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE notifications ADD COLUMN eventOfferId TEXT');
      } catch (e) {
        print('Note: eventOfferId column may already exist: $e');
      }
    }
    if (oldVersion < 4) {
      try {
        await db.execute('ALTER TABLE notifications ADD COLUMN relatedEndDate TEXT');
      } catch (e) {
        print('Note: relatedEndDate column may already exist: $e');
      }
    }
    if (oldVersion < 5) {
      try {
        await db.execute('ALTER TABLE notifications ADD COLUMN memberId TEXT');
      } catch (e) {
        print('Note: memberId column may already exist: $e');
      }
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_notifications_member ON notifications(memberId)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_notifications_member_server ON notifications(memberId, serverId)',
      );
    }
  }

  Future<String?> currentMemberId() async {
    final session = await SessionManager.getSession();
    final memberId = session?.memberId?.trim();
    if (memberId == null || memberId.isEmpty) {
      return null;
    }
    return memberId;
  }

  Future<void> assignLegacyRowsToMember(String memberId) async {
    if (memberId.trim().isEmpty) {
      return;
    }
    final db = await database;
    await db.update(
      'notifications',
      {'memberId': memberId},
      where: "memberId IS NULL OR memberId = ''",
    );
  }

  Future<void> deleteUnscopedNotifications() async {
    final db = await database;
    await db.delete(
      'notifications',
      where: "memberId IS NULL OR memberId = ''",
    );
  }

  Future<int> insertNotification(NotificationDataModel notification) async {
    final memberId = (notification.memberId ?? await currentMemberId())?.trim();
    if (memberId == null || memberId.isEmpty) {
      print('Skip insert: no logged-in member for notification');
      return 0;
    }

    final db = await instance.database;
    return await db.insert(
      'notifications',
      notification.copyWith(memberId: memberId).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateNotification(NotificationDataModel notification) async {
    if (notification.id == null) {
      return;
    }
    final db = await database;
    await db.update(
      'notifications',
      notification.toMap(),
      where: 'id = ?',
      whereArgs: [notification.id],
    );
  }

  Future<NotificationDataModel?> getNotificationById(int id) async {
    final db = await database;
    final memberId = await currentMemberId();
    final result = await db.query(
      'notifications',
      where: memberId == null ? 'id = ?' : 'id = ? AND memberId = ?',
      whereArgs: memberId == null ? [id] : [id, memberId],
      limit: 1,
    );
    if (result.isEmpty) {
      return null;
    }
    return NotificationDataModel.fromMap(result.first);
  }

  Future<NotificationDataModel?> getNotificationByServerId(String serverId) async {
    if (serverId.trim().isEmpty) {
      return null;
    }
    final memberId = await currentMemberId();
    if (memberId == null) {
      return null;
    }
    final db = await instance.database;
    final result = await db.query(
      'notifications',
      where: 'serverId = ? AND memberId = ?',
      whereArgs: [serverId, memberId],
      limit: 1,
    );
    if (result.isEmpty) {
      return null;
    }
    return NotificationDataModel.fromMap(result.first);
  }

  Future<NotificationDataModel?> findUnsyncedMatch({
    required String title,
    required String body,
  }) async {
    final memberId = await currentMemberId();
    if (memberId == null) {
      return null;
    }
    final db = await database;
    final result = await db.query(
      'notifications',
      where:
          "memberId = ? AND (serverId IS NULL OR serverId = '') AND title = ? AND body = ?",
      whereArgs: [memberId, title, body],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (result.isEmpty) {
      return null;
    }
    return NotificationDataModel.fromMap(result.first);
  }

  Future<List<NotificationDataModel>> getAllNotifications() async {
    try {
      final memberId = await currentMemberId();
      if (memberId == null) {
        return [];
      }
      final db = await instance.database;
      final result = await db.query(
        'notifications',
        where: 'memberId = ?',
        whereArgs: [memberId],
        orderBy: 'timestamp DESC, id DESC',
      );
      return result.map((json) => NotificationDataModel.fromMap(json)).toList();
    } catch (e) {
      print('Get notifications error: $e');
      return [];
    }
  }

  Future<void> deleteAllNotifications() async {
    final memberId = await currentMemberId();
    final db = await instance.database;
    if (memberId == null) {
      return;
    }
    final result = await db.delete(
      'notifications',
      where: 'memberId = ?',
      whereArgs: [memberId],
    );
    print('🗑️ Deleted $result notifications from database for member $memberId');
  }

  Future<void> deleteNotificationById(int id) async {
    final db = await database;
    final memberId = await currentMemberId();
    if (memberId == null) {
      await db.delete('notifications', where: 'id = ?', whereArgs: [id]);
      return;
    }
    await db.delete(
      'notifications',
      where: 'id = ? AND memberId = ?',
      whereArgs: [id, memberId],
    );
  }

  Future<void> markAllNotificationsAsRead() async {
    final memberId = await currentMemberId();
    if (memberId == null) {
      return;
    }
    final db = await database;
    await db.update(
      'notifications',
      {'isRead': 1},
      where: 'isRead = 0 AND memberId = ?',
      whereArgs: [memberId],
    );
  }

  bool _countsAsUnread(NotificationDataModel notification) {
    if (notification.isRead) {
      return false;
    }
    return !NotificationVisibility.isPastEventOrTrip(
      type: notification.type,
      relatedEndDate: notification.relatedEndDate,
    );
  }

  Future<int> getUnreadNotificationCount() async {
    try {
      final notifications = await getAllNotifications();
      return notifications.where(_countsAsUnread).length;
    } catch (e) {
      print('Get unread count error: $e');
      return 0;
    }
  }

  Future<int> getUnreadNotificationCountByType(String type) async {
    try {
      final notifications = await getAllNotifications();
      final normalizedType = NotificationVisibility.normalizeType(type);
      final count = notifications.where((notification) {
        if (!_countsAsUnread(notification)) {
          return false;
        }
        final itemType = NotificationVisibility.normalizeType(notification.type);
        if (normalizedType == 'default') {
          return itemType == 'default';
        }
        return itemType == normalizedType;
      }).length;
      print('📊 Unread count for type "$type": $count');
      return count;
    } catch (e) {
      print('Get unread count by type error: $e');
      return 0;
    }
  }

  Future<int> markNotificationsAsReadByType(String type) async {
    try {
      final memberId = await currentMemberId();
      if (memberId == null) {
        return 0;
      }
      final notifications = await getAllNotifications();
      final normalizedType = NotificationVisibility.normalizeType(type);
      var count = 0;
      for (final notification in notifications) {
        if (notification.id == null || notification.isRead) {
          continue;
        }
        if (NotificationVisibility.normalizeType(notification.type) !=
            normalizedType) {
          continue;
        }
        await markNotificationAsRead(notification.id!);
        count++;
      }
      print('✅ Marked $count $type notifications as read');
      return count;
    } catch (e) {
      print('❌ Error marking notifications as read by type: $e');
      return 0;
    }
  }

  Future<void> markNotificationAsRead(int id) async {
    final db = await database;
    final memberId = await currentMemberId();
    if (memberId == null) {
      await db.update(
        'notifications',
        {'isRead': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      return;
    }
    await db.update(
      'notifications',
      {'isRead': 1},
      where: 'id = ? AND memberId = ?',
      whereArgs: [id, memberId],
    );
  }

  Future<bool> hasUnreadNotificationsByEventOfferId(String eventOfferId) async {
    try {
      final notifications = await getAllNotifications();
      return notifications.any((notification) {
        if (notification.eventOfferId != eventOfferId) {
          return false;
        }
        return _countsAsUnread(notification);
      });
    } catch (e) {
      print('Error checking unread notifications by eventOfferId: $e');
      return false;
    }
  }

  Future<int> markPastEventOrTripNotificationsAsRead() async {
    try {
      final notifications = await getAllNotifications();
      var updated = 0;
      for (final notification in notifications) {
        if (notification.id == null || notification.isRead) {
          continue;
        }
        if (!NotificationVisibility.isPastEventOrTrip(
          type: notification.type,
          relatedEndDate: notification.relatedEndDate,
        )) {
          continue;
        }
        await markNotificationAsRead(notification.id!);
        updated++;
      }
      print('✅ Marked $updated past event/trip notifications as read');
      return updated;
    } catch (e) {
      print('❌ Error marking past event/trip notifications as read: $e');
      return 0;
    }
  }

  Future<int> markNotificationsAsReadByEventOfferId(String eventOfferId) async {
    try {
      final memberId = await currentMemberId();
      if (memberId == null) {
        return 0;
      }
      final db = await database;
      final count = await db.update(
        'notifications',
        {'isRead': 1},
        where: 'isRead = 0 AND eventOfferId = ? AND memberId = ?',
        whereArgs: [eventOfferId, memberId],
      );
      print('✅ Marked $count notifications as read for eventOfferId: $eventOfferId');
      return count;
    } catch (e) {
      print('❌ Error marking notifications as read by eventOfferId: $e');
      return 0;
    }
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }

  Future<void> resetDatabase() async {
    try {
      final db = await instance.database;
      await db.close();
      _database = null;
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'notifications.db');
      await deleteDatabase(path);
      await database;
      print('Database reset successfully');
    } catch (e) {
      print('Error resetting database: $e');
    }
  }
}
