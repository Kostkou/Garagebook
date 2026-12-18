import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ExchangeRateRepository {
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static final Map<String, double> _rates = {'EUR': 1.0};

  static const String _cacheKey = 'garagebook_exchange_rates';

  static DateTime? lastUpdated;

  static bool usingCachedRates = false;

  static bool get isLoaded =>
      _rates.containsKey('USD') && _rates.containsKey('GBP');

  static Future<void> initialize() async {
    await loadCachedRates();

    try {
      await refreshRates();
    } catch (e) {
      usingCachedRates = isLoaded;
      changes.value++;
      debugPrint('Exchange rate update failed: $e');
    }
  }

  static Future<void> loadCachedRates() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final cached = prefs.getString(_cacheKey);

      if (cached == null) return;

      final data = jsonDecode(cached) as Map<String, dynamic>;

      final usd = (data['USD'] as num).toDouble();
      final gbp = (data['GBP'] as num).toDouble();

      final date = DateTime.parse(data['date'] as String);

      if (!usd.isFinite || !gbp.isFinite || usd <= 0 || gbp <= 0) {
        return;
      }

      _rates['USD'] = usd;
      _rates['GBP'] = gbp;

      lastUpdated = date;
      usingCachedRates = true;

      changes.value++;
    } catch (e) {
      debugPrint('Unable to load cached rates: $e');
    }
  }

  static Future<void> refreshRates() async {
    final response = await http
        .get(
          Uri.parse(
            'https://api.frankfurter.dev/v1/latest?base=EUR&symbols=USD,GBP',
          ),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Unable to load exchange rates');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    final rates = data['rates'] as Map<String, dynamic>;

    final usd = (rates['USD'] as num).toDouble();
    final gbp = (rates['GBP'] as num).toDouble();

    final date = DateTime.parse(data['date'] as String);

    if (!usd.isFinite || !gbp.isFinite || usd <= 0 || gbp <= 0) {
      throw Exception('Invalid exchange rates');
    }

    _rates['USD'] = usd;
    _rates['GBP'] = gbp;

    lastUpdated = date;
    usingCachedRates = false;

    changes.value++;

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _cacheKey,
        jsonEncode({'USD': usd, 'GBP': gbp, 'date': date.toIso8601String()}),
      );
    } catch (e) {
      debugPrint('Unable to save exchange rates: $e');
    }
  }

  static double? getRate(String currency) {
    return _rates[currency];
  }

  static double? fromEuro(double amount, String currency) {
    final rate = getRate(currency);

    if (rate == null) return null;

    return amount * rate;
  }

  static double? toEuro(double amount, String currency) {
    final rate = getRate(currency);

    if (rate == null) return null;

    return amount / rate;
  }
}
