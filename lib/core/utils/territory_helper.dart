import 'dart:math';

import 'package:stamin/features/run_tracking/domain/entities/location_point.dart';

/// Utilidades geométricas para calcular territorios y áreas.
class TerritoryHelper {
  /// Calcula la Envoltura Convexa (Convex Hull) de una lista de puntos
  /// usando el algoritmo Monotone Chain.
  /// Retorna una lista de puntos ordenados que forman el polígono externo.
  static List<LocationPoint> calculateConvexHull(List<LocationPoint> points) {
    if (points.length < 3) return points;

    // 1. Ordenar por latitud (y luego longitud)
    final sorted = List<LocationPoint>.from(points)
      ..sort((a, b) {
        final cmp = a.latitude.compareTo(b.latitude);
        if (cmp != 0) return cmp;
        return a.longitude.compareTo(b.longitude);
      });

    // 2. Construir Hull inferior
    final lower = <LocationPoint>[];
    for (final p in sorted) {
      while (lower.length >= 2 &&
          _crossProduct(lower[lower.length - 2], lower.last, p) <= 0) {
        lower.removeLast();
      }
      lower.add(p);
    }

    // 3. Construir Hull superior
    final upper = <LocationPoint>[];
    for (final p in sorted.reversed) {
      while (upper.length >= 2 &&
          _crossProduct(upper[upper.length - 2], upper.last, p) <= 0) {
        upper.removeLast();
      }
      upper.add(p);
    }

    // 4. Concatenar (eliminando duplicados start/end)
    lower.removeLast();
    upper.removeLast();
    return [...lower, ...upper];
  }

  /// Producto cruzado 2D (visualizando lat como Y, lon como X).
  /// Retorna >0 si es giro izquierda, <0 giro derecha, 0 colineal.
  static double _crossProduct(LocationPoint o, LocationPoint a, LocationPoint b) {
    return (a.longitude - o.longitude) * (b.latitude - o.latitude) -
        (a.latitude - o.latitude) * (b.longitude - o.longitude);
  }

  /// Calcula el área aproximada de un polígono (en metros cuadrados)
  /// usando la fórmula de Shoelace (Gauss) adaptada a lat/lon.
  /// Nota: Para áreas pequeñas (ciudades), la proyección plana es suficiente error aceptable.
  static double calculateArea(List<LocationPoint> polygon) {
    if (polygon.length < 3) return 0.0;

    double area = 0.0;
    const earthRadius = 6371000.0;
    
    // Centroide aproximado para proyección local
    final centerLat = polygon.first.latitude * pi / 180;

    // Conversión aproximada: 1 deg Lat = 111.32km, 1 deg Lon = 111.32km * cos(lat)
    final metersPerLat = 111320.0;
    final metersPerLon = 111320.0 * cos(centerLat);

    for (int i = 0; i < polygon.length; i++) {
      final j = (i + 1) % polygon.length;
      
      final x1 = polygon[i].longitude * metersPerLon;
      final y1 = polygon[i].latitude * metersPerLat;
      final x2 = polygon[j].longitude * metersPerLon;
      final y2 = polygon[j].latitude * metersPerLat;

      area += x1 * y2;
      area -= y1 * x2;
    }

    return (area.abs() / 2.0);
  }
}
