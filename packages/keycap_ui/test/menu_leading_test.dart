// What an app puts before a menu entry's words or a command's (an icon) is
// drawn there, in the row's ink.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/kit_gallery/kit.dart';

const _entries = [
  RawMenuEntry(
    label: 'Rename',
    leading: Icon(LucideIcons.pencil),
    onPressed: _none,
  ),
  RawMenuEntry(
    label: 'Delete',
    leading: Icon(LucideIcons.trash2),
    isDestructiveAction: true,
    onPressed: _none,
  ),
];

void _none() {}

Future<void> _show(WidgetTester tester, Widget home) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(600, 600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    kitApp(
      brightness: Brightness.light,
      home: Center(child: home),
    ),
  );
  await tester.pumpAndSettle();
}

void _isBefore(WidgetTester tester, IconData icon, String words) {
  expect(find.byIcon(icon), findsOne);
  final sign = tester.getRect(find.byIcon(icon));
  final label = tester.getRect(find.text(words).last);
  expect(sign.right, lessThan(label.left));
  expect(sign.center.dy, moreOrLessEquals(label.center.dy, epsilon: 2));
}

void main() {
  testWidgets("a menu draws an entry's icon before its words", (tester) async {
    await _show(
      tester,
      KeycapMenu(
        entries: _entries,
        builder: (context, anchor) => KeycapButton(
          onPressed: anchor.toggle,
          child: const Text('Actions'),
        ),
      ),
    );
    await tester.tap(find.text('Actions'));
    await tester.pumpAndSettle();
    _isBefore(tester, LucideIcons.pencil, 'Rename');
    _isBefore(tester, LucideIcons.trash2, 'Delete');
    final c = KeycapTheme.of(tester.element(find.text('Delete'))).colors;
    expect(
      IconTheme.of(tester.element(find.byIcon(LucideIcons.trash2))).color,
      c.dangerText,
    );
  });

  testWidgets('and so does a context menu', (tester) async {
    await _show(
      tester,
      const KeycapContextMenu(entries: _entries, child: Text('A note')),
    );
    await tester.tap(find.text('A note'), buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    _isBefore(tester, LucideIcons.pencil, 'Rename');
  });

  testWidgets("a command palette draws a command's icon before its words", (
    tester,
  ) async {
    await _show(
      tester,
      const KeycapCommandPalette(
        commands: [
          RawCommand(
            label: 'New note',
            leading: Icon(LucideIcons.squarePen),
            onPressed: _none,
          ),
        ],
      ),
    );
    _isBefore(tester, LucideIcons.squarePen, 'New note');
  });
}
