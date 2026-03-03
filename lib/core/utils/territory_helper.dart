import 'dart:math';
import 'package:stamin/features/run_tracking/domain/entities/location_point.dart';

/// Helper para calculos geometricos de territorio.
/// Calculo profesional con proyeccion geodesica WGS84.
class TerritoryHelper {
  /// Calcula el Convex Hull (envolvente convexa) de una lista de puntos.
  /// Usa el algoritmo Monotone Chain (Andrew's algorithm).
  /// Requiere minimo 3 puntos para generar un poligono valido.
  static List<LocationPoint> calculateConvexHull(List<LocationPoint> points) {
    if (points.length < 3) return points;

    // Filtrar ruido GPS: descartar puntos duplicados
    final seen = <String>{};
    final filtered = <LocationPoint>[];
    for (final p in points) {
      final coord = '${p.latitude.toStringAsFixed(7)}_${p.longitude.toStringAsFixed(7)}';
      if (seen.add(coord)) {
        filtered.add(p);
      }
    }

    if (filtered.length < 3) return filtered;

    // Ordenar por latitud, luego longitud.
    final sorted = List<LocationPoint>.from(filtered)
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

    // Concatenar (quitando el ultimo de cada uno porque se repiten)
    lower.removeLast();
    upper.removeLast();
    return [...lower, ...upper];
  }

  /// Calcula el area en metros cuadrados de un poligono cerrado.
  /// Usa la Shoelace Formula con proyeccion geodesica WGS84 precisa.
  ///
  /// Mejoras respecto a la version anterior:
  /// - Formula WGS84 real para metersPerLat basada en la latitud.
  /// - Formula WGS84 real para metersPerLon basada en la latitud.
  /// - Umbral de ruido ajustable.
  static double calculateArea(List<LocationPoint> polygon) {
    if (polygon.length < 3) return 0.0;

    double area = 0.0;

    // Usar el centroide como origen para minimizar errores de proyeccion.
    double centroidLat = 0;
    double centroidLon = 0;
    for (final p in polygon) {
      centroidLat += p.latitude;
      centroidLon += p.longitude;
    }
    centroidLat /= polygon.length;
    centroidLon /= polygon.length;

    // Factores de conversion WGS84 precisos basados en la latitud del centroide.
    final latRad = centroidLat * pi / 180;
    final metersPerLat =
        111132.92 - 559.82 * cos(2 * latRad) + 1.175 * cos(4 * latRad);
    final metersPerLon =
        111412.84 * cos(latRad) - 93.5 * cos(3 * latRad);

    for (int i = 0; i < polygon.length; i++) {
      final p1 = polygon[i];
      final p2 = polygon[(i + 1) % polygon.length];

      // Proyectar relativo al centroide (0,0)
      final y1 = (p1.latitude - centroidLat) * metersPerLat;
      final x1 = (p1.longitude - centroidLon) * metersPerLon;
      final y2 = (p2.latitude - centroidLat) * metersPerLat;
      final x2 = (p2.longitude - centroidLon) * metersPerLon;

      area += (x1 * y2) - (x2 * y1);
    }

    final computedArea = (area.abs() / 2.0);

    // Filtro de ruido: Si es menor a 50m2, devolver 0 (eliminamos falsos).
    if (computedArea < 50.0) return 0.0;

    return computedArea;
  }

  /// Producto cruz para determinar orientacion (2D).
  static double _crossProduct(
      LocationPoint o, LocationPoint a, LocationPoint b) {
    return (a.longitude - o.longitude) * (b.latitude - o.latitude) -
        (a.latitude - o.latitude) * (b.longitude - o.longitude);
  }

  /// Distancia Haversine entre dos puntos GPS en metros.
  static double haversineDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    const r = 6371000.0;
    const p = pi / 180;
    final a =
        0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 2 * r * asin(sqrt(a));
  }
}
