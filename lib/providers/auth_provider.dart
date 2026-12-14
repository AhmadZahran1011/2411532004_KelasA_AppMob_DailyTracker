import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// Exception yang dilempar oleh [AuthProvider] dengan pesan
/// yang siap ditampilkan ke pengguna.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Provider autentikasi.
///
/// SEMENTARA: implementasi ini memakai SharedPreferences agar aplikasi
/// sudah bisa dijalankan sebelum Firebase dikonfigurasi. Setiap method
/// diberi komentar `TODO(firebase)` berisi kode pengganti dari
/// `firebase_auth`. Halaman Login/Register/Profil cukup memanggil
/// method di sini, jadi halaman tidak perlu diubah saat migrasi.
///
/// Catatan: password disimpan apa adanya di perangkat — ini hanya
/// placeholder dan HARUS diganti Firebase sebelum aplikasi dirilis.
class AuthProvider extends ChangeNotifier {
  static const String _usersKey = 'auth_users';
  static const String _sessionKey = 'auth_session_email';

  AppUser? _user;
  bool _isInitializing = true;
  bool _isLoading = false;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;

  // =========================
  // INIT (cek sesi login)
  // =========================

  Future<void> init() async {
    // TODO(firebase):
    // FirebaseAuth.instance.authStateChanges().listen((firebaseUser) {
    //   _user = firebaseUser == null
    //       ? null
    //       : AppUser(
    //           name: firebaseUser.displayName ?? '',
    //           email: firebaseUser.email ?? '',
    //         );
    //   _isInitializing = false;
    //   notifyListeners();
    // });
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_sessionKey);

      if (email != null) {
        final account = _readUsers(prefs)[email];

        if (account != null) {
          _user = AppUser(
            name: account['name'] as String? ?? '',
            email: email,
          );
        }
      }
    } catch (_) {
      _user = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  // =========================
  // LOGIN
  // =========================

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    await _runLoading(() async {
      // TODO(firebase):
      // try {
      //   final credential = await FirebaseAuth.instance
      //       .signInWithEmailAndPassword(
      //     email: normalizedEmail,
      //     password: password,
      //   );
      //   _user = AppUser(
      //     name: credential.user?.displayName ?? '',
      //     email: credential.user?.email ?? normalizedEmail,
      //   );
      // } on FirebaseAuthException catch (e) {
      //   throw AuthException(_firebaseMessage(e.code));
      // }
      final prefs = await SharedPreferences.getInstance();
      final account = _readUsers(prefs)[normalizedEmail];

      if (account == null || account['password'] != password) {
        throw const AuthException('Email atau password salah.');
      }

      await prefs.setString(_sessionKey, normalizedEmail);

      _user = AppUser(
        name: account['name'] as String? ?? '',
        email: normalizedEmail,
      );
    });
  }

  // =========================
  // REGISTER
  // =========================

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();

    await _runLoading(() async {
      // TODO(firebase):
      // try {
      //   final credential = await FirebaseAuth.instance
      //       .createUserWithEmailAndPassword(
      //     email: normalizedEmail,
      //     password: password,
      //   );
      //   await credential.user?.updateDisplayName(trimmedName);
      //   _user = AppUser(name: trimmedName, email: normalizedEmail);
      // } on FirebaseAuthException catch (e) {
      //   throw AuthException(_firebaseMessage(e.code));
      // }
      final prefs = await SharedPreferences.getInstance();
      final users = _readUsers(prefs);

      if (users.containsKey(normalizedEmail)) {
        throw const AuthException('Email sudah terdaftar.');
      }

      users[normalizedEmail] = {
        'name': trimmedName,
        'password': password,
      };

      await prefs.setString(_usersKey, jsonEncode(users));
      await prefs.setString(_sessionKey, normalizedEmail);

      _user = AppUser(name: trimmedName, email: normalizedEmail);
    });
  }

  // =========================
  // RESET PASSWORD
  // =========================

  Future<void> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();

    await _runLoading(() async {
      // TODO(firebase):
      // try {
      //   await FirebaseAuth.instance
      //       .sendPasswordResetEmail(email: normalizedEmail);
      // } on FirebaseAuthException catch (e) {
      //   throw AuthException(_firebaseMessage(e.code));
      // }
      final prefs = await SharedPreferences.getInstance();

      if (!_readUsers(prefs).containsKey(normalizedEmail)) {
        throw const AuthException('Email belum terdaftar.');
      }
    });
  }

  // =========================
  // UPDATE PROFILE
  // =========================

  Future<void> updateName(String name) async {
    final current = _user;
    if (current == null) return;

    final trimmedName = name.trim();

    await _runLoading(() async {
      // TODO(firebase):
      // await FirebaseAuth.instance.currentUser
      //     ?.updateDisplayName(trimmedName);
      final prefs = await SharedPreferences.getInstance();
      final users = _readUsers(prefs);
      final account = users[current.email];

      if (account != null) {
        account['name'] = trimmedName;
        await prefs.setString(_usersKey, jsonEncode(users));
      }

      _user = current.copyWith(name: trimmedName);
    });
  }

  // =========================
  // LOGOUT
  // =========================

  Future<void> logout() async {
    // TODO(firebase):
    // await FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);

    _user = null;
    notifyListeners();
  }

  // =========================
  // HELPERS
  // =========================

  Future<void> _runLoading(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();

    try {
      await action();
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Terjadi kesalahan: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, Map<String, dynamic>> _readUsers(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};

    final decoded = jsonDecode(raw) as Map<String, dynamic>;

    return decoded.map(
      (key, value) => MapEntry(
        key,
        Map<String, dynamic>.from(value as Map),
      ),
    );
  }

  // TODO(firebase): pakai helper ini untuk menerjemahkan
  // FirebaseAuthException.code menjadi pesan berbahasa Indonesia.
  // ignore: unused_element
  String _firebaseMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Autentikasi gagal ($code).';
    }
  }
}
