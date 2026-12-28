// A screen reader hears the number once, with the field's name and its steps, and
// the field keeps its node as it is emptied and typed in again: on the web a new
// node is a new input, which starts empty and loses what is typed.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  for (final (name, style) in [
    ('its own style', null),
    ('a small size', Fluent2Style.from(fixedSize: const Size(56, 24))),
    ('a large target', Fluent2Style.from(tapTargetSize: const Size(80, 72))),
  ]) {
    testWidgets('the number is heard once, on one node that stays: $name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var copies = 2;
      await tester.pumpWidget(
        Fluent2App(
          home: StatefulBuilder(
            builder: (context, setState) => Center(
              child: Fluent2SpinButton(
                semanticLabel: 'Copies',
                min: 1,
                max: 9,
                style: style,
                value: copies,
                onChanged: (num value) =>
                    setState(() => copies = value.round()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
      // Every node that says a value, as the platform gets it.
      List<SemanticsNode> saying() {
        final found = <SemanticsNode>[];
        void look(SemanticsNode node) {
          final data = node.getSemanticsData();
          if (data.value.isNotEmpty || data.flagsCollection.isTextField) {
            found.add(node);
          }
          if (node.mergeAllDescendantsIntoThisNode) return;
          node.visitChildren((child) {
            look(child);
            return true;
          });
        }

        look(owner.rootSemanticsNode!);
        return found;
      }

      final first = saying().single.id;
      void hears(String value) {
        final node = saying().single;
        final data = node.getSemanticsData();
        expect(node.id, first, reason: 'at "$value"');
        expect(data.label, 'Copies');
        expect(data.value, value);
        expect(data.flagsCollection.isTextField, isTrue);
        expect(data.minValue, '1.0');
        expect(data.maxValue, '9.0');
      }

      hears('2');
      final entry = find.byType(EditableText);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      for (final typed in ['', '3']) {
        await tester.enterText(entry, typed);
        await tester.pumpAndSettle();
        hears(typed);
      }
      owner.performAction(first, SemanticsAction.increase);
      await tester.pumpAndSettle();
      hears('4');
      owner.performAction(first, SemanticsAction.decrease);
      await tester.pumpAndSettle();
      hears('3');
      expect(copies, 3);
      semantics.dispose();
    });
  }
}
