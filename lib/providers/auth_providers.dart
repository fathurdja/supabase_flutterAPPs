import 'package:fintrackapp/utils/network_checker.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthProvider with ChangeNotifier {
  final supabase = Supabase.instance.client;

  Session? _session;
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  int? _localUserId; // 🔹 id dari tabel users (bigint)

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get localUserId => _localUserId; // expose ke TransactionProvider

  AuthProvider() {
    _session = supabase.auth.currentSession;
    _user = _session?.user;

    supabase.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      _session = session;
      _user = session?.user;

      if (_user != null) {
        await _loadLocalUserId();
        await _saveFcmToken();
      }

      notifyListeners();
    });
  }

  Future<void> _loadLocalUserId() async {
  if (_user == null) return;

  final prefs = await SharedPreferences.getInstance();

  // 🔸 1. Cek koneksi dulu
  final online = await isOnline();
  if (!online) {
    // 🔹 kalau offline, ambil cached ID aja
    _localUserId = prefs.getInt('local_user_id');
    debugPrint('📴 Offline mode → pakai cached userId: $_localUserId');
    return;
  }

  try {
    final data = await supabase
        .from('users')
        .select('id, name')
        .eq('id_user', _user!.id)
        .maybeSingle();

    if (data != null) {
      _localUserId = data['id'] as int;
      _user = _user!..userMetadata!.addAll({'name': data['name']});

      // 🔹 simpan cache supaya nanti offline tetap bisa dipakai
      await prefs.setInt('local_user_id', _localUserId!);
      debugPrint('☁️ Online → userId disimpan ke cache: $_localUserId');
    }
  } catch (e) {
    debugPrint('⚠️ Gagal ambil user ID dari Supabase: $e');
    // fallback ke cache
    _localUserId = prefs.getInt('local_user_id');
  }
}

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );

      _user = response.user;
      _session = response.session;

      if (_user != null) {
        final inserted =
            await supabase
                .from('users')
                .insert({
                  'id_user': _user!.id,
                  'email': email,
                  'name': name,
                  'avatar_url':
                      null, // 👈 default kosong (atau bisa URL gambar default)
                })
                .select('id')
                .single();

        _localUserId = inserted['id'];
        await _saveFcmToken();
      }

      _setLoading(false);
      notifyListeners();
      return _user != null;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      _user = response.user;
      _session = response.session;

      if (_user != null) {
        await _loadLocalUserId(); // ambil bigint id
      }

      _setLoading(false);
      notifyListeners();
      return _user != null;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> tryAutoLogin() async {
    final session = supabase.auth.currentSession;
    if (session != null) {
      _user = session.user;
      _session = session;
      await _loadLocalUserId(); // ✅ ambil bigint id saat auto login
      notifyListeners();
    }
  }

  Future<void> _saveFcmToken() async {
    try {
      // 🔑 minta izin dulu
      NotificationSettings settings = await FirebaseMessaging.instance
          .requestPermission(alert: true, badge: true, sound: true);

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint("❌ Notifikasi ditolak user");
        return;
      }

      if (settings.authorizationStatus == AuthorizationStatus.notDetermined) {
        debugPrint("⚠️ User belum memilih izin notifikasi");
        return;
      }

      // ✅ kalau diizinkan → ambil token
      String? token = await FirebaseMessaging.instance.getToken();

      if (_user != null && token != null) {
        await supabase
            .from('users')
            .update({'fcm_token': token})
            .eq('id_user', _user!.id);
        debugPrint("✅ FCM token berhasil disimpan: $token");
      }

      // 🔄 handle refresh token otomatis
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        if (_user != null) {
          await supabase
              .from('users')
              .update({'fcm_token': newToken})
              .eq('id_user', _user!.id);
          debugPrint("🔄 FCM token diperbarui: $newToken");
        }
      });
    } catch (e) {
      debugPrint("Error saving FCM token: $e");
    }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    _user = null;
    _session = null;
    _localUserId = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
