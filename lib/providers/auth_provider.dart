import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:health_care_app/utils/data_utils.dart';

class AuthProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  String? _token;
  Map<String, dynamic>? _user;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;

  bool get isAuthenticated => _token != null;

  Future<void> saveLoginData(String token, Map<String, dynamic> user) async {
    print("🔵 [AuthProvider] Save Login User = $user");
  _token = token;

  _user = {
  "UserID": getInt(user, ["UserID", "userID", "userId"]),
  "FullName": getStr(user, ["FullName", "fullName"]),
  "Email": getStr(user, ["Email", "email"]),
  "Phone": getStr(user, ["Phone", "phone"]),
  "Gender": getStr(user, ["Gender", "gender"]),
  "BirthDate": getStr(user, ["BirthDate", "birthDate"]),
  "Avatar": getStr(user, ["Avatar", "avatar"], def: "default.png"),
  "Role": getStr(user, ["Role", "role"]),
  };

  await _storage.write(key: "token", value: token);
  await _storage.write(key: "user", value: jsonEncode(_user));

  notifyListeners();
  }


  Future<void> updateUser(Map<String, dynamic> newUser) async {
    _user = {
      "UserID": getInt(newUser, ["UserID", "userID", "userId"]),
      "FullName": getStr(newUser, ["FullName", "fullName"]),
      "Email": getStr(newUser, ["Email", "email"]),
      "Phone": getStr(newUser, ["Phone", "phone"]),
      "Gender": getStr(newUser, ["Gender", "gender"]),
      "BirthDate": getStr(newUser, ["BirthDate", "birthDate"]),
      "Avatar": getStr(newUser, ["Avatar", "avatar"], def: "default.png"),
      "Role": getStr(newUser, ["Role", "role"]),
    };

    await _storage.write(key: "user", value: jsonEncode(_user));
    notifyListeners();
  }

  Future<bool> tryAutoLogin() async {
    final storedToken = await _storage.read(key: "token");
    final storedUser = await _storage.read(key: "user");

    if (storedToken == null || storedUser == null) return false;

    _token = storedToken;
    _user = jsonDecode(storedUser);

    print("🔵 [AuthProvider] Auto Login User = $_user");

    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    print("🔴 [AuthProvider] Logout");

    _token = null;
    _user = null;
    await _storage.deleteAll();
    notifyListeners();
  }
}
