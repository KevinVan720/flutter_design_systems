import 'dart:io';

import 'package:flutter/services.dart';

Future<void>? _loaded;

/// A font of a usual width under the names of Apple's own, which no other system
/// has: the tests' own is twice as wide.
Future<void> loadSystemFont() => _loaded ??= () async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final family in ['CupertinoSystemText', 'CupertinoSystemDisplay']) {
    final loader = FontLoader(family);
    for (final face in ['Regular', 'Medium', 'Bold']) {
      final file = File(
        '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
      );
      loader.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }
}();
