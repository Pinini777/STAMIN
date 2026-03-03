import 'dart:math';
import 'package:stamin/features/run_tracking/domain/entities/location_point.dart';

/// Helper para cálculos geométricos de territorio.
class TerritoryHelper {
  /// Calcula el Convex Hull (envolvente convexa) de una lista de puntos.
  /// Usa el algoritmo Monotone Chain.
  static List<LocationPoint> calculateConvexHull(List<LocationPoint> points) {
    if (points.length < 3) return points;

    // Ordenar por latitud, luego longitud.
    final sorted = List<LocationPoint>.from(points)
      ..sort((a, b) {
        final cmp = a.latitude.compareTo(b.latitude);
        if (cmp != 0) return cmp;
        return a.longitude.compareTo(b.longitude);
      });

    // Construir lower hull
    final lower = <LocationPoint>[];
    for (final p in sorted) {
      while (lower.length >= 2 &&
          _crossProduct(lower[lower.length - 2], lower.last, p) <= 0) {
        lower.removeLast();
      }
      lower.add(p);
    }

    // Construir upper hull
    final upper = <LocationPoint>[];
    for (final p in sorted.reversed) {
      while (upper.length >= 2 &&
          _crossProduct(upper[upper.length - 2], upper.last, p) <= 0) {
        upper.removeLast();
      }
      upper.add(p);
    }

    // Concatenar (quitando el último de cada uno porque se repiten)
    lower.removeLast();
    upper.removeLast();
    return [...lower, ...upper];
  }

  /// Calcula el área en metros cuadrados de un polígono cerrado (Shoelace Formula).
  /// Proyecta localmente a metros.
  static double calculateArea(List<LocationPoint> polygon) {
    if (polygon.length < 3) return 0.0;

    double area = 0.0;
    final origin = polygon[0];
    // Factor de conversión simple (aproximado).
    const metersPerLat = 111132.954 - 559.822; // Aprox en latitud media
    // Mejor usar factor promedio para lon basado en latitud del origen.
    final metersPerLon = 111132.954 * cos(origin.latitude * pi / 180);

    for (int i = 0; i < polygon.length; i++) {
      final p1 = polygon[i];
      final p2 = polygon[(i + 1) % polygon.length];

      // Proyectar relativo al origen (0,0)
      final y1 = (p1.latitude - origin.latitude) * metersPerLat;
      final x1 = (p1.longitude - origin.longitude) * metersPerLon;
      final y2 = (p2.latitude - origin.latitude) * metersPerLat;
      final x2 = (p2.longitude - origin.longitude) * metersPerLon;

      area += (x1 * y2) - (x2 * y1);
    }

    final computedArea = (area.abs() / 2.0);
    
    // Filtro de ruido: Si es menor a 100m², devolver 0.
    if (computedArea < 100.0) return 0.0;
    
    return computedArea;
  }

  /// Producto cruz para determinar orientación (2D).
  static double _crossProduct(LocationPoint o, LocationPoint a, LocationPoint b) {
    return (a.longitude - o.longitude) * (b.latitude - o.latitude) -
        (a.latitude - o.latitude) * (b.longitude - o.longitude);
  }
}
