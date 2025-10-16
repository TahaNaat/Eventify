import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import '../../utils/avatar_utils.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();
  static const String _userKey = 'current_user';

  // Hash password using SHA256
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Register a new user
  Future<UserModel?> register({
    required String username,
    required String email,
    required String password,
    String? phone,
    String? avatar,
  }) async {
    try {
      // Check if user already exists
      final existingUsers = await _dbHelper.query(
        'users',
        where: 'email = ? OR username = ?',
        whereArgs: [email, username],
      );

      if (existingUsers.isNotEmpty) {
        throw Exception('User with this email or username already exists');
      }

      // Create new user
      final user = UserModel(
        username: username,
        email: email,
        passwordHash: _hashPassword(password),
        phone: phone,
        avatar: avatar ?? AvatarUtils.getFallbackAvatarUrl(username),
        createdAt: DateTime.now(),
      );

      final userId = await _dbHelper.insert('users', user.toMap());
      final newUser = user.copyWith(id: userId);

      // Save to shared preferences
      await _saveUserSession(newUser);

      return newUser;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  // Login user
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      // First, check if user exists with this email
      final usersWithEmail = await _dbHelper.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      print(
          'Debug: Users with email $email: ${usersWithEmail.length}'); // Debug log

      if (usersWithEmail.isEmpty) {
        throw Exception('Invalid email or password');
      }

      // Now check with password
      final hashedPassword = _hashPassword(password);
      print('Debug: Looking for password hash: $hashedPassword'); // Debug log

      final users = await _dbHelper.query(
        'users',
        where: 'email = ? AND password_hash = ?',
        whereArgs: [email, hashedPassword],
      );

      if (users.isEmpty) {
        print('Debug: Password mismatch for email: $email'); // Debug log
        throw Exception('Invalid email or password');
      }

      final userMap = users.first;
      print('Debug: User map from database: $userMap'); // Debug log

      final user = UserModel.fromMap(userMap);

      // Fix problematic avatar URLs
      if (AvatarUtils.isProblematicAvatarUrl(user.avatar)) {
        final safeAvatar =
            AvatarUtils.getSafeAvatarUrl(user.avatar, user.username);
        final updatedUser = user.copyWith(avatar: safeAvatar);

        // Update in database
        await _dbHelper.update(
          'users',
          updatedUser.toMap(),
          where: 'id = ?',
          whereArgs: [user.id],
        );

        // Save updated user to shared preferences
        await _saveUserSession(updatedUser);
        return updatedUser;
      }

      // Save to shared preferences
      await _saveUserSession(user);

      return user;
    } catch (e) {
      print('Debug: Login error details: $e'); // Debug log
      throw Exception('Login failed: $e');
    }
  }

  // Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // Get all users (for admin purposes or to display user info)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final users = await _dbHelper.query('users', orderBy: 'created_at DESC');
      return users.map((u) => UserModel.fromMap(u)).toList();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // Get current user from session
  Future<UserModel?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);

      if (userJson == null) return null;

      final userMap = json.decode(userJson);
      final user = UserModel.fromMap(userMap);

      // Fix problematic avatar URLs even for current user
      if (AvatarUtils.isProblematicAvatarUrl(user.avatar)) {
        final safeAvatar =
            AvatarUtils.getSafeAvatarUrl(user.avatar, user.username);
        final updatedUser = user.copyWith(avatar: safeAvatar);

        // Update in database
        await _dbHelper.update(
          'users',
          updatedUser.toMap(),
          where: 'id = ?',
          whereArgs: [user.id],
        );

        // Update shared preferences
        await _saveUserSession(updatedUser);
        return updatedUser;
      }

      return user;
    } catch (e) {
      return null;
    }
  }

  // Save user session
  Future<void> _saveUserSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = json.encode(user.toMap());
    await prefs.setString(_userKey, userJson);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  // Update user profile
  Future<UserModel?> updateProfile({
    required int userId,
    String? username,
    String? email,
    String? phone,
    String? avatar,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (username != null) updateData['username'] = username;
      if (email != null) updateData['email'] = email;
      if (phone != null) updateData['phone'] = phone;
      if (avatar != null) updateData['avatar'] = avatar;

      if (updateData.isEmpty) return null;

      await _dbHelper.update(
        'users',
        updateData,
        where: 'id = ?',
        whereArgs: [userId],
      );

      // Get updated user
      final users = await _dbHelper.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (users.isEmpty) return null;

      final updatedUser = UserModel.fromMap(users.first);
      await _saveUserSession(updatedUser);

      return updatedUser;
    } catch (e) {
      throw Exception('Profile update failed: $e');
    }
  }

  // Add event to user's attended list
  Future<void> addEventAttended(int userId, int eventId) async {
    try {
      final users = await _dbHelper.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (users.isEmpty) return;

      final user = UserModel.fromMap(users.first);
      final eventsAttended = List<String>.from(user.eventsAttended);

      if (!eventsAttended.contains(eventId.toString())) {
        eventsAttended.add(eventId.toString());

        await _dbHelper.update(
          'users',
          {'events_attended': eventsAttended.join(',')},
          where: 'id = ?',
          whereArgs: [userId],
        );
      }
    } catch (e) {
      throw Exception('Failed to add event to attended list: $e');
    }
  }

  // Add ticket to user's ticket list
  Future<void> addTicket(int userId, int ticketId) async {
    try {
      final users = await _dbHelper.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (users.isEmpty) return;

      final user = UserModel.fromMap(users.first);
      final ticketIds = List<String>.from(user.ticketIds);

      if (!ticketIds.contains(ticketId.toString())) {
        ticketIds.add(ticketId.toString());

        await _dbHelper.update(
          'users',
          {'ticket_ids': ticketIds.join(',')},
          where: 'id = ?',
          whereArgs: [userId],
        );
      }
    } catch (e) {
      throw Exception('Failed to add ticket: $e');
    }
  }
}
