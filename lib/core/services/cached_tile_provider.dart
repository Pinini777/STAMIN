import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';

/// Proveedor de tiles con cache persistente en disco y memoria.
///
/// Almacena automaticamente cada tile descargado en el sistema de archivos
/// local mediante flutter_cache_manager. Los tiles de zonas previamente
/// visitadas cargan de forma instantanea, incluso sin conexion a internet.
class CachedTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return CachedNetworkImageProvider(getTileUrl(coordinates, options));
  }
}
