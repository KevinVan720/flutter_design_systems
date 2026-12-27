import 'dart:io';

import 'package:flutter/services.dart';

Future<void>? _roboto;

/// Material's own font, from the Flutter that runs the tests: their own is
/// twice as wide.
Future<void> loadRoboto() => _roboto ??= () async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final loader = FontLoader('Roboto');
  for (final face in ['Regular', 'Medium', 'Bold']) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
    );
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}();
