// Every font that a preset's code names is on the site: in a package, whose
// pubspec lists it, or loaded with the look. One that is in neither is no error
// for Flutter, which draws the words in its own face.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/typed.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The font families that the recipes of the study [package] name, each with
/// the files it is named in.
Map<String, Set<String>> named(String package) {
  final name = RegExp(
    r"""\b(?:family|fontFamily):\s*'([^'$]+)'(?:,\s*package:\s*'(\w+)')?""",
  );
  final families = <String, Set<String>>{};
  for (final file in Directory(
    '../study/$package/lib/design',
  ).listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    for (final match in name.allMatches(file.readAsStringSync())) {
      final family = match[2] == null
          ? match[1]!
          : 'packages/${match[2]}/${match[1]}';
      (families[family] ??= {}).add(file.uri.pathSegments.last);
    }
  }
  return families;
}

/// Whether text in [family] is drawn in a font of its own.
bool isDrawn(String family) {
  double width(String family) {
    final painter = TextPainter(
      text: TextSpan(
        text: 'Hamburg 0128',
        style: TextStyle(fontFamily: family, fontSize: 40),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  return width(family) != width('a family that no one has');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final looks = {
    for (final MapEntry(:key, :value) in (jsonDecode(
      File('../looks.json').readAsStringSync(),
    ) as Map).entries)
      if (value['reference'] == null)
        if (named(value['package'] as String) case final families
            when families.isNotEmpty)
          key as String: families,
  };

  test('presets name fonts', () => expect(looks, isNotEmpty));

  for (final MapEntry(key: id, value: families) in looks.entries) {
    test('$id: the site has every font its presets name', () async {
      final listed = {
        for (final font in jsonDecode(
          await rootBundle.loadString('FontManifest.json'),
        ) as List)
          font['family'],
      };
      await fontLoaders[id]!();
      expect(
        {
          for (final MapEntry(key: family, value: files) in families.entries)
            if (!listed.contains(family) && !isDrawn(family)) family: files,
        },
        isEmpty,
        reason: 'not on the site, with the files that name them',
      );
    });
  }
}
