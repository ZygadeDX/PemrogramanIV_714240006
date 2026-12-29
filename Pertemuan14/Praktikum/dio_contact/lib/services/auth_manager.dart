import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthManager {
  static const String loginStatusKey = 'loginStatus';
  static const String usernameKey = 'username';
  static const String tokenKey = 'token';

  // Membaca waktu kedaluwarsa (exp) dari JWT
  static DateTime? _tokenExpiry(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );

      final exp = payload['exp'];
      if (exp is! int) return null;

      return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    } catch (e) {
      debugPrint('Error membaca token: $e');
      return null;
    }
  }

  // Mengecek status login dan masa berlaku token
  static Future<bool> isLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    bool isLoggedIn = prefs.getBool(loginStatusKey) ?? false;
    String? token = prefs.getString(tokenKey);

    if (isLoggedIn && token != null) {
      final expiry = _tokenExpiry(token);

      if (expiry == null || DateTime.now().isAfter(expiry)) {
        await logout();
        return false;
      }

      return true;
    }

    return false;
  }

  // Mengambil token
  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.getString(tokenKey);
  }

  // Menyimpan data login dan token
  static Future<void> login(String username, String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setBool(loginStatusKey, true);
    await prefs.setString(usernameKey, username);
    await prefs.setString(tokenKey, token);
  }

  // Menghapus sesi login
  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.remove(loginStatusKey);
    await prefs.remove(usernameKey);
    await prefs.remove(tokenKey);
  }
}
