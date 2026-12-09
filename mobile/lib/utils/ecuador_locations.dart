import '../models/location_model.dart';

/// Catálogo inicial de localidades ecuatorianas para selección manual
/// cuando el usuario no concede permisos GPS o desea consultar otra zona.
class EcuadorLocations {
  EcuadorLocations._();

  static const AppLocation defaultLocation = AppLocation(
    name: 'Sangolquí (ESPE)',
    province: 'Pichincha',
    latitude: -0.3145,
    longitude: -78.4426,
  );

  static const List<AppLocation> presetLocations = [
    defaultLocation,
    AppLocation(
      name: 'Quito',
      province: 'Pichincha',
      latitude: -0.1807,
      longitude: -78.4678,
    ),
    AppLocation(
      name: 'Guayaquil',
      province: 'Guayas',
      latitude: -2.1894,
      longitude: -79.8891,
    ),
    AppLocation(
      name: 'Esmeraldas',
      province: 'Esmeraldas',
      latitude: 0.9682,
      longitude: -79.6517,
    ),
    AppLocation(
      name: 'Portoviejo',
      province: 'Manabí',
      latitude: -1.0546,
      longitude: -80.4545,
    ),
    AppLocation(
      name: 'Chone',
      province: 'Manabí',
      latitude: -0.6982,
      longitude: -80.0936,
    ),
    AppLocation(
      name: 'Manta',
      province: 'Manabí',
      latitude: -0.9677,
      longitude: -80.7089,
    ),
    AppLocation(
      name: 'Babahoyo',
      province: 'Los Ríos',
      latitude: -1.8022,
      longitude: -79.5344,
    ),
    AppLocation(
      name: 'Milagro',
      province: 'Guayas',
      latitude: -2.1340,
      longitude: -79.5942,
    ),
    AppLocation(
      name: 'Machala',
      province: 'El Oro',
      latitude: -3.2581,
      longitude: -79.9554,
    ),
    AppLocation(
      name: 'Santo Domingo',
      province: 'Santo Domingo de los Tsáchilas',
      latitude: -0.2530,
      longitude: -79.1754,
    ),
    AppLocation(
      name: 'Santa Elena',
      province: 'Santa Elena',
      latitude: -2.2262,
      longitude: -80.8587,
    ),
    AppLocation(
      name: 'Cuenca',
      province: 'Azuay',
      latitude: -2.9001,
      longitude: -79.0059,
    ),
  ];
}
