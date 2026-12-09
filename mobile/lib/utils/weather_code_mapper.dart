import 'package:flutter/material.dart';

/// Convierte los códigos WMO de Open-Meteo en descripciones en español e íconos.
class WeatherCodeMapper {
  WeatherCodeMapper._();

  static String descriptionFor(int? code) {
    if (code == null) return 'Condición no disponible';
    switch (code) {
      case 0:
        return 'Cielo despejado';
      case 1:
        return 'Mayormente despejado';
      case 2:
        return 'Parcialmente nublado';
      case 3:
        return 'Nublado';
      case 45:
      case 48:
        return 'Niebla o neblina';
      case 51:
        return 'Llovizna ligera';
      case 53:
        return 'Llovizna moderada';
      case 55:
        return 'Llovizna intensa';
      case 56:
      case 57:
        return 'Llovizna helada';
      case 61:
        return 'Lluvia ligera';
      case 63:
        return 'Lluvia moderada';
      case 65:
        return 'Lluvia intensa';
      case 66:
      case 67:
        return 'Lluvia helada';
      case 71:
      case 73:
      case 75:
      case 77:
        return 'Precipitación sólida / nieve';
      case 80:
        return 'Chubascos ligeros';
      case 81:
        return 'Chubascos moderados';
      case 82:
        return 'Chubascos fuertes';
      case 85:
      case 86:
        return 'Chubascos de nieve';
      case 95:
        return 'Tormenta eléctrica';
      case 96:
      case 99:
        return 'Tormenta eléctrica con granizo';
      default:
        return 'Condición variable (código $code)';
    }
  }

  static IconData iconFor(int? code) {
    if (code == null) return Icons.help_outline;
    if (code == 0 || code == 1) return Icons.wb_sunny_outlined;
    if (code == 2) return Icons.wb_cloudy_outlined;
    if (code == 3) return Icons.cloud_outlined;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 51 && code <= 67) return Icons.grain;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.water_drop_outlined;
    if (code >= 95) return Icons.thunderstorm_outlined;
    return Icons.cloud_queue;
  }
}
