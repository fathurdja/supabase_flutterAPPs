import 'dart:io';
import 'package:fintrackapp/data/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProvider with ChangeNotifier {
  final supabase = Supabase.instance.client;

  AppUser? _userProfile;
  AppUser? get userProfile => _userProfile;

  void setUser(AppUser profile) {
    _userProfile = profile;
    notifyListeners();
  }

  /// Update profile (name/email/avatarUrl) ke Supabase & local
  Future<void> updateProfile({
    String? name,
    String? email,
    String? avatarUrl,
  }) async {
    final authUser = supabase.auth.currentUser;
    if (authUser == null || _userProfile == null) return;

    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (email != null) updates['email'] = email;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      await supabase.from('users').update(updates).eq('id_user', authUser.id);

      _userProfile = _userProfile!.copyWith(
        name: name ?? _userProfile!.name,
        email: email ?? _userProfile!.email,
        avatarUrl: avatarUrl ?? _userProfile!.avatarUrl,
      );

      await _saveUserProfile();
      notifyListeners();
    } catch (e) {
      debugPrint("Error updateProfile: $e");
    }
  }

  Future<void> updateAvatar(String filePath) async {
    try {
      final imageExtension = filePath.split('.').last.toLowerCase();
      final imageBytes = await File(filePath).readAsBytes();
      final userId = supabase.auth.currentUser!.id;
      final imagePath = '$userId/profile.$imageExtension';
      debugPrint("$userId");
      // Upload ke Supabase Storage
      await supabase.storage
          .from('avatars')
          .uploadBinary(
            imagePath,
            imageBytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: 'image/$imageExtension',
            ),
          );

      // Ambil URL publik
      String imageUrl = supabase.storage
          .from('avatars')
          .getPublicUrl(imagePath);

      // Biar cache lama nggak dipakai
      imageUrl =
          Uri.parse(imageUrl)
              .replace(
                queryParameters: {
                  't': DateTime.now().millisecondsSinceEpoch.toString(),
                },
              )
              .toString();

      // Update ke database (misalnya table `profiles`)
      await supabase
          .from('users')
          .update({'avatar_url': imageUrl})
          .eq('id_user', supabase.auth.currentUser!.id);

      // Update local state
      _userProfile = userProfile?.copyWith(avatarUrl: imageUrl);
      notifyListeners();
    } catch (e) {
      debugPrint("Error update avatar: $e");
      rethrow;
    }
  }

  /// Hapus avatar (set null)
  Future<void> removeAvatar() async {
    final authUser = supabase.auth.currentUser;
    if (authUser == null || _userProfile == null) return;

    try {
      await supabase
          .from('users')
          .update({'avatar_url': null})
          .eq('id_user', authUser.id);

      _userProfile = _userProfile!.copyWith(avatarUrl: null);
      await _saveUserProfile();
      notifyListeners();
    } catch (e) {
      debugPrint("Error removeAvatar: $e");
    }
  }

  /// Load profil user dari Supabase
  Future<void> loadUserProfile() async {
    final authUser = supabase.auth.currentUser;
    if (authUser == null) {
      await loadCachedUserProfile();
      return;
    }

    try {
      final data =
          await supabase
              .from('users')
              .select('id, id_user, name, email, avatar_url, created_at')
              .eq('id_user', authUser.id)
              .maybeSingle();

      if (data != null) {
        _userProfile = AppUser(
          idUser: data['id_user'] as String,
          idDb: data['id'] as int,
          name: data['name'] ?? 'User',
          email: data['email'] ?? authUser.email ?? 'user@example.com',
          avatarUrl: data['avatar_url'],
          createdAt:
              DateTime.tryParse(data['created_at'] ?? '') ?? DateTime.now(),
        );

        await _saveUserProfile();
        notifyListeners();
        debugPrint('✅ Loaded user profile from Supabase');
      } else {
        await loadCachedUserProfile();
      }
    } catch (e) {
      debugPrint("⚠️ Offline or error loadUserProfile: $e");
      await loadCachedUserProfile(); // fallback offline
    }
  }

  /// Simpan cache ke SharedPreferences
  Future<void> _saveUserProfile() async {
    if (_userProfile != null) {
      final prefs = await SharedPreferences.getInstance();
       await prefs.setInt('user_id_db', _userProfile!.idDb);
      await prefs.setString('user_name', _userProfile!.name);
      await prefs.setString('user_email', _userProfile!.email);
      if (_userProfile!.avatarUrl != null) {
        await prefs.setString('user_avatar_url', _userProfile!.avatarUrl!);
      } else {
        await prefs.remove('user_avatar_url');
      }
    }
  }

  Future<void> loadCachedUserProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final name = prefs.getString('user_name');
    final email = prefs.getString('user_email');
    final avatarUrl = prefs.getString('user_avatar_url');

    if (name != null && email != null) {
      _userProfile = AppUser(
        idUser: '', // offline, tidak diketahui
        idDb: -1, // dummy id
        name: name,
        email: email,
        avatarUrl: avatarUrl,
        createdAt: DateTime.now(),
      );
      notifyListeners();
      debugPrint('✅ Loaded user profile from cache');
    } else {
      debugPrint('⚠️ No cached user profile found');
    }
  }
}
