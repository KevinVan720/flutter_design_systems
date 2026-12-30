// The family's round-3 items, as Keycap answers them: the loader brings
// Lucide's glyphs with the face, so a web build never draws an icon as an
// empty box, and the README gives one list of delegates, the example's.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  test(
    'keycapLoadFonts loads the face and the icon font the parts draw with',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final asked = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMessageHandler('flutter/assets', (message) async {
        asked.add(utf8.decode(message!.buffer.asUint8List()));
        return ByteData(8);
      });
      addTearDown(
        () => messenger.setMockMessageHandler('flutter/assets', null),
      );
      await keycapLoadFonts();
      // The icons Keycap's parts draw are Lucide's, from its package.
      expect(LucideIcons.chevronDown.fontFamily, 'Lucide');
      expect(LucideIcons.chevronDown.fontPackage, 'lucide_icons_flutter');
      expect(
        asked,
        contains('packages/lucide_icons_flutter/assets/lucide.ttf'),
      );
      expect(
        asked.where((key) => key.endsWith('.ttf') && key.contains('Rubik-')),
        hasLength(3),
      );
    },
  );

  test("the example speaks ui_core's 30 languages through KeycapApp, with no Material's", () {
    final example = File('example/lib/main.dart').readAsStringSync();
    const line = 'supportedLocales: RawWidgetsLocalizations.supportedLocales,';
    expect(example, contains(line));
    expect(example, contains('KeycapApp('));
    expect(example, isNot(contains('GlobalMaterialLocalizations')));
    expect(example, isNot(contains('flutter_localizations')));
  });
}
