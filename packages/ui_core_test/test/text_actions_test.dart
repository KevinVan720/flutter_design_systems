// A text field asks the device what other apps can do with a chosen text. As
// long as nobody answers, the question keeps the field and its page.
import 'dart:developer' show reachabilityBarrier;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/text_actions.dart';

void main() {
  answerTextActions();

  Future<bool> letGo(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TextField())),
    );
    final field = WeakReference(tester.state(find.byType(EditableText)));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(_collect);
    return field.target == null;
  }

  testWidgets('a field that has left is let go', (tester) async {
    expect(await letGo(tester), isTrue);
  });

  testWidgets('it is kept while its question waits', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.processText,
      null,
    );
    expect(await letGo(tester), isFalse);
  });
}

// Fills the memory until the collector has been round three times.
Future<void> _collect() async {
  final end = reachabilityBarrier + 3;
  var filled = <List<int>>[];
  while (reachabilityBarrier < end) {
    await Future<void>.delayed(Duration.zero);
    filled.add(List.generate(30000, (i) => i));
    if (filled.length > 100) filled = [];
  }
}
