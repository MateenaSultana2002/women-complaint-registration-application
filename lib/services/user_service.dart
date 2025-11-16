import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class UserService {
  static const String _usersKey = 'users';
  final SharedPreferences _prefs;

  UserService(this._prefs);

  Future<void> signUp(User user) async {
    final users = await getUsers();
    
    // Check if email already exists
    if (users.any((u) => u.email == user.email)) {
      throw Exception('Email already registered');
    }

    users.add(user);
    await _saveUsers(users);
  }

  Future<User> login(String email, String password) async {
    final users = await getUsers();
    
    // Find user by email and password
    final user = users.firstWhere(
      (u) => u.email == email && u.password == password,
      orElse: () => throw Exception('Invalid email or password'),
    );

    return user;
  }

  Future<List<User>> getUsers() async {
    final String? usersJson = _prefs.getString(_usersKey);
    if (usersJson == null) return [];

    final List<dynamic> usersList = jsonDecode(usersJson);
    return usersList.map((json) => User.fromJson(json)).toList();
  }

  Future<void> _saveUsers(List<User> users) async {
    final String usersJson = jsonEncode(users.map((u) => u.toJson()).toList());
    await _prefs.setString(_usersKey, usersJson);
  }
}
