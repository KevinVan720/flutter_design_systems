// With a screen reader on, a field is an element of the page on the web, and the
// browser gives the text of an element it hasn't seen as empty: a field that
// changes its node as a letter is typed loses the text. Each part's field keeps
// its node while its buttons come and go.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

void main() {
  final parts = <String, Widget Function(TextEditingController text)>{
    'a search field': (text) => PixelSearchField(controller: text),
    'a search field with a label': (text) =>
        PixelSearchField(controller: text, labelText: 'Find'),
    'a search field with a hint': (text) =>
        PixelSearchField(controller: text, hintText: 'Find a task'),
    'a text field with a label': (text) => ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => PixelTextField(
        controller: text,
        labelText: 'Task',
        trailing: value.text.isEmpty ? null : _button,
      ),
    ),
    'a text field with a name': (text) => ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => PixelTextField(
        controller: text,
        semanticLabel: 'Task',
        trailing: value.text.isEmpty ? null : _button,
      ),
    ),
    'a text field with a hint': (text) => ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => PixelTextField(
        controller: text,
        hintText: 'Task',
        trailing: value.text.isEmpty ? null : _button,
      ),
    ),
    'a password field': (text) => PixelPasswordField(controller: text),
    'a password field with a label': (text) =>
        PixelPasswordField(controller: text, labelText: 'Password'),
    'a combobox': (text) => const PixelCombobox<String>(
      options: ['map', 'mast'],
      hintText: 'Place',
    ),
    'a combobox with a label': (text) => const PixelCombobox<String>(
      options: ['map', 'mast'],
      labelText: 'Place',
    ),
    'a tag input': (text) => PixelTagInput<String>(
      values: const ['one'],
      onChanged: (_) {},
      options: const ['map', 'mast'],
      labelText: 'Tags',
      controller: text,
    ),
    'a tag input that is empty': (text) => PixelTagInput<String>(
      values: const [],
      onChanged: (_) {},
      onCreate: (words) => words,
      hintText: 'Tags',
      controller: text,
    ),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name keeps its node as it is typed in', (tester) async {
      final semantics = tester.ensureSemantics();
      final text = TextEditingController();
      addTearDown(text.dispose);
      await tester.pumpWidget(host(SizedBox(width: 320, child: part(text))));
      await tester.pumpAndSettle();
      SemanticsNode node() {
        final fields = <SemanticsNode>[];
        void look(SemanticsNode node) {
          if (node.getSemanticsData().flagsCollection.isTextField) {
            fields.add(node);
          }
          // What is merged into a node is not the platform's to see.
          if (node.mergeAllDescendantsIntoThisNode) return;
          node.visitChildren((child) {
            look(child);
            return true;
          });
        }

        look(
          tester
              .binding
              .renderViews
              .single
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        return fields.single;
      }

      final field = find.byType(EditableText);
      await tester.tap(field);
      await tester.pumpAndSettle();
      final first = node().id;
      for (final typed in ['m', 'ma', 'map', '']) {
        await tester.enterText(field, typed);
        await tester.pump(const Duration(milliseconds: 400));
        expect(node().id, first, reason: 'with "$typed"');
        final data = node().getSemanticsData();
        // A password is heard as so many marks.
        if (!data.flagsCollection.isObscured) expect(data.value, typed);
        expect(data.value.length, typed.length);
      }
      semantics.dispose();
    });
  }
}

Widget get _button => PixelFieldButton(
  icon: const SizedBox.square(dimension: 12),
  semanticLabel: 'Clear',
  onPressed: () {},
);
