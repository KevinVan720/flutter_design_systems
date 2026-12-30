/// Loads the fonts of a design system, for tests or for an app that doesn't
/// list them in its pubspec.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Loads the font files in [families], by the font family a text style uses
/// (`packages/<package>/<family>` for a package).
///
/// You don't need it for fonts in the pubspec of an app or a package, which
/// Flutter loads by itself, except in tests. [bundle] is where the files are;
/// null uses the [rootBundle].
///
/// It never fails: a file that can't be loaded after three tries is reported to
/// [FlutterError.reportError], and its text uses another font. A file is loaded
/// only once.
///
/// ```dart
/// Future<void> acmeLoadFonts() => rawLoadFonts(const {
///   'packages/acme_ui/Acme Sans': [
///     'packages/acme_ui/assets/fonts/AcmeSans-Regular.ttf',
///     'packages/acme_ui/assets/fonts/AcmeSans-Bold.ttf',
///   ],
/// });
/// ```
///
/// {@category Theme}
Future<void> rawLoadFonts(
  Map<String, List<String>> families, {
  AssetBundle? bundle,
}) => Future.wait([
  for (final MapEntry(key: family, value: assets) in families.entries)
    for (final asset in assets) _load(family, asset, bundle ?? rootBundle),
]);

// The files each bundle has given, by family. Flutter keeps every file it is
// given, so a file loaded again would be held twice. One on its way isn't in
// here: it may never arrive, in a test whose clock stands.
final _loaded = Expando<Set<(String, String)>>();

Future<void> _load(String family, String asset, AssetBundle bundle) async {
  final loaded = _loaded[bundle] ??= {};
  if (loaded.contains((family, asset))) return;
  try {
    final loader = FontLoader(family)..addFont(_fetch(asset, bundle));
    await loader.load();
    loaded.add((family, asset));
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'ui_core',
        context: ErrorDescription(
          'while loading the font file $asset of the family "$family"; its '
          'text is drawn in another face',
        ),
      ),
    );
  }
}

Future<ByteData> _fetch(String asset, AssetBundle bundle) async {
  for (var attempt = 1; ; attempt++) {
    try {
      return await bundle.load(asset);
    } on Object {
      if (attempt == 3) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 250 * attempt));
    }
  }
}
