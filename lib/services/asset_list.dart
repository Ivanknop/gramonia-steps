import 'package:flutter/services.dart';

/// Los archivos que trae la app (por ejemplo, para saber qué canciones de
/// la tienda están).
Future<Set<String>> loadAssetList() async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  return manifest.listAssets().toSet();
}
