import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../models/weather/weather.dart';
import '../../utils/common_data.dart';
// Note: we avoid relying on user.registerDetails.city because the app's AllStudentData.RegisterDetails doesn't include city.

class WeatherService extends ChangeNotifier {
  Weather? currentWeather;
  bool isLoading = false;
  String? error;
  DateTime? _lastFetch;

  // cache duration to avoid frequent API hits
  final Duration cacheDuration = const Duration(minutes: 10);

  Future<void> fetchWeather({bool force = false}) async {
    if (!force && isLoading) {
      // already fetching
      debugPrint('WeatherService: fetch in progress, skipping');
      return;
    }

    if (!force && currentWeather != null && _lastFetch != null) {
      final diff = DateTime.now().difference(_lastFetch!);
      if (diff < cacheDuration) return;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    debugPrint('WeatherService: starting fetch (force=$force)');

    try {
      // First, fetch a quick fallback (city) so UI shows something immediately.
      String fallbackQ = 'Colombo';
      final fallbackUri = Uri.parse('https://api.weatherapi.com/v1/current.json?key=${AppCommonData.WEATHER_API_KEY}&q=$fallbackQ');
      try {
        final fallbackResp = await http.get(fallbackUri).timeout(const Duration(seconds: 8));
        if (fallbackResp.statusCode == 200) {
          final json = jsonDecode(fallbackResp.body) as Map<String, dynamic>;
          currentWeather = Weather.fromJson(json);
          _lastFetch = DateTime.now();
          debugPrint('WeatherService: fetched fallback weather for ${currentWeather?.location} ${currentWeather?.tempC}°C');
        }
      } catch (e) {
        debugPrint('WeatherService: fallback weather fetch failed: $e');
      }

      // Then try to get precise device location and update if possible.
      try {
        final hasPermission = await _handleLocationPermission();
        if (hasPermission) {
          final pos = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 5));
          final q = '${pos.latitude},${pos.longitude}';
          final uri = Uri.parse('https://api.weatherapi.com/v1/current.json?key=${AppCommonData.WEATHER_API_KEY}&q=$q');
          final resp = await http.get(uri).timeout(const Duration(seconds: 10));
          if (resp.statusCode == 200) {
            final json = jsonDecode(resp.body) as Map<String, dynamic>;
            currentWeather = Weather.fromJson(json);
            _lastFetch = DateTime.now();
            debugPrint('WeatherService: fetched weather for ${currentWeather?.location} ${currentWeather?.tempC}°C');
          } else {
            debugPrint('WeatherService: http error ${resp.statusCode}');
          }
        }
      } catch (e) {
        debugPrint('WeatherService: location-based weather fetch failed: $e');
      }
    } on TimeoutException catch (_) {
      error = 'Weather request timed out';
      debugPrint('WeatherService: request timed out');
    } catch (e) {
      error = e.toString();
      debugPrint('WeatherService: error $error');
    } finally {
      isLoading = false;
      notifyListeners();
      debugPrint('WeatherService: fetch finished (error=${error != null})');
    }
  }

  Future<void> refresh() async {
    await fetchWeather(force: true);
  }

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }
}
