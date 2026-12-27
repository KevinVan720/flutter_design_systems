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
    expect(words(tester), contains(w.needsYou));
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
    expect(words(tester), contains(w.needsYou));
  });

  testWidgets('a new task is a sheet over the place it was begun from, its tick asleep until there is a title', (tester) async {
    final kept = await studio.open(tester, 'page=today');
    final before = kept.snapshot.tasks.length;
    await press(tester, w.startNew);
    await press(tester, w.aTask);
    expect(asleep(tester, w.createTask), isTrue);
    // Untouched it closes without a question, and Today is there as it was.
    await press(tester, w.cancel);
    expect(words(tester), isNot(contains(w.createTask)));
    expect(words(tester), contains(w.needsYou));
    await press(tester, w.startNew);
    await press(tester, w.aTask);
    await write(tester, w.title, 'Sort the plates');
    expect(asleep(tester, w.createTask), isFalse);
    await press(tester, w.createTask);
    expect(kept.snapshot.tasks, hasLength(before + 1));
    expect(words(tester), contains(w.needsYou));
    expect(words(tester), isNot(contains(w.createTask)));
  });

  testWidgets('one that says something asks before it goes, and is thrown away when told to', (tester) async {
    final kept = await studio.open(tester, 'page=tasks');
    final before = kept.snapshot.tasks.length;
    await press(tester, w.newTask);
    await write(tester, w.title, 'Sort the plates');
    await press(tester, w.cancel);
    expect(words(tester), contains(w.leaveMessage));
    await press(tester, w.discard);
    expect(words(tester), isNot(contains(w.createTask)));
    expect(kept.snapshot.tasks, hasLength(before));
  });

  testWidgets('the keys over every place have one order on one glass, search the last', (tester) async {
    for (final (page, first) in [('today', w.startNew), ('tasks', w.newTask), ('projects', w.newProject), ('chats', w.newChat), ('time', w.addEntry)]) {
      await studio.open(tester, 'page=$page');
      final keys = find.byType(GlassNavigationBar).evaluate().map((bar) => bar.widget as GlassNavigationBar).expand((bar) => bar.trailing).whereType<GlassButtonGroup>().toList();
      expect(keys, hasLength(1), reason: page);
      expect([for (final item in keys.single.items) item.semanticLabel], [first, w.searchOrAsk], reason: page);
    }
  });
}
