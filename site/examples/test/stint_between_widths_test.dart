// Today keeps inside a window of any width between the sizes the other tests look
// at, in every language: Pixel measured its timer in Latin digits, and in Arabic,
// from 1300 to 1384 px, the strip at its foot ran out of the window.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// The faces an app draws in where a look brings none of its own: the tests' own
/// is twice as wide.
Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final family in const [
    'Roboto',
    '.AppleSystemUIFont',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
  ]) {
    final loader = FontLoader(family);
    for (final face in const ['Regular', 'Medium', 'Bold']) {
      final file = File(
        '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
      );
      loader.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadRoboto);

  for (final look in looks) {
    testWidgets('$look: Today fits every width', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final language in StintLanguage.values) {
        tester.view.physicalSize = const Size(900, 1000);
        final app = await tester.runAsync(
          () => studies.openStudy(
            look,
            StintLaunch(place: Place.today, language: language),
          ),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        for (var width = 900.0; width <= 1500; width += 20) {
          tester.view.physicalSize = Size(width, 1000);
          await tester.pump(const Duration(milliseconds: 200));
          expect(
            tester.takeException(),
            isNull,
            reason: '$width wide, ${language.name}',
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
