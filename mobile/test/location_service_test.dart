import 'dart:async';

import 'package:alerta_nino/services/location_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

Position _fakePosition({
  required double latitude,
  required double longitude,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime(2026, 12, 10, 19, 0),
    accuracy: 10.0,
    altitude: 2800.0,
    altitudeAccuracy: 5.0,
    heading: 0.0,
    headingAccuracy: 1.0,
    speed: 0.0,
    speedAccuracy: 1.0,
  );
}

void main() {
  group('LocationService', () {
    test('lanza LocationServiceException cuando el GPS está deshabilitado', () async {
      final service = LocationService(
        isLocationServiceEnabled: () async => false,
      );

      await expectLater(
        service.getCurrentLocation(),
        throwsA(
          isA<LocationServiceException>()
              .having((e) => e.permissionDeniedForever, 'deniedForever', isFalse)
              .having((e) => e.message, 'message', contains('desactivado')),
        ),
      );
    });

    test('solicita permiso y lanza excepción si el usuario lo deniega', () async {
      var requested = false;
      final service = LocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.denied,
        requestPermission: () async {
          requested = true;
          return LocationPermission.denied;
        },
      );

      await expectLater(
        service.getCurrentLocation(),
        throwsA(
          isA<LocationServiceException>()
              .having((e) => e.permissionDeniedForever, 'deniedForever', isFalse)
              .having((e) => e.message, 'message', contains('denegado')),
        ),
      );
      expect(requested, isTrue);
    });

    test('marca permissionDeniedForever=true cuando el permiso está bloqueado permanentemente', () async {
      final service = LocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.deniedForever,
      );

      await expectLater(
        service.getCurrentLocation(),
        throwsA(
          isA<LocationServiceException>()
              .having((e) => e.permissionDeniedForever, 'deniedForever', isTrue)
              .having((e) => e.message, 'message', contains('permanentemente')),
        ),
      );
    });

    test('maneja TimeoutException cuando el GPS no responde a tiempo', () async {
      final completer = Completer<Position>();
      final service = LocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.whileInUse,
        getCurrentPosition: (_) => completer.future,
      );

      await expectLater(
        service.getCurrentLocation(timeout: const Duration(milliseconds: 20)),
        throwsA(
          isA<LocationServiceException>().having(
            (e) => e.message,
            'message',
            contains('a tiempo'),
          ),
        ),
      );
    });

    test('maneja errores genéricos del sensor GPS sin propagar excepciones sin control', () async {
      final service = LocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.always,
        getCurrentPosition: (_) async => throw Exception('Sensor error'),
      );

      await expectLater(
        service.getCurrentLocation(),
        throwsA(
          isA<LocationServiceException>().having(
            (e) => e.message,
            'message',
            contains('consultar el GPS'),
          ),
        ),
      );
    });

    test('retorna AppLocation con coordenadas válidas cuando el usuario concede permiso', () async {
      final service = LocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.denied,
        requestPermission: () async => LocationPermission.whileInUse,
        getCurrentPosition: (_) async => _fakePosition(
          latitude: -0.3145,
          longitude: -78.4426,
        ),
      );

      final location = await service.getCurrentLocation();

      expect(location.isCurrentGps, isTrue);
      expect(location.latitude, closeTo(-0.3145, 0.0001));
      expect(location.longitude, closeTo(-78.4426, 0.0001));
      expect(location.name, 'Mi ubicación actual');
    });
  });
}
