import 'package:geolocator/geolocator.dart';

import '../models/game_models.dart';

/// Device GPS. Seekers publish their position to the game; the hider
/// uses it only locally (distance readouts, own map dot).
class LocationService {
  Future<bool> ensurePermission() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
    } catch (_) {
      return false; // plugin unavailable (tests, unsupported platform)
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Stream<LatLngPoint> watch() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // metres
      ),
    ).map((p) => LatLngPoint(p.latitude, p.longitude));
  }

  static double distanceMetres(LatLngPoint a, LatLngPoint b) =>
      Geolocator.distanceBetween(a.lat, a.lng, b.lat, b.lng);

  static String formatDistance(double metres) {
    if (metres < 1000) return '${metres.round()} m';
    return '${(metres / 1000).toStringAsFixed(1)} km';
  }
}
