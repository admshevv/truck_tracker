import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'truck.dart';

class Store {
  static final _auth = FirebaseAuth.instance;

  static DocumentReference<Map<String, dynamic>> get _doc => FirebaseFirestore
      .instance
      .collection('users')
      .doc(_auth.currentUser!.uid);

  // Both return the user's name and throw FirebaseAuthException on failure.
  static Future<String> register(String name, String email, String pass) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: pass,
    );
    await result.user!.updateDisplayName(name);
    return name;
  }

  static Future<String> login(String email, String pass) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: pass,
    );
    return result.user!.displayName ?? email;
  }

  static Future<void> logout() => _auth.signOut();

  static Future<List<Truck>> loadTrucks(String email) async {
    final data = (await _doc.get()).data();
    final List list = data?['trucks'] ?? [];
    return list
        .map((j) => Truck.fromJson(Map<String, dynamic>.from(j)))
        .toList();
  }

  static Future<void> saveTrucks(String email, List<Truck> trucks) => _doc.set({
    'trucks': [for (final t in trucks) t.toJson()],
  });
}
