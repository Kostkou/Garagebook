import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/vehicle.dart';

class VehicleRepository {
  static final List<Vehicle> _vehicles = [];
  static String? _loadedUid;
  static int _loadVersion = 0;

  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static void _notify() {
    changes.value++;
  }

  static List<Vehicle> get vehicles {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null || _loadedUid != uid) {
      return [];
    }

    return List.unmodifiable(_vehicles);
  }

  static CollectionReference<Map<String, dynamic>> _collection(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('vehicles');
  }

  static String _requireUid() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated');
    }

    return user.uid;
  }

  static Future<void> loadVehicles() async {
    final uid = _requireUid();
    final version = ++_loadVersion;

    final snapshot = await _collection(uid).get();

    if (FirebaseAuth.instance.currentUser?.uid != uid ||
        version != _loadVersion) {
      return;
    }

    final loaded = snapshot.docs
        .map((doc) => Vehicle.fromMap(doc.id, doc.data()))
        .toList();

    _vehicles
      ..clear()
      ..addAll(loaded);

    _loadedUid = uid;

    _notify();
  }

  static Future<void> addVehicle(Vehicle vehicle) async {
    final uid = _requireUid();

    await _collection(uid).doc(vehicle.id).set(vehicle.toMap());

    if (FirebaseAuth.instance.currentUser?.uid == uid) {
      await loadVehicles();
    }
  }

  static Future<void> updateVehicle(Vehicle updatedVehicle) async {
    final uid = _requireUid();

    await _collection(uid).doc(updatedVehicle.id).set(updatedVehicle.toMap());

    if (FirebaseAuth.instance.currentUser?.uid == uid) {
      await loadVehicles();
    }
  }

  static Vehicle? getVehicleById(String id) {
    for (final vehicle in vehicles) {
      if (vehicle.id == id) {
        return vehicle;
      }
    }

    return null;
  }

  static Future<void> deleteVehicle(String id) async {
    final uid = _requireUid();

    await _collection(uid).doc(id).delete();

    if (FirebaseAuth.instance.currentUser?.uid == uid) {
      await loadVehicles();
    }
  }

  static void clear() {
    _loadVersion++;
    _vehicles.clear();
    _loadedUid = null;
  }
}
