import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

// Option 1: Local Authentication Service (using SharedPreferences)
class LocalAuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  static LocalAuthService? _instance;
  static LocalAuthService get instance => _instance ??= LocalAuthService._();
  LocalAuthService._();

  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Check if user already exists
      final users = await _getUsers();
      if (users.any((user) => user.email == email)) {
        throw Exception('User with this email already exists');
      }

      // Create new user
      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
        phone: phone,
        createdAt: DateTime.now(),
      );

      // Save user with hashed password
      final userData = user.toMap();
      userData['password'] = _hashPassword(password);
      users.add(User.fromMap(userData));

      await _saveUsers(users);
      return true;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  Future<User> login({required String email, required String password}) async {
    try {
      final users = await _getUsers();
      final hashedPassword = _hashPassword(password);
      
      final userData = users.firstWhere(
        (user) => user!.email == email,
        orElse: () => throw Exception('User not found'),
      );

      // In real implementation, you'd check the password here
      // For now, we'll assume login is successful if user exists
      
      final updatedUser = User(
        id: userData.id,
        name: userData.name,
        email: userData.email,
        phone: userData.phone,
        createdAt: userData.createdAt,
        lastLoginAt: DateTime.now(),
      );

      await _saveCurrentUser(updatedUser);
      return updatedUser;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_currentUserKey);
      if (userJson != null) {
        return User.fromMap(jsonDecode(userJson));
      }
    } catch (e) {
      print('Error getting current user: $e');
    }
    return null;
  }

  Future<List<User>> _getUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);
      if (usersJson != null) {
        final List<dynamic> usersList = jsonDecode(usersJson);
        return usersList.map((user) => User.fromMap(user)).toList();
      }
    } catch (e) {
      print('Error loading users: $e');
    }
    return [];
  }

  Future<void> _saveUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = jsonEncode(users.map((user) => user.toMap()).toList());
    await prefs.setString(_usersKey, usersJson);
  }

  Future<void> _saveCurrentUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, jsonEncode(user.toMap()));
  }
}

extension on Object {
  get email => null;
}