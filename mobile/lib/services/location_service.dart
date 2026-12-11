import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../models/location_model.dart';

/// Excepción controlada para errores de permisos o disponibilidad del GPS.
class LocationServiceException implements Exception {
  final String message;
  final bool permissionDeniedForever;

  const LocationServiceException({
    required this.message,
    this.permissionDeniedForever = false,
  });

  @override
  String toString() => 'LocationServiceException: $message';
}

/// Servicio de geolocalización para obtener coordenadas GPS del dispositivo (HU02).
class LocationService {
  final Future<bool> Function() _isLocationServiceEnabled;
  final Future<LocationPermission> Function() _checkPermission;
  final Future<LocationPermission> Function() _requestPermission;
  final Future<Position> Function(LocationSettings settings) _getCurrentPosition;

  const LocationService({
    Future<bool> Function()? isLocationServiceEnabled,
    Future<LocationPermission> Function()? checkPermission,
    Future<LocationPermission> Function()? requestPermission,
    Future<Position> Function(LocationSettings settings)? getCurrentPosition,
  })  : _isLocationServiceEnabled =
            isLocationServiceEnabled ?? _defaultIsLocationServiceEnabled,
        _checkPermission = checkPermission ?? _defaultCheckPermission,
        _requestPermission = requestPermission ?? _defaultRequestPermission,
        _getCurrentPosition =
            getCurrentPosition ?? _defaultGetCurrentPosition;

  static Future<bool> _defaultIsLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  static Future<LocationPermission> _defaultCheckPermission() =>
      Geolocator.checkPermission();

  static Future<LocationPermission> _defaultRequestPermission() =>
      Geolocator.requestPermission();

  static Future<Position> _defaultGetCurrentPosition(
    LocationSettings settings,
  ) =>
      Geolocator.getCurrentPosition(locationSettings: settings);

  /// Solicita permisos de ubicación y devuelve la posición actual del usuario.
  /// Si el GPS está deshabilitado o el usuario niega el permiso, lanza
  /// [LocationServiceException] para permitir la selección manual de localidad.
  Future<AppLocation> getCurrentLocation({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final serviceEnabled = await _isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(
        message:
            'El GPS del dispositivo está desactivado. Puedes activarlo o elegir una localidad manualmente.',
      );
    }

    var permission = await _checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationServiceException(
          message:
              'Permiso de ubicación denegado. Selecciona una ciudad de Ecuador manualmente.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        message:
            'El permiso de ubicación está bloqueado permanentemente. Habilítalo en ajustes o elige una localidad manual.',
        permissionDeniedForever: true,
      );
    }

    try {
      final position = await _getCurrentPosition(
        const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      ).timeout(timeout);

      return AppLocation(
        name: 'Mi ubicación actual',
        province: 'GPS',
        latitude: position.latitude,
        longitude: position.longitude,
        isCurrentGps: true,
      );
    } on TimeoutException {
      throw const LocationServiceException(
        message:
            'No se pudo obtener la señal GPS a tiempo. Intenta nuevamente o elige una localidad.',
      );
    } catch (_) {
      throw const LocationServiceException(
        message:
            'Ocurrió un error al consultar el GPS. Selecciona una localidad manualmente.',
      );
    }
  }
}
