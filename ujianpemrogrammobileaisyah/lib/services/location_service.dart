import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final String statusMessage;
  final bool isDefaultFallback;

  LocationResult({
    required this.latitude,
    required this.longitude,
    required this.statusMessage,
    this.isDefaultFallback = false,
  });
}

class LocationService {
  /// Default Kampus Fallback Coordinates
  static const double fallbackLat = -6.1754;
  static const double fallbackLong = 106.8272;

  /// Fetches current location via Geolocator or returns fallback coordinates if denied/error.
  static Future<LocationResult> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationResult(
          latitude: fallbackLat,
          longitude: fallbackLong,
          statusMessage: 'Layanan lokasi mati, menggunakan koordinat kampus.',
          isDefaultFallback: true,
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return LocationResult(
            latitude: fallbackLat,
            longitude: fallbackLong,
            statusMessage: 'Izin lokasi ditolak, menggunakan koordinat kampus.',
            isDefaultFallback: true,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return LocationResult(
          latitude: fallbackLat,
          longitude: fallbackLong,
          statusMessage:
              'Izin lokasi ditolak permanen, menggunakan koordinat kampus.',
          isDefaultFallback: true,
        );
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );

      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        statusMessage: 'Lokasi berhasil didapatkan dari GPS device.',
        isDefaultFallback: false,
      );
    } catch (e) {
      debugPrint('Error getting location: $e');
      return LocationResult(
        latitude: fallbackLat,
        longitude: fallbackLong,
        statusMessage:
            'Gagal mengambil GPS ($e), menggunakan koordinat kampus.',
        isDefaultFallback: true,
      );
    }
  }
}
