enum UserRole { doctor, patient }

enum SyncStatus { online, offline, syncing, synchronized }

enum ScheduleItemStatus { upcoming, inProgress, completed, missed }

class Session {
  final UserRole role;
  final String token;
  final String userId;
  final String name;
  final String? email;
  final String? doctorPhone;
  final String language;

  const Session({
    required this.role,
    required this.token,
    required this.userId,
    required this.name,
    this.email,
    this.doctorPhone,
    this.language = 'en',
  });

  factory Session.fromJson(Map<String, dynamic> json, UserRole role) {
    final user = json['doctor'] ?? json['patient'] ?? json['user'] ?? json;
    return Session(
      role: role,
      token: json['token'] as String,
      userId: user['id'] as String,
      name: user['name'] as String,
      email: user['email'] as String?,
      doctorPhone: user['doctor_phone'] as String? ?? user['phone'] as String?,
      language: user['language'] as String? ?? 'en',
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role.name,
        'token': token,
        'userId': userId,
        'name': name,
        'email': email,
        'doctorPhone': doctorPhone,
        'language': language,
      };
}

class GameResult {
  final String id;
  final String patientId;
  final String gameId;
  final String? assignmentId;
  final DateTime timestamp;
  final int durationMs;
  final double score;
  final double? accuracy;
  final int errors;
  final int attempts;
  final int difficulty;
  final String completionStatus;
  final String gameVersion;
  final String syncStatus;

  GameResult({
    required this.id,
    required this.patientId,
    required this.gameId,
    this.assignmentId,
    required this.timestamp,
    required this.durationMs,
    required this.score,
    this.accuracy,
    this.errors = 0,
    this.attempts = 1,
    this.difficulty = 1,
    required this.completionStatus,
    this.gameVersion = '1.0.0',
    this.syncStatus = 'pending',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'game_id': gameId,
        'assignment_id': assignmentId,
        'timestamp': timestamp.toIso8601String(),
        'duration_ms': durationMs,
        'score': score,
        'accuracy': accuracy,
        'errors': errors,
        'attempts': attempts,
        'difficulty': difficulty,
        'completion_status': completionStatus,
        'game_version': gameVersion,
      };

  Map<String, dynamic> toLocalMap() => {
        'id': id,
        'patient_id': patientId,
        'game_id': gameId,
        'assignment_id': assignmentId,
        'timestamp': timestamp.toIso8601String(),
        'duration_ms': durationMs,
        'score': score,
        'accuracy': accuracy,
        'errors': errors,
        'attempts': attempts,
        'difficulty': difficulty,
        'completion_status': completionStatus,
        'game_version': gameVersion,
        'sync_status': syncStatus,
      };

  factory GameResult.fromLocalMap(Map<String, dynamic> m) => GameResult(
        id: m['id'] as String,
        patientId: m['patient_id'] as String,
        gameId: m['game_id'] as String,
        assignmentId: m['assignment_id'] as String?,
        timestamp: DateTime.parse(m['timestamp'] as String),
        durationMs: m['duration_ms'] as int,
        score: (m['score'] as num).toDouble(),
        accuracy: m['accuracy'] != null ? (m['accuracy'] as num).toDouble() : null,
        errors: m['errors'] as int? ?? 0,
        attempts: m['attempts'] as int? ?? 1,
        difficulty: m['difficulty'] as int? ?? 1,
        completionStatus: m['completion_status'] as String,
        gameVersion: m['game_version'] as String? ?? '1.0.0',
        syncStatus: m['sync_status'] as String? ?? 'pending',
      );
}

class ScheduleItem {
  final String id;
  final String title;
  final String type;
  final ScheduleItemStatus status;
  final DateTime? scheduledTime;
  final String? gameId;
  final String? medicationId;

  const ScheduleItem({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    this.scheduledTime,
    this.gameId,
    this.medicationId,
  });
}

class SyncMetadata {
  final DateTime? lastSyncTime;
  final int lastServerRevision;
  final int pendingUploadCount;
  final SyncStatus status;

  const SyncMetadata({
    this.lastSyncTime,
    this.lastServerRevision = 0,
    this.pendingUploadCount = 0,
    this.status = SyncStatus.offline,
  });
}
