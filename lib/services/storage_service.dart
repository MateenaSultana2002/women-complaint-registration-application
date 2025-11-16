import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/complaint.dart';
import '../models/user.dart';

class StorageService {
  static const _complaintsKey = 'complaints';
  static const _usersKey = 'users';
  final _prefs = SharedPreferences.getInstance();

  // User data storage
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await _prefs;
    final users = await _getUsers();
    users[userData['id']] = userData;
    await prefs.setString(_usersKey, json.encode(users));
  }

  Future<Map<String, dynamic>?> getUserData(String userId) async {
    final users = await _getUsers();
    return users[userId];
  }

  // Complaint storage
  Future<void> saveComplaint(Complaint complaint) async {
    final prefs = await _prefs;
    final complaints = await _getComplaints();
    complaints[complaint.id] = complaint.toJson();
    await prefs.setString(_complaintsKey, json.encode(complaints));
  }

  Future<List<Complaint>> getComplaints() async {
    final complaints = await _getComplaints();
    return complaints.values
        .map((json) => Complaint.fromJson(json))
        .toList();
  }

  Future<List<Complaint>> getUserComplaints(String userId) async {
    final complaints = await getComplaints();
    return complaints.where((c) => c.userId == userId).toList();
  }

  Future<List<Complaint>> getAllComplaints() async {
    final complaints = await getComplaints();
    complaints.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return complaints;
  }

  Future<List<User>> getAllUsers() async {
    final users = await _getUsers();
    return users.values
        .where((user) => user['role'] == 'handler')
        .map((json) => User.fromJson(json))
        .toList();
  }

  Future<void> updateComplaint(Complaint complaint) async {
    try {
      final prefs = await _prefs;
      final complaints = await _getComplaints();
      
      // Validate complaint data before saving
      if (complaint.id.isEmpty) {
        throw Exception('Complaint ID cannot be empty');
      }
      
      complaints[complaint.id] = complaint.toJson();
      final success = await prefs.setString(_complaintsKey, json.encode(complaints));
      
      if (!success) {
        throw Exception('Failed to save complaint data');
      }
    } catch (e) {
      print('Error in updateComplaint: $e');
      throw Exception('Failed to update complaint: $e');
    }
  }

  // Helper methods
  Future<Map<String, dynamic>> _getComplaints() async {
    final prefs = await _prefs;
    final complaintsJson = prefs.getString(_complaintsKey);
    if (complaintsJson == null) return {};
    return Map<String, dynamic>.from(json.decode(complaintsJson));
  }

  Future<Map<String, dynamic>> _getUsers() async {
    final prefs = await _prefs;
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return {};
    return Map<String, dynamic>.from(json.decode(usersJson));
  }
}
