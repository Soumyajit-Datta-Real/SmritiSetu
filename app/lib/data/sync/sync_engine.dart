import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';

import '../api/api_client.dart';
import '../local/local_database.dart';
import '../../domain/models/models.dart';

class SyncEngine {
  final ApiClient _api;
  final _uuid = const Uuid();

  SyncEngine(this._api);

  Future<SyncMetadata> getMetadata() async {
    final lastSync = await LocalDatabase.getMeta('last_sync_time');
    final revision = await LocalDatabase.getMeta('last_server_revision');
    final pending = await LocalDatabase.pendingCount();
    final connectivity = await Connectivity().checkConnectivity();
    final isOnline = !connectivity.contains(ConnectivityResult.none);

    return SyncMetadata(
      lastSyncTime: lastSync != null ? DateTime.tryParse(lastSync) : null,
      lastServerRevision: int.tryParse(revision ?? '0') ?? 0,
      pendingUploadCount: pending,
      status: isOnline ? SyncStatus.online : SyncStatus.offline,
    );
  }

  Future<bool> isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  Future<void> enqueue(
    String entityType,
    Map<String, dynamic> data, {
    int priority = 0,
  }) async {
    final db = await LocalDatabase.instance;
    await db.insert('sync_queue', {
      'id': data['id'] ?? _uuid.v4(),
      'entity_type': entityType,
      'payload': jsonEncode(data),
      'priority': priority,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<SyncMetadata?> synchronize() async {
    if (!await isOnline()) return null;

    final db = await LocalDatabase.instance;
    final revision =
        int.tryParse(
          await LocalDatabase.getMeta('last_server_revision') ?? '0',
        ) ??
        0;

    final queue = await db.query(
      'sync_queue',
      orderBy: 'priority DESC, created_at ASC',
    );
    final uploads = queue
        .map(
          (row) => {
            'id': row['id'],
            'entity_type': row['entity_type'],
            'data': jsonDecode(row['payload'] as String),
          },
        )
        .toList();

    try {
      final response = await _api.post('/sync/push', {
        'last_server_revision': revision,
        'uploads': uploads,
      });

      for (final id in (response['synced'] as List? ?? [])) {
        await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
      }

      await _applyDownloads(response['downloads'] as List? ?? []);

      final newRevision = response['server_revision'] as int? ?? revision;
      await LocalDatabase.setMeta(
        'last_server_revision',
        newRevision.toString(),
      );
      await LocalDatabase.setMeta(
        'last_sync_time',
        DateTime.now().toIso8601String(),
      );

      return await getMetadata();
    } catch (_) {
      return await getMetadata();
    }
  }

  Future<void> _applyDownloads(List downloads) async {
    final db = await LocalDatabase.instance;
    for (final change in downloads) {
      final type = change['entity_type'] as String?;
      final payload = change['payload'] as Map<String, dynamic>?;
      if (payload == null) continue;

      switch (type) {
        case 'medication':
          await db.insert('medications', {
            'id': payload['id'],
            'patient_id': payload['patient_id'],
            'name': payload['name'] ?? '',
            'dosage': payload['dosage'] ?? '',
            'time_of_day': payload['time_of_day'] ?? '08:00',
            'frequency': payload['frequency'] ?? 'daily',
            'start_date':
                payload['start_date'] ?? DateTime.now().toIso8601String(),
            'end_date': payload['end_date'],
            'is_active': 1,
          });
          break;
        case 'game_assignment':
          await db.insert('game_assignments', {
            'id': payload['id'],
            'patient_id': payload['patient_id'],
            'game_id': payload['game_id'],
            'name_key': payload['name_key'] ?? payload['game_id'],
            'category': payload['category'] ?? 'memory',
            'difficulty': payload['difficulty'] ?? 1,
            'is_active': 1,
          });
          break;
        case 'message':
          await db.insert('messages', {
            'id': payload['id'],
            'patient_id': payload['patient_id'],
            'sender_role': payload['sender_role'] ?? 'doctor',
            'sender_id': payload['sender_id'] ?? '',
            'content': payload['content'],
            'message_type': payload['message_type'] ?? 'message',
            'is_read': 0,
            'created_at':
                payload['created_at'] ?? DateTime.now().toIso8601String(),
            'sync_status': 'synced',
          });
          break;
      }
    }
  }

  Future<void> saveGameResult(GameResult result) async {
    final db = await LocalDatabase.instance;
    await db.insert('game_results', result.toLocalMap());
    await enqueue('game_result', result.toJson());
    if (await isOnline()) await synchronize();
  }

  Future<void> logMedication({
    required String medicationId,
    required String patientId,
    required String status,
    required String scheduledTime,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toIso8601String();
    final db = await LocalDatabase.instance;
    await db.insert('medication_logs', {
      'id': id,
      'medication_id': medicationId,
      'patient_id': patientId,
      'status': status,
      'scheduled_time': scheduledTime,
      'logged_at': now,
      'sync_status': 'pending',
    });
    await enqueue('medication_log', {
      'id': id,
      'medication_id': medicationId,
      'status': status,
      'scheduled_time': scheduledTime,
      'logged_at': now,
    });
    if (await isOnline()) await synchronize();
  }

  Future<void> triggerEmergency(String patientId, {String? notes}) async {
    final id = _uuid.v4();
    final now = DateTime.now().toIso8601String();
    final db = await LocalDatabase.instance;
    await db.insert('emergency_events', {
      'id': id,
      'patient_id': patientId,
      'triggered_at': now,
      'status': 'pending',
      'notes': notes,
      'sync_status': 'pending',
    });
    await enqueue('emergency', {
      'id': id,
      'triggered_at': now,
      'notes': notes,
    }, priority: 10);
    if (await isOnline()) await synchronize();
  }
}
