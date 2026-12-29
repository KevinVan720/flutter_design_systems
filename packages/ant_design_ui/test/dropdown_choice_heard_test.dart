// On a phone a dropdown's list is a sheet of actions, and the choice in force is
// heard there as in the list of a wide window.
import 'dart:ui' show Tristate;

import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the choice in force is heard on a phone', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      AntApp(
        home: Center(
          child: AntDropdown(
            items: [
              AntDropdownItem(label: 'Newest', checked: true, onPressed: () {}),
              AntDropdownItem(
                label: 'Oldest',
                checked: false,
                onPressed: () {},
              ),
            ],
            builder: (context, anchor) =>
                AntButton(onPressed: anchor.toggle, child: const Text('Sort')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    SemanticsData heard(String words) =>
        tester.getSemantics(find.text(words)).getSemanticsData();
    expect(heard('Newest').flagsCollection.isSelected, Tristate.isTrue);
    expect(heard('Oldest').flagsCollection.isSelected, isNot(Tristate.isTrue));
    semantics.dispose();
  });
}
