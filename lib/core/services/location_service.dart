import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/transaction_entity.dart';
import '../constants/map_config.dart';

class LocationService {
  Future<TransactionLocation> getCurrentLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw Exception('Ative o GPS do dispositivo para usar a localização.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw Exception('Permissão de localização negada.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permissão negada. Ative a localização nas configurações do app.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
    );

    final address = await _resolveAddress(position.latitude, position.longitude);

    return TransactionLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
    );
  }

  Future<String> _resolveAddress(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return _coordsLabel(lat, lng);

      final p = placemarks.first;
      final parts = <String>[
        if (p.street != null && p.street!.isNotEmpty) p.street!,
        if (p.subThoroughfare != null && p.subThoroughfare!.isNotEmpty) p.subThoroughfare!,
        if (p.thoroughfare != null && p.thoroughfare!.isNotEmpty && p.thoroughfare != p.street)
          p.thoroughfare!,
        if (p.subLocality != null && p.subLocality!.isNotEmpty) p.subLocality!,
        if (p.locality != null && p.locality!.isNotEmpty) p.locality!,
        if (p.administrativeArea != null && p.administrativeArea!.isNotEmpty) p.administrativeArea!,
      ];
      if (parts.isNotEmpty) return parts.join(', ');
    } catch (_) {}
    return _coordsLabel(lat, lng);
  }

  String _coordsLabel(double lat, double lng) =>
      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

  Future<TransactionLocation> resolveCoordinates(double lat, double lng) async {
    final address = await _resolveAddress(lat, lng);
    return TransactionLocation(latitude: lat, longitude: lng, address: address);
  }

  Future<LatLng> resolveMapCenter({TransactionLocation? seed}) async {
    if (seed?.hasLocation == true) {
      return LatLng(seed!.latitude!, seed.longitude!);
    }
    try {
      final loc = await getCurrentLocation();
      return LatLng(
        loc.latitude ?? MapConfig.defaultCenter.latitude,
        loc.longitude ?? MapConfig.defaultCenter.longitude,
      );
    } catch (_) {
      return MapConfig.defaultCenter;
    }
  }

  TransactionLocation? buildLocation({TransactionLocation? existing, required String addressText}) {
    final address = addressText.trim();
    if (address.isEmpty && existing == null) return null;
    if (address.isEmpty) return existing;

    return TransactionLocation(
      latitude: existing?.latitude,
      longitude: existing?.longitude,
      address: address,
    );
  }
}
