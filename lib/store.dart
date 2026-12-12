import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'truck.dart';

// Practice storage only: passwords are saved as plain text.
class Store {
  static Future<Map<String, dynamic>> _users() async {
    final p = await SharedPreferences.getInstance();
    return jsonDecode(p.getString('users') ?? '{}');
  }

  // Returns false if the email is already registered.
  static Future<bool> register(String name, String email, String pass) async {
    final users = await _users();
    if (users.containsKey(email)) return false;
    users[email] = {'name': name, 'password': pass};
    final p = await SharedPreferences.getInstance();
    await p.setString('users', jsonEncode(users));
    return true;
  }

  // Returns the user's name, or null if the login is wrong.
  static Future<String?> login(String email, String pass) async {
    final user = (await _users())[email];
    if (user == null || user['password'] != pass) return null;
    return user['name'];
  }

  static Future<List<Truck>> loadTrucks(String email) async {
    final p = await SharedPreferences.getInstance();
    final List list = jsonDecode(p.getString('trucks_$email') ?? '[]');
    return list.map((j) => Truck.fromJson(j)).toList();
  }

  static Future<void> saveTrucks(String email, List<Truck> trucks) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('trucks_$email', jsonEncode(trucks));
  }
}
