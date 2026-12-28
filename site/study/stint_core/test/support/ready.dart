import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _loaded = <Future<void> Function()>{};

/// Readies what every page of a test file needs, before it is opened: the
/// look's own faces, loaded with [loadFonts] once, and a device that answers.
///
/// A text field asks the device what else can be done with a chosen text. In a
/// test nobody answers, and a question that waits keeps its field, and with that
/// the whole page it is on, to the end of the file.
Future<void> makeReady(
  WidgetTester tester,
  Future<void> Function()? loadFonts,
) async {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.processText,
    (_) async => const <String, String>{},
  );
  if (loadFonts != null && _loaded.add(loadFonts)) {
    await tester.runAsync(loadFonts);
  }
}
