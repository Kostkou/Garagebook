import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class CurrencyRepository {
  static const supportedCurrencies = ['EUR', 'USD', 'GBP'];

  static final ValueNotifier<String> currency = ValueNotifier<String>('EUR');

  static String? _loadedUid;
  static int _version = 0;

  static String get currentCurrency {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null || uid != _loadedUid) {
      return 'EUR';
    }

    return currency.value;
  }

  static String get symbol {
    switch (currentCurrency) {
      case 'USD':
        return '\$';
      case 'GBP':
        return '\u00A3';
      default:
        return '\u20AC';
    }
  }

  static Future<void> loadCurrency() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final version = ++_version;

    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (FirebaseAuth.instance.currentUser?.uid != uid || version != _version) {
      return;
    }

    final saved = snapshot.data()?['currency'];

    _loadedUid = uid;

    currency.value = supportedCurrencies.contains(saved)
        ? saved as String
        : 'EUR';
  }

  static Future<void> setCurrency(String value) async {
    if (!supportedCurrencies.contains(value)) {
      throw ArgumentError('Unsupported currency');
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      throw StateError('User is not authenticated');
    }

    final version = ++_version;

    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'currency': value,
    }, SetOptions(merge: true));

    if (FirebaseAuth.instance.currentUser?.uid != uid || version != _version) {
      return;
    }

    _loadedUid = uid;
    currency.value = value;
  }

  static void clear() {
    _version++;
    _loadedUid = null;
    currency.value = 'EUR';
  }
}
