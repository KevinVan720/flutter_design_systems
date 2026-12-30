// The rule round the keyboard's row of a floating list takes the list's corners at its ends.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:brutal_ui/src/brutal/shared/keyed_row.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _shot = ValueKey('shot');

typedef _Ink = int Function(Offset at);

Future<_Ink> _picture(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final (bytes, width) = (await tester.runAsync<(ByteData, int)>(() async {
    final image = await box.toImage(pixelRatio: 4);
    final data = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (data, width);
  }))!;
  return (Offset at) =>
      bytes.getUint32(4 * ((at.dy * 4).round() * width + (at.dx * 4).round()));
}

Widget _app(Widget child, {double? radius}) => RepaintBoundary(
  key: _shot,
  child: BrutalApp(
    builder: (context, page) => BrutalTheme(
      data: BrutalTheme.of(context).copyWith(
        shape: radius == null
            ? null
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radius),
              ),
      ),
      child: page!,
    ),
    home: Center(child: child),
  ),
);

void main() {
  const rule = BrutalMetrics.borderWidth;
  const inside = rule + BrutalMetrics.focusGap;
  const middle = inside + BrutalMetrics.focusWidth / 2;

  // The rule's own colour, the row's beside it, and whether the rule runs round
  // the corner of [radius] at the list's upper left.
  Future<void> check(WidgetTester tester, double radius, Rect list) async {
    final at = await _picture(tester);
    final line = at(list.topLeft + const Offset(60, middle));
    final row = at(list.topLeft + const Offset(inside + 5, 24));
    expect(line, isNot(row));
    // On the diagonal of a corner of [radius], half the rule in from its edge.
    final far = radius - (radius - middle) / 1.41421356;
    expect(at(list.topLeft + Offset(far, far)), line);
    // Straight up from there a square rule would have its side.
    expect(at(list.topRight + Offset(-far, far)), line);
  }

  testWidgets('of a menu', (tester) async {
    await tester.pumpWidget(
      _app(
        radius: 20,
        SizedBox(
          width: 240,
          child: BrutalMenuPanel(
            children: [
              for (final name in ['Rename', 'Move', 'Delete'])
                BrutalMenuRow(
                  label: Text(name),
                  states: {if (name == 'Rename') WidgetState.focused},
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await check(
      tester,
      20,
      tester.getRect(find.byType(BrutalRowsIn)).inflate(rule),
    );
  });

  testWidgets("of a select's list, its first item chosen", (tester) async {
    await tester.pumpWidget(
      _app(
        radius: 20,
        SizedBox(
          width: 240,
          child: BrutalSelect<String>(
            labelText: 'Paper',
            value: 'A4',
            items: const [
              BrutalSelectItem(value: 'A4', label: Text('A4')),
              BrutalSelectItem(value: 'A5', label: Text('A5')),
            ],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await check(tester, 20, tester.getRect(find.byType(BrutalRowsIn)));
  });

  testWidgets("of a combobox's list, its first option chosen", (tester) async {
    await tester.pumpWidget(
      _app(
        radius: 20,
        SizedBox(
          width: 240,
          child: BrutalCombobox<String>(
            labelText: 'Venue',
            options: const ['Hall 4', 'Pier'],
            value: 'Hall 4',
            displayStringForOption: (v) => v,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byType(BrutalCombobox<String>));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await check(
      tester,
      20,
      tester.getRect(find.byType(BrutalRowsIn)).inflate(rule),
    );
  });

  testWidgets('and is square in a square list', (tester) async {
    await tester.pumpWidget(
      _app(
        const SizedBox(
          width: 240,
          child: BrutalMenuPanel(
            children: [
              BrutalMenuRow(
                label: Text('Rename'),
                states: {WidgetState.focused},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final list = tester.getRect(find.byType(BrutalRowsIn)).inflate(rule);
    final at = await _picture(tester);
    expect(
      at(list.topLeft + const Offset(middle, middle)),
      at(list.topLeft + const Offset(60, middle)),
    );
  });
}
