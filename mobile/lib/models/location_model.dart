/// Representa una localidad ecuatoriana o la ubicación obtenida por GPS.
class AppLocation {
  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final bool isCurrentGps;

  const AppLocation({
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,
    this.isCurrentGps = false,
  });

  String get displayName =>
      province.isEmpty ? name : '$name, $province';

  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppLocation &&
        other.name == name &&
        other.province == province &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.isCurrentGps == isCurrentGps;
  }

  @override
  int get hashCode =>
      Object.hash(name, province, latitude, longitude, isCurrentGps);
}
