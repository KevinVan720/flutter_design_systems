import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';

/// All that is drawn of a field is its target, its thick outline too: a screen reader outlines it whole.
void main() {
  final fields = <String, Widget Function(ComicStyle? style)>{
    'text field': (style) => ComicTextField(hintText: 'Hall', style: style),
    'input group': (style) => ComicInputGroup(
      hintText: 'Hall',
      leading: const [Text('No.')],
      trailing: [
        ComicIconButton(
          const SizedBox.square(dimension: 16),
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ],
      style: style,
    ),
    'multi-select': (style) => ComicMultiSelect<String>(
      hintText: 'Hall',
      values: const [],
      onChanged: (_) {},
      style: style,
    ),
  };
  final styles = <String, ComicStyle?>{
    'its own outline': null,
    'an outline of 6': const ComicStyle(
      side: WidgetStatePropertyAll(BorderSide(width: 6)),
    ),
  };
  for (final MapEntry(key: name, value: field) in fields.entries) {
    for (final MapEntry(key: outline, value: style) in styles.entries) {
      for (final (spaced, density) in const [
        ('standard', ComicDensity.standard),
        ('comfortable', ComicDensity.comfortable),
        ('compact', ComicDensity.compact),
      ]) {
        testWidgets('$name, $outline, $spaced: a target from edge to edge', (
          tester,
        ) async {
          final key = GlobalKey();
          await tester.pumpWidget(
            ComicApp(
              theme: ComicThemeData(density: density),
              home: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(key: key, width: 320, child: field(style)),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final SemanticsNode node = tester.getSemantics(
            find.byType(EditableText),
          );
          expect(node.getSemanticsData().flagsCollection.isTextField, isTrue);
          expect(node.rect.height, tester.getSize(find.byKey(key)).height);
          expect(node.rect.height, greaterThanOrEqualTo(40));
        });
      }
    }
  }
}
