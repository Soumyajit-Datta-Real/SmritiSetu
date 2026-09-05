import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/api/api_client.dart';
import '../../data/sync/sync_engine.dart';
import '../../domain/models/models.dart';

final apiClientProvider = Provider((ref) => ApiClient());
final syncEngineProvider = Provider(
  (ref) => SyncEngine(ref.read(apiClientProvider)),
);

final sessionProvider = StateNotifierProvider<SessionNotifier, Session?>((ref) {
  return SessionNotifier(ref);
});

class SessionNotifier extends StateNotifier<Session?> {
  final Ref _ref;
  static const _storage = FlutterSecureStorage();
  static const _sessionKey = 'smriti_session';

  SessionNotifier(this._ref) : super(null) {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final json = await _storage.read(key: _sessionKey);
    if (json == null) return;
    try {
      final data = jsonDecode(json) as Map<String, dynamic>;
      final session = Session(
        role: data['role'] == 'doctor' ? UserRole.doctor : UserRole.patient,
        token: data['token'] as String,
        userId: data['userId'] as String,
        name: data['name'] as String,
        email: data['email'] as String?,
        doctorPhone: data['doctorPhone'] as String?,
        language: data['language'] as String? ?? 'en',
      );
      state = session;
      _ref.read(apiClientProvider).setToken(session.token);
    } catch (_) {}
  }

  Future<void> setSession(Session session) async {
    state = session;
    _ref.read(apiClientProvider).setToken(session.token);
    await _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));
  }

  Future<void> logout() async {
    state = null;
    _ref.read(apiClientProvider).setToken(null);
    await _storage.delete(key: _sessionKey);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  return SettingsNotifier();
});

class AppSettings {
  final String locale;
  final double textScale;
  final bool highReadability;
  final bool reducedAnimation;
  final bool soundEnabled;
  final bool medicineReminders;
  final bool gameReminders;
  final bool messageNotifications;
  final bool emergencyNotifications;

  const AppSettings({
    this.locale = 'en',
    this.textScale = 1.0,
    this.highReadability = false,
    this.reducedAnimation = false,
    this.soundEnabled = true,
    this.medicineReminders = true,
    this.gameReminders = true,
    this.messageNotifications = true,
    this.emergencyNotifications = true,
  });

  AppSettings copyWith({
    String? locale,
    double? textScale,
    bool? highReadability,
    bool? reducedAnimation,
    bool? soundEnabled,
    bool? medicineReminders,
    bool? gameReminders,
    bool? messageNotifications,
    bool? emergencyNotifications,
  }) => AppSettings(
    locale: locale ?? this.locale,
    textScale: textScale ?? this.textScale,
    highReadability: highReadability ?? this.highReadability,
    reducedAnimation: reducedAnimation ?? this.reducedAnimation,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    medicineReminders: medicineReminders ?? this.medicineReminders,
    gameReminders: gameReminders ?? this.gameReminders,
    messageNotifications: messageNotifications ?? this.messageNotifications,
    emergencyNotifications:
        emergencyNotifications ?? this.emergencyNotifications,
  );
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppSettings(
      locale: prefs.getString('locale') ?? 'en',
      textScale: prefs.getDouble('textScale') ?? 1.0,
      highReadability: prefs.getBool('highReadability') ?? false,
      reducedAnimation: prefs.getBool('reducedAnimation') ?? false,
      soundEnabled: prefs.getBool('soundEnabled') ?? true,
      medicineReminders: prefs.getBool('medicineReminders') ?? true,
      gameReminders: prefs.getBool('gameReminders') ?? true,
      messageNotifications: prefs.getBool('messageNotifications') ?? true,
      emergencyNotifications: prefs.getBool('emergencyNotifications') ?? true,
    );
  }

  Future<void> update(AppSettings settings) async {
    state = settings;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', settings.locale);
    await prefs.setDouble('textScale', settings.textScale);
    await prefs.setBool('highReadability', settings.highReadability);
    await prefs.setBool('reducedAnimation', settings.reducedAnimation);
    await prefs.setBool('soundEnabled', settings.soundEnabled);
    await prefs.setBool('medicineReminders', settings.medicineReminders);
    await prefs.setBool('gameReminders', settings.gameReminders);
    await prefs.setBool('messageNotifications', settings.messageNotifications);
    await prefs.setBool(
      'emergencyNotifications',
      settings.emergencyNotifications,
    );
  }
}

final syncMetadataProvider = FutureProvider<SyncMetadata>((ref) async {
  return ref.read(syncEngineProvider).getMetadata();
});

class AuthRepository {
  final ApiClient _api;

  AuthRepository(this._api);

  Future<Session> loginDoctor({
    String? email,
    String? phone,
    required String password,
  }) async {
    final payload = <String, dynamic>{'password': password};
    if (email != null) payload['email'] = email;
    if (phone != null) payload['phone'] = phone;

    final data = await _api.post('/auth/login', payload);
    return Session.fromJson(data, UserRole.doctor);
  }

  Future<Session> registerDoctor({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    final payload = <String, dynamic>{
      'email': email,
      'password': password,
      'name': name,
      'phone': ?phone,
    };

    final data = await _api.post('/auth/register', payload);
    return Session.fromJson(data, UserRole.doctor);
  }

  Future<Session> pairPatient({
    required String pairingCode,
    required String deviceId,
  }) async {
    final data = await _api.post('/auth/pair', {
      'pairing_code': pairingCode,
      'device_id': deviceId,
    });
    return Session.fromJson(data, UserRole.patient);
  }
}

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.read(apiClientProvider)),
);
