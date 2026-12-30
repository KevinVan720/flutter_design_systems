// The rule round a cell under a pointer keeps its distance from a round frame:
// at the ends of a group it takes the frame's corners.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _shot = ValueKey('shot');
const _radius = 20.0;
const _scale = 4;

typedef _Ink = int Function(Offset at);

Future<_Ink> _picture(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final (bytes, width) = (await tester.runAsync<(ByteData, int)>(() async {
    final image = await box.toImage(pixelRatio: _scale.toDouble());
    final data = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (data, width);
  }))!;
  return (Offset at) => bytes.getUint32(
    4 * ((at.dy * _scale).round() * width + (at.dx * _scale).round()),
  );
}

final _parts = <String, (Widget, Finder, Finder)>{
  'a button group': (
    BrutalButtonGroup(
      items: [
        for (final word in ['Out', 'In'])
          BrutalButtonGroupItem(label: Text(word), onPressed: () {}),
      ],
    ),
    find.text('Out'),
    find.text('In'),
  ),
  'a toggle group': (
    BrutalToggleGroup<String>(
      options: const ['List', 'Grid', 'Map'],
      selected: const {'Grid'},
      onSelectionChanged: (_) {},
      labelOf: (word) => word,
    ),
    find.text('List'),
    find.text('Map'),
  ),
  'an accordion': (
    SizedBox(
      width: 300,
      child: BrutalAccordion<int>(
        children: [
          for (final (i, word) in ['Delivery', 'Returns'].indexed)
            BrutalDisclosure(
              value: i,
              title: Text(word),
              child: const Text('Open'),
            ),
        ],
      ),
    ),
    find.text('Delivery'),
    find.text('Returns'),
  ),
};

void main() {
  const inside = BrutalMetrics.borderWidth + BrutalMetrics.focusGap;

  for (final MapEntry(key: name, value: (part, first, last))
      in _parts.entries) {
    testWidgets('in $name', (tester) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shot,
          child: BrutalApp(
            builder: (context, page) => BrutalTheme(
              data: BrutalTheme.of(context).copyWith(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_radius),
                ),
              ),
              child: page!,
            ),
            home: Center(child: part),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final frame = tester.getRect(find.byType(BrutalSurface).first);
      final rest = await _picture(tester);
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(pointer.removePointer);
      await pointer.addPointer(location: Offset.zero);
      // Where the rule may be: as far from the frame's edge everywhere.
      final room = RRect.fromRectAndRadius(
        frame.deflate(inside - 0.5),
        const Radius.circular(_radius - inside + 0.5),
      );
      for (final cell in [first, last]) {
        await pointer.moveTo(tester.getCenter(cell));
        await tester.pumpAndSettle();
        final lit = await _picture(tester);
        var marked = 0;
        for (var y = frame.top; y < frame.bottom; y += 0.5) {
          for (var x = frame.left; x < frame.right; x += 0.5) {
            final at = Offset(x, y);
            if (lit(at) == rest(at)) continue;
            marked++;
            expect(room.contains(at), isTrue, reason: 'marked at $at');
          }
        }
        expect(marked, greaterThan(0), reason: 'a pointer marks the cell');
      }
    });
  }
}
