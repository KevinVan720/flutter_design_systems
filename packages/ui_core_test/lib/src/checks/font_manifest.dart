part of '../checks.dart';

/// Loads the fonts of the app and its packages, for the checks that read the
/// drawn pixels. Call it once, before them:
///
/// ```dart
/// setUpAll(loadFontManifest);
/// ```
///
/// Without it, a widget test draws letters as boxes: [DesignLabelCheck] fails,
/// and [DesignContrastCheck] and [DesignClipCheck] are wrong.
///
/// In the tests of a package with fonts of its own, give the name of the
/// [package], which its text styles use:
///
/// ```dart
/// setUpAll(() => loadFontManifest(package: 'planner_ui'));
/// ```
///
/// [bundle] has the fonts; null uses [rootBundle].
Future<void> loadFontManifest({AssetBundle? bundle, String? package}) async {
  final assets = bundle ?? rootBundle;
  final manifest = jsonDecode(await assets.loadString('FontManifest.json'));
  if (manifest is! List) return;
  for (final entry in manifest.whereType<Map<String, Object?>>()) {
    final family = entry['family'];
    final fonts = entry['fonts'];
    if (family is! String || fonts is! List) continue;
    for (final name in [
      family,
      if (package != null && !family.startsWith('packages/'))
        'packages/$package/$family',
    ]) {
      final loader = FontLoader(name);
      for (final font in fonts.whereType<Map<String, Object?>>()) {
        final asset = font['asset'];
        if (asset is String) loader.addFont(assets.load(asset));
      }
      await loader.load();
    }
  }
}
