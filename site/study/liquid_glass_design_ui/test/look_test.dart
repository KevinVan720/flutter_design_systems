// What is this look's own: its sheets, its bar, and where things are heard and pressed.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/screen.dart';
import 'support/stint.dart';

void main() {
  const w = StintWords();
  final studio = StudioTester(stint, loadFonts: loadFaces);

  Future<void> sheet(WidgetTester tester) async {
    await studio.open(tester, 'page=today');
    await press(tester, w.startNew);
    await press(tester, w.aProject);
    expect(words(tester), contains(w.createProject));
  }

  testWidgets('a sheet closes by a press beside it, once, and the page is as it was', (tester) async {
    await sheet(tester);
    await tester.tapAt(const Offset(200, 90));
    await settle(tester);
    expect(words(tester), isNot(contains(w.createProject)));
    expect(words(tester), contains(w.greeting));
  });

  testWidgets('a sheet closes by Escape and by the system\'s way back', (tester) async {
    await sheet(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(words(tester), isNot(contains(w.createProject)));
    await sheet(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(words(tester), isNot(contains(w.createProject)));
    expect(words(tester), contains(w.greeting));
  });
}
