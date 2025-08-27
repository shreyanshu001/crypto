import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/api_constants.dart';

import '../../network/api_client.dart';
import '../models/currency_model.dart';

class CurrencyRepository {
  final ApiClient apiClient;

  CurrencyRepository(this.apiClient);

  Future<List<CurrencyModel>> fetchRates(String baseCurrency) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();

    // Check cache
    final lastFetch = prefs.getString("lastFetch_$baseCurrency");
    if (lastFetch != null) {
      final lastTime = DateTime.parse(lastFetch);
      if (now.difference(lastTime).inMinutes < 30) {
        final cachedData = prefs.getString("rates_$baseCurrency");
        if (cachedData != null) {
          if (kDebugMode) {
            print("cachedData: $cachedData");
          }
          final decoded = Map<String, dynamic>.from(await Future.value(jsonDecode(cachedData)));
          return decoded.entries.map((e) => CurrencyModel.fromJson(e.key.substring(3), e.value)).toList();
        }
      }
    }

    final endpoint =
        "${ApiConstants.baseUrl}?access_key=${ApiConstants.apiKey}&source=$baseCurrency";
    final response = await apiClient.get(endpoint);
    if (kDebugMode) {
      print("response: $response");
    }

    if (response['success'] == true) {
      final quotes = Map<String, dynamic>.from(response['quotes']);
      final rates = quotes.entries.map((e) {
        final code = e.key.substring(3); // e.g. USDINR → INR
        return CurrencyModel.fromJson(code, (e.value as num).toDouble());
      }).toList();

      // Cache
      prefs.setString("rates_$baseCurrency", jsonEncode(quotes));
      prefs.setString("lastFetch_$baseCurrency", now.toIso8601String());

      return rates;
    } else {
      throw Exception(response['error']['info']);
    }
  }
}
